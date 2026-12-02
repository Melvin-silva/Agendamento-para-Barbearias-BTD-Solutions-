'use strict';

/*
 * Monta um ambiente de teste isolado: banco SQLite em memória, relógio parado,
 * WhatsApp simulado e um cenário fixo com duas barbearias (Alfa e Beta).
 */

const request = require('supertest');
const { abrirBanco } = require('../../../src/db/banco');
const { criarRelogioFixo } = require('../../../src/utils/relogio');
const { criarAplicacao } = require('../../../src/app');
const { normalizarTelefone } = require('../../../src/utils/telefone');

const TOKEN_WEBHOOK = 'token-de-teste';
const AGORA_PADRAO = '2026-12-01 10:00'; // terça-feira
const silencioso = { info() {}, warn() {}, error() {} };

/** Telefones do cenário (sem o 55; o sistema normaliza). */
const TEL = {
  donoA: '81900000001',
  caua: '81900000002',
  rafael: '81900000003',
  atendenteA: '81900000004',
  donoB: '81900000011',
  bruno: '81900000012',
  marcos: '81911110001',
  paulo: '81911110002',
  lucas: '81911110003',
};

function montarCenario(repos) {
  const alfa = repos.barbearias.inserir({ nome: 'Barbearia Alfa', slug: 'alfa', corPrimaria: '#1f2937', corSecundaria: '#d97706' });
  const beta = repos.barbearias.inserir({ nome: 'Barbearia Beta', slug: 'beta', corPrimaria: '#7c2d12', corSecundaria: '#ca8a04' });
  const funcionario = (barbearia, nome, telefone, perfil, percentualComissao = null) =>
    repos.funcionarios.inserir({ barbeariaId: barbearia.id, nome, telefone: `55${telefone}`, perfil, percentualComissao });
  const servico = (barbearia, nome, precoCentavos, duracaoMinutos) =>
    repos.servicos.inserir({ barbeariaId: barbearia.id, nome, precoCentavos, duracaoMinutos });

  return {
    alfa,
    beta,
    donoA: funcionario(alfa, 'Ricardo Lima', TEL.donoA, 'DONO'),
    caua: funcionario(alfa, 'Cauã Silva', TEL.caua, 'BARBEIRO', 40),
    rafael: funcionario(alfa, 'Rafael Costa', TEL.rafael, 'BARBEIRO', 50),
    atendenteA: funcionario(alfa, 'Júlia Santos', TEL.atendenteA, 'ATENDENTE'),
    donoB: funcionario(beta, 'Fernanda Rocha', TEL.donoB, 'DONO'),
    bruno: funcionario(beta, 'Bruno Alves', TEL.bruno, 'BARBEIRO', 45),
    corte: servico(alfa, 'Corte', 3500, 30),
    corteBarba: servico(alfa, 'Corte + barba', 5500, 60),
    corteBeta: servico(beta, 'Corte', 4000, 30),
  };
}

function criarContexto({ agora = AGORA_PADRAO, modoDemonstracao = true } = {}) {
  const db = abrirBanco(':memory:');
  const relogio = criarRelogioFixo(agora);
  const { app, servicos, repos, whatsapp } = criarAplicacao({
    db, relogio, logger: silencioso, config: { modoDemonstracao, tokenWebhookWhatsApp: TOKEN_WEBHOOK },
  });
  const cenario = montarCenario(repos);
  const http = request(app);
  const auth = (token) => ({ Authorization: `Bearer ${token}` });

  function conversa(slug, telefone) {
    const barbearia = repos.barbearias.buscarPorSlug(slug);
    return whatsapp.conversa(barbearia.id, normalizarTelefone(telefone));
  }

  const ultimaMensagem = (slug, telefone) => conversa(slug, telefone).at(-1);

  /** Lê o código de acesso da última mensagem de WhatsApp enviada ao telefone. */
  function codigoRecebido(slug, telefone) {
    const mensagem = ultimaMensagem(slug, telefone);
    const achado = mensagem && /\b(\d{6})\b/.exec(mensagem.texto);
    if (!achado) throw new Error(`nenhum código enviado para ${telefone}`);
    return achado[1];
  }

  async function login(slug, telefone, tipo, nome) {
    const pedido = await http.post(`/api/barbearias/${slug}/auth/codigo`).send({ telefone, tipo });
    if (pedido.status !== 200) throw new Error(`pedido de código falhou: ${pedido.status} ${JSON.stringify(pedido.body)}`);
    const resposta = await http.post(`/api/barbearias/${slug}/auth/verificar`)
      .send({ telefone, codigo: codigoRecebido(slug, telefone), tipo, nome });
    if (resposta.status !== 200) throw new Error(`login falhou: ${resposta.status} ${JSON.stringify(resposta.body)}`);
    return resposta.body.token;
  }

  const loginCliente = (slug, telefone, nome = 'Cliente Teste') => login(slug, telefone, 'CLIENTE', nome);
  const loginEquipe = (slug, telefone) => login(slug, telefone, 'FUNCIONARIO');

  const agendar = (token, { barbeiroId, servicoId, inicio }) =>
    http.post('/api/agendamentos').set(auth(token)).send({ barbeiroId, servicoId, inicio });

  const statusDe = (id) => db.prepare('SELECT status FROM agendamento WHERE id = ?').get(id).status;

  return {
    db, relogio, app, servicos, repos, whatsapp, http, auth, cenario,
    conversa, ultimaMensagem, codigoRecebido, loginCliente, loginEquipe, agendar, statusDe,
  };
}

module.exports = { criarContexto, TOKEN_WEBHOOK, TEL, AGORA_PADRAO };
