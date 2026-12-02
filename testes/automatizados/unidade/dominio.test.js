'use strict';

/* Testes de unidade das regras de domínio: máquina de estados, interpretação da resposta e agendador. */

const { STATUS, STATUS_QUE_OCUPAM_HORARIO, TRANSICOES, podeTransitar } = require('../../../src/dominio/statusAgendamento');
const { interpretarResposta } = require('../../../src/servicos/lembreteServico');
const { iniciarAgendador } = require('../../../src/jobs/agendador');

describe('CT-U06 máquina de estados do agendamento (diagrama 05)', () => {
  test.each([
    ['AGENDADO', 'AGUARDANDO_CONFIRMACAO'],
    ['AGENDADO', 'CANCELADO'],
    ['AGUARDANDO_CONFIRMACAO', 'CONFIRMADO'],
    ['AGUARDANDO_CONFIRMACAO', 'LIBERADO'],
    ['AGUARDANDO_CONFIRMACAO', 'CANCELADO'],
    ['CONFIRMADO', 'CONCLUIDO'],
    ['CONFIRMADO', 'FALTOU'],
    ['CONFIRMADO', 'CANCELADO'],
  ])('permite %s -> %s', (de, para) => {
    expect(podeTransitar(de, para)).toBe(true);
  });

  test.each([
    ['AGENDADO', 'LIBERADO'],
    ['CONFIRMADO', 'LIBERADO'],
    ['AGUARDANDO_CONFIRMACAO', 'CONCLUIDO'],
    ['CANCELADO', 'CONFIRMADO'],
    ['INEXISTENTE', 'CONFIRMADO'],
  ])('bloqueia %s -> %s', (de, para) => {
    expect(podeTransitar(de, para)).toBe(false);
  });

  test('estados finais não têm saída', () => {
    for (const final of ['CONCLUIDO', 'FALTOU', 'LIBERADO', 'CANCELADO']) expect(TRANSICOES[final]).toEqual([]);
  });

  test('liberado e cancelado não ocupam o horário (RN-01)', () => {
    expect(STATUS_QUE_OCUPAM_HORARIO).not.toContain(STATUS.LIBERADO);
    expect(STATUS_QUE_OCUPAM_HORARIO).not.toContain(STATUS.CANCELADO);
    expect(STATUS_QUE_OCUPAM_HORARIO).toContain(STATUS.CONFIRMADO);
  });
});

describe('CT-U07 interpretação da resposta ao lembrete (RN-07)', () => {
  test.each(['SIM', 'sim', 'Sim!', 's', '1', 'confirmo', 'Confirmado', 'ok', 'Sim, estarei lá'])('"%s" confirma', (texto) => {
    expect(interpretarResposta(texto)).toBe('CONFIRMAR');
  });

  test.each(['NÃO', 'nao', 'Não!', 'n', '2', 'cancelar', 'Cancela por favor'])('"%s" cancela', (texto) => {
    expect(interpretarResposta(texto)).toBe('CANCELAR');
  });

  test.each(['talvez', '', '   ', null, undefined, 'Simone'])('"%s" não é entendido', (texto) => {
    expect(interpretarResposta(texto)).toBeNull();
  });
});

describe('CT-U08 agendador (tarefa programada do diagrama 04)', () => {
  beforeEach(() => jest.useFakeTimers());
  afterEach(() => jest.useRealTimers());

  test('executa logo ao iniciar e depois a cada intervalo', () => {
    const servico = {
      enviarLembretes: jest.fn(() => ({ enviados: 1, falhas: 0 })),
      liberarNaoConfirmados: jest.fn(() => ({ liberados: 0 })),
    };
    const logger = { info: jest.fn(), error: jest.fn() };
    const agendador = iniciarAgendador({ lembreteServico: servico, intervaloMs: 60_000, logger });
    expect(servico.enviarLembretes).toHaveBeenCalledTimes(1);
    jest.advanceTimersByTime(120_000);
    expect(servico.enviarLembretes).toHaveBeenCalledTimes(3);
    expect(servico.liberarNaoConfirmados).toHaveBeenCalledTimes(3);
    expect(logger.info).toHaveBeenCalled();
    agendador.parar();
    jest.advanceTimersByTime(120_000);
    expect(servico.enviarLembretes).toHaveBeenCalledTimes(3);
  });

  test('um erro numa execução não derruba o agendador (RNF-08)', () => {
    const servico = {
      enviarLembretes: jest.fn(() => { throw new Error('banco ocupado'); }),
      liberarNaoConfirmados: jest.fn(() => ({ liberados: 0 })),
    };
    const logger = { info: jest.fn(), error: jest.fn() };
    const agendador = iniciarAgendador({ lembreteServico: servico, intervaloMs: 1000, logger });
    jest.advanceTimersByTime(1000);
    expect(logger.error).toHaveBeenCalledTimes(2);
    expect(servico.enviarLembretes).toHaveBeenCalledTimes(2);
    agendador.parar();
  });
});
