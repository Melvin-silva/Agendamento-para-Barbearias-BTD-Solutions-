'use strict';

const { erros } = require('../erros');
const { podeTransitar, DESCRICAO } = require('./statusAgendamento');

/** Converte '12' ou 12 em 12; qualquer outra coisa vira null. */
function paraId(valor) {
  let n = NaN;
  if (typeof valor === 'number') n = valor;
  else if (typeof valor === 'string' && /^\d{1,15}$/.test(valor)) n = Number(valor);
  return Number.isSafeInteger(n) && n > 0 ? n : null;
}

const REGEX_NOME = /^\p{L}[\p{L}\p{M} '.-]{1,79}$/u;

/** RD-01: o nome é um dos dois únicos dados pessoais coletados. */
function validarNome(nome) {
  const limpo = typeof nome === 'string' ? nome.trim().replace(/\s+/g, ' ') : '';
  if (!REGEX_NOME.test(limpo)) throw erros.validacao('Informe o nome (de 2 a 80 letras).');
  return limpo;
}

/**
 * Aplica uma mudança de status respeitando a máquina de estados.
 * A atualização só acontece se o status no banco ainda for o lido (controle otimista).
 */
function transitar(repos, agendamento, novoStatus, agora) {
  if (!podeTransitar(agendamento.status, novoStatus)) {
    throw erros.regra('TRANSICAO_INVALIDA',
      `Este agendamento está ${DESCRICAO[agendamento.status]} e não pode ficar ${DESCRICAO[novoStatus]}.`);
  }
  const alterados = repos.agendamentos.atualizarStatus(agendamento.id, novoStatus, agora, agendamento.status);
  if (alterados === 0) {
    throw erros.conflito('ALTERADO_POR_OUTRO', 'O agendamento foi alterado por outra pessoa. Atualize a tela e tente de novo.');
  }
}

module.exports = { paraId, validarNome, transitar };
