'use strict';

/*
 * Rotas da API REST. Lista completa de endpoints: docs/09-api.md
 * Cada rota só traduz HTTP <-> serviço; as regras ficam em src/servicos.
 */

const express = require('express');
const { erros } = require('../erros');
const { barbeariaPublica, agendamentoParaCliente, agendamentoParaEquipe, usuarioPublico } = require('../dominio/apresentacao');
const { normalizarTelefone, formatarTelefone } = require('../utils/telefone');
const { carregarBarbearia, autenticar, exigirPerfil, exigirTokenWebhook, lerToken } = require('./middlewares');

const EQUIPE = ['DONO', 'BARBEIRO', 'ATENDENTE'];
const corpo = (req) => (req.body && typeof req.body === 'object' ? req.body : {});

/** Rotas abertas: dados públicos da barbearia e login. */
function rotasPublicas({ servicos, relogio }) {
  const r = express.Router();
  const comBarbearia = carregarBarbearia(servicos.barbearias);

  r.get('/saude', (_req, res) => res.json({ status: 'ok', agora: relogio.agora() }));
  r.get('/barbearias', (_req, res) => res.json(servicos.barbearias.listar()));
  r.get('/barbearias/:slug', comBarbearia, (req, res) => res.json(barbeariaPublica(req.barbearia)));
  r.get('/barbearias/:slug/servicos', comBarbearia, (req, res) => res.json(servicos.agenda.listarServicos(req.barbearia.id)));
  r.get('/barbearias/:slug/barbeiros', comBarbearia, (req, res) => res.json(servicos.agenda.listarBarbeiros(req.barbearia.id)));

  r.get('/barbearias/:slug/horarios', comBarbearia, (req, res) => {
    const { barbeiroId, servicoId, data } = req.query;
    res.json({ data, horarios: servicos.agenda.horariosLivres({ barbearia: req.barbearia, barbeiroId, servicoId, data }) });
  });

  r.post('/barbearias/:slug/auth/codigo', comBarbearia, (req, res) => {
    const { telefone, tipo } = corpo(req);
    res.json(servicos.autenticacao.solicitarCodigo({ barbearia: req.barbearia, telefone, tipo }));
  });

  r.post('/barbearias/:slug/auth/verificar', comBarbearia, (req, res) => {
    const { telefone, codigo, tipo, nome } = corpo(req);
    res.json(servicos.autenticacao.verificarCodigo({ barbearia: req.barbearia, telefone, codigo, tipo, nome }));
  });

  return r;
}

/** Rotas que exigem login (cliente ou equipe). */
function rotasAutenticadas({ servicos }) {
  const r = express.Router();
  const logado = autenticar(servicos.autenticacao, servicos.barbearias);
  const cliente = [logado, exigirPerfil('CLIENTE')];
  const equipe = (...perfis) => [logado, exigirPerfil(...(perfis.length ? perfis : EQUIPE))];

  r.get('/eu', logado, (req, res) => res.json({
    usuario: usuarioPublico(req.sessao.tipo, req.sessao.usuario),
    barbearia: barbeariaPublica(req.barbearia),
  }));

  r.post('/auth/sair', logado, (req, res) => {
    servicos.autenticacao.encerrarSessao(lerToken(req));
    res.status(204).end();
  });

  // ----- Cliente -----
  r.post('/agendamentos', cliente, (req, res) => {
    const { barbeiroId, servicoId, inicio } = corpo(req);
    const agendamento = servicos.agenda.agendar({
      barbearia: req.barbearia, clienteId: req.sessao.usuario.id, barbeiroId, servicoId, inicio,
    });
    res.status(201).json(agendamentoParaCliente(agendamento));
  });

  r.get('/agendamentos/meus', cliente, (req, res) => {
    res.json(servicos.agenda.listarDoCliente(req.barbearia.id, req.sessao.usuario.id).map(agendamentoParaCliente));
  });

  r.post('/agendamentos/:id/cancelar', cliente, (req, res) => {
    const agendamento = servicos.agenda.cancelarPeloCliente({
      barbeariaId: req.barbearia.id, clienteId: req.sessao.usuario.id, agendamentoId: req.params.id,
    });
    res.json(agendamentoParaCliente(agendamento));
  });

  // ----- Equipe -----
  r.get('/painel/barbeiros', equipe(), (req, res) => res.json(servicos.agenda.listarBarbeiros(req.barbearia.id)));

  r.get('/painel/agenda', equipe(), (req, res) => {
    const { data, barbeiroId } = req.query;
    const lista = servicos.equipe.agendaDoDia({ barbeariaId: req.barbearia.id, funcionario: req.sessao.usuario, data, barbeiroId });
    res.json({ data, agendamentos: lista.map(agendamentoParaEquipe) });
  });

  r.post('/painel/encaixes', equipe('DONO', 'ATENDENTE'), (req, res) => {
    const { telefone, nome, barbeiroId, servicoId, inicio } = corpo(req);
    const agendamento = servicos.agenda.encaixar({ barbearia: req.barbearia, telefone, nome, barbeiroId, servicoId, inicio });
    res.status(201).json(agendamentoParaEquipe(agendamento));
  });

  r.post('/painel/agendamentos/:id/atendimento', equipe('DONO', 'BARBEIRO'), (req, res) => {
    const agendamento = servicos.equipe.registrarAtendimento({
      barbeariaId: req.barbearia.id, funcionario: req.sessao.usuario, agendamentoId: req.params.id,
      valorCobradoCentavos: corpo(req).valorCobradoCentavos,
    });
    res.json(agendamentoParaEquipe(agendamento));
  });

  r.post('/painel/agendamentos/:id/falta', equipe(), (req, res) => {
    const agendamento = servicos.equipe.registrarFalta({
      barbeariaId: req.barbearia.id, funcionario: req.sessao.usuario, agendamentoId: req.params.id,
    });
    res.json(agendamentoParaEquipe(agendamento));
  });

  r.get('/painel/fechamento', equipe('DONO', 'BARBEIRO'), (req, res) => {
    res.json(servicos.equipe.fechamentoDoDia({ barbeariaId: req.barbearia.id, funcionario: req.sessao.usuario, data: req.query.data }));
  });

  r.get('/painel/faltas', equipe('DONO'), (req, res) => {
    const historico = servicos.equipe.historicoDeFaltas({ barbeariaId: req.barbearia.id });
    historico.clientes = historico.clientes.map((c) => ({ ...c, telefone: formatarTelefone(c.telefone) }));
    res.json(historico);
  });

  r.put('/painel/aparencia', equipe('DONO'), (req, res) => {
    const { logoUrl, corPrimaria, corSecundaria } = corpo(req);
    const barbearia = servicos.barbearias.configurarVisual({ barbeariaId: req.barbearia.id, logoUrl, corPrimaria, corSecundaria });
    res.json(barbeariaPublica(barbearia));
  });

  return r;
}

/** Webhook do WhatsApp e, em modo demonstração, o simulador. */
function rotasIntegracao({ servicos, relogio, config, whatsapp, repos }) {
  const r = express.Router();

  const responderMensagem = (req, res) => {
    const { barbearia, telefone, texto } = corpo(req);
    res.json(servicos.lembretes.processarResposta({ barbearia: servicos.barbearias.obterPorSlug(barbearia), telefone, texto }));
  };

  r.post('/webhooks/whatsapp', exigirTokenWebhook(config.tokenWebhookWhatsApp), responderMensagem);

  if (!config.modoDemonstracao) return r;

  // ----- Somente em modo demonstração -----
  r.get('/demo/contatos', (req, res) => {
    const barbearia = servicos.barbearias.obterPorSlug(req.query.b);
    const contatos = repos.clientes.listarTodos(barbearia.id).map((c) => ({ nome: c.nome, papel: 'CLIENTE', telefone: c.telefone }))
      .concat(repos.funcionarios.listarTodos(barbearia.id).map((f) => ({ nome: f.nome, papel: f.perfil, telefone: f.telefone })));
    res.json(contatos.map((c) => ({ ...c, telefoneFormatado: formatarTelefone(c.telefone) })));
  });

  r.get('/demo/whatsapp', (req, res) => {
    const barbearia = servicos.barbearias.obterPorSlug(req.query.b);
    const telefone = normalizarTelefone(req.query.telefone);
    if (!telefone) throw erros.validacao('Telefone inválido.');
    res.json({ telefone: formatarTelefone(telefone), mensagens: whatsapp.conversa(barbearia.id, telefone) });
  });

  r.post('/demo/whatsapp/responder', responderMensagem);

  r.post('/demo/rotinas/executar', (_req, res) => {
    const lembretes = servicos.lembretes.enviarLembretes();
    const liberacao = servicos.lembretes.liberarNaoConfirmados();
    res.json({ agora: relogio.agora(), lembretes, liberacao });
  });

  r.get('/demo/relogio', (_req, res) => res.json({ agora: relogio.agora(), deslocamentoMinutos: relogio.deslocamentoMinutos }));

  r.post('/demo/relogio/avancar', (req, res) => {
    const minutos = corpo(req).minutos;
    if (!Number.isInteger(minutos) || minutos < 1 || minutos > 7 * 1440) throw erros.validacao('Informe de 1 a 10080 minutos.');
    relogio.avancar(minutos);
    res.json({ agora: relogio.agora(), deslocamentoMinutos: relogio.deslocamentoMinutos });
  });

  r.post('/demo/relogio/reiniciar', (_req, res) => {
    relogio.reiniciar();
    res.json({ agora: relogio.agora(), deslocamentoMinutos: relogio.deslocamentoMinutos });
  });

  return r;
}

module.exports = { rotasPublicas, rotasAutenticadas, rotasIntegracao };
