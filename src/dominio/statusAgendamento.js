'use strict';

/*
 * Máquina de estados do agendamento.
 * Diagrama correspondente: modelagem/05-estados-agendamento.puml
 */

const STATUS = Object.freeze({
  AGENDADO: 'AGENDADO',
  AGUARDANDO_CONFIRMACAO: 'AGUARDANDO_CONFIRMACAO',
  CONFIRMADO: 'CONFIRMADO',
  CONCLUIDO: 'CONCLUIDO',
  FALTOU: 'FALTOU',
  LIBERADO: 'LIBERADO',
  CANCELADO: 'CANCELADO',
});

/** Status que ocupam o horário do barbeiro (RN-01). */
const STATUS_QUE_OCUPAM_HORARIO = Object.freeze([
  STATUS.AGENDADO, STATUS.AGUARDANDO_CONFIRMACAO, STATUS.CONFIRMADO, STATUS.CONCLUIDO,
]);

const TRANSICOES = Object.freeze({
  [STATUS.AGENDADO]: [STATUS.AGUARDANDO_CONFIRMACAO, STATUS.CANCELADO, STATUS.CONCLUIDO, STATUS.FALTOU],
  [STATUS.AGUARDANDO_CONFIRMACAO]: [STATUS.CONFIRMADO, STATUS.LIBERADO, STATUS.CANCELADO],
  [STATUS.CONFIRMADO]: [STATUS.CANCELADO, STATUS.CONCLUIDO, STATUS.FALTOU],
  [STATUS.CONCLUIDO]: [],
  [STATUS.FALTOU]: [],
  [STATUS.LIBERADO]: [],
  [STATUS.CANCELADO]: [],
});

const DESCRICAO = Object.freeze({
  AGENDADO: 'agendado',
  AGUARDANDO_CONFIRMACAO: 'aguardando confirmação',
  CONFIRMADO: 'confirmado',
  CONCLUIDO: 'concluído',
  FALTOU: 'com falta registrada',
  LIBERADO: 'liberado',
  CANCELADO: 'cancelado',
});

const podeTransitar = (de, para) => (TRANSICOES[de] || []).includes(para);

module.exports = { STATUS, STATUS_QUE_OCUPAM_HORARIO, TRANSICOES, DESCRICAO, podeTransitar };
