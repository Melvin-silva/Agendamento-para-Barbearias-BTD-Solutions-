'use strict';

const crypto = require('node:crypto');
const { ErroNegocio, erros } = require('../erros');

/** Cabeçalhos de segurança em todas as respostas (RNF-05). */
function cabecalhosSeguranca(_req, res, next) {
  res.set({
    'X-Content-Type-Options': 'nosniff',
    'X-Frame-Options': 'DENY',
    'Referrer-Policy': 'no-referrer',
    'Content-Security-Policy':
      "default-src 'self'; img-src 'self' https: data:; script-src 'self'; style-src 'self'; " +
      "object-src 'none'; base-uri 'self'; frame-ancestors 'none'; form-action 'self'",
  });
  next();
}

/**
 * Libera a API para o app Flutter, que roda em outra origem (RNF-13).
 * O login é por token no cabeçalho Authorization (não por cookie), então liberar a origem
 * não permite que um site use a sessão de outra pessoa.
 * @param {string} origens '*' ou lista separada por vírgula (variável ORIGENS_PERMITIDAS)
 */
const liberarCors = (origens = '*') => (req, res, next) => {
  const origem = req.get('origin');
  const lista = origens.split(',').map((o) => o.trim());
  const permitida = origens === '*' ? '*' : (lista.includes(origem) ? origem : null);
  if (permitida) {
    res.set({
      'Access-Control-Allow-Origin': permitida,
      'Access-Control-Allow-Headers': 'Authorization, Content-Type',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, OPTIONS',
      'Access-Control-Max-Age': '600',
    });
    if (permitida !== '*') res.vary('Origin');
  }
  if (req.method === 'OPTIONS') return res.status(204).end();
  return next();
};

/** Carrega a barbearia do endereço (/api/barbearias/:slug/...). */
const carregarBarbearia = (barbeariaServico) => (req, _res, next) => {
  req.barbearia = barbeariaServico.obterPorSlug(req.params.slug);
  next();
};

const lerToken = (req) => {
  const cabecalho = req.get('authorization') || '';
  return cabecalho.startsWith('Bearer ') ? cabecalho.slice(7).trim() : null;
};

/**
 * Exige login. A barbearia de toda rota autenticada vem da sessão, nunca do pedido,
 * então um usuário não consegue ler dados de outra barbearia (RNF-03).
 */
const autenticar = (autenticacaoServico, barbeariaServico) => (req, _res, next) => {
  const sessao = autenticacaoServico.obterSessao(lerToken(req));
  if (!sessao) throw erros.naoAutenticado();
  req.sessao = sessao;
  req.barbearia = barbeariaServico.obterPorId(sessao.barbeariaId);
  next();
};

/** Restringe a rota a alguns perfis: CLIENTE, DONO, BARBEIRO, ATENDENTE (RN-14). */
const exigirPerfil = (...perfis) => (req, _res, next) => {
  if (!perfis.includes(req.sessao.perfil)) throw erros.proibido();
  next();
};

/** Protege o webhook do WhatsApp com um token compartilhado. */
const exigirTokenWebhook = (tokenEsperado) => (req, _res, next) => {
  const recebido = Buffer.from(String(req.get('x-webhook-token') || ''));
  const esperado = Buffer.from(tokenEsperado);
  if (recebido.length !== esperado.length || !crypto.timingSafeEqual(recebido, esperado)) throw erros.naoAutenticado('Token do webhook inválido.');
  next();
};

function rotaNaoEncontrada(_req, _res, next) {
  next(erros.naoEncontrado('Endereço não encontrado.'));
}

// eslint-disable-next-line no-unused-vars
const tratarErros = (logger) => (erro, _req, res, _next) => {
  if (erro instanceof ErroNegocio) {
    return res.status(erro.status).json({ erro: erro.codigo, mensagem: erro.message });
  }
  if (erro.type === 'entity.parse.failed') {
    return res.status(400).json({ erro: 'JSON_INVALIDO', mensagem: 'O corpo da requisição não é um JSON válido.' });
  }
  if (erro.type === 'entity.too.large') {
    return res.status(413).json({ erro: 'MUITO_GRANDE', mensagem: 'Requisição grande demais.' });
  }
  logger.error('[erro inesperado]', erro);
  return res.status(500).json({ erro: 'ERRO_INTERNO', mensagem: 'Erro inesperado. Tente de novo em instantes.' });
};

module.exports = {
  cabecalhosSeguranca, liberarCors, carregarBarbearia, autenticar, exigirPerfil, exigirTokenWebhook, rotaNaoEncontrada, tratarErros, lerToken,
};
