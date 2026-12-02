'use strict';

/* Testes de unidade das funções puras (tempo, telefone, dinheiro, cores, validações). */

const tempo = require('../../../src/utils/tempo');
const { normalizarTelefone, formatarTelefone, mascararTelefone } = require('../../../src/utils/telefone');
const { calcularComissao, formatarReais } = require('../../../src/utils/dinheiro');
const { ehCorHex, contraste } = require('../../../src/utils/cores');
const { paraId, validarNome } = require('../../../src/dominio/validacoes');
const { criarRelogioFixo, criarRelogioReal } = require('../../../src/utils/relogio');

describe('CT-U01 tempo (RD-04)', () => {
  test('soma minutos atravessando dia, mês e ano', () => {
    expect(tempo.somarMinutos('2026-12-31 23:30', 60)).toBe('2027-01-01 00:30');
    expect(tempo.somarMinutos('2026-03-01 00:10', -20)).toBe('2026-02-28 23:50');
    expect(tempo.somarDias('2026-12-01', -1)).toBe('2026-11-30');
  });

  test('calcula diferença em minutos', () => {
    expect(tempo.diferencaMinutos('2026-12-02 15:00', '2026-12-01 15:00')).toBe(1440);
  });

  test('rejeita datas e horas impossíveis ou mal formatadas', () => {
    expect(tempo.ehDataHoraValida('2026-12-01 15:00')).toBe(true);
    expect(tempo.ehDataHoraValida('2026-02-30 10:00')).toBe(false);
    expect(tempo.ehDataHoraValida('2026-12-01 24:00')).toBe(false);
    expect(tempo.ehDataHoraValida('2026-12-01 9:00')).toBe(false);
    expect(tempo.ehDataHoraValida(20261201)).toBe(false);
    expect(tempo.ehDataValida('2026-12-01')).toBe(true);
    expect(tempo.ehDataValida('2026-13-01')).toBe(false);
    expect(tempo.ehHoraValida('23:59')).toBe(true);
    expect(tempo.ehHoraValida('24:00')).toBe(false);
    expect(() => tempo.paraMinutos('ontem')).toThrow(TypeError);
  });

  test('converte o instante para o horário de Recife (UTC-3)', () => {
    expect(tempo.agoraNoFuso('America/Recife', new Date('2026-12-01T13:00:00Z'))).toBe('2026-12-01 10:00');
    expect(tempo.agoraNoFuso('America/Recife', new Date('2026-12-01T02:30:00Z'))).toBe('2026-11-30 23:30');
  });

  test('formata para exibição', () => {
    expect(tempo.formatarDataHoraBR('2026-09-25 15:00')).toBe('25/09 às 15:00');
    expect(tempo.minutosParaHora(9 * 60 + 5)).toBe('09:05');
    expect(tempo.dataDe('2026-09-25 15:00')).toBe('2026-09-25');
    expect(tempo.horaDe('2026-09-25 15:00')).toBe('15:00');
  });

  test('relógio fixo avança e reinicia; relógio real aceita adiantamento', () => {
    const fixo = criarRelogioFixo('2026-12-01 10:00');
    fixo.avancar(90);
    expect(fixo.agora()).toBe('2026-12-01 11:30');
    fixo.definir('2026-12-05 08:00');
    expect(fixo.agora()).toBe('2026-12-05 08:00');
    fixo.reiniciar();
    expect(fixo.agora()).toBe('2026-12-01 10:00');
    expect(fixo.deslocamentoMinutos).toBe(0);

    const real = criarRelogioReal('America/Recife');
    const antes = real.agora();
    real.avancar(1440);
    expect(real.deslocamentoMinutos).toBe(1440);
    expect(tempo.diferencaMinutos(real.agora(), antes)).toBeGreaterThanOrEqual(1440);
    real.reiniciar();
    expect(real.deslocamentoMinutos).toBe(0);
  });
});

describe('CT-U02 telefone (RD-02)', () => {
  test.each([
    ['(81) 99999-0001', '5581999990001'],
    ['+55 81 99999-0001', '5581999990001'],
    ['81999990001', '5581999990001'],
    ['(81) 3333-4444', '558133334444'],
    [81999990001, '5581999990001'],
  ])('normaliza %p', (entrada, esperado) => {
    expect(normalizarTelefone(entrada)).toBe(esperado);
  });

  test.each([['123'], ['(81) 89999-0001'], ['(01) 99999-0001'], [''], [null], [{}], ['5581']])('rejeita %p', (entrada) => {
    expect(normalizarTelefone(entrada)).toBeNull();
  });

  test('formata e mascara sem expor o número inteiro', () => {
    expect(formatarTelefone('5581999990001')).toBe('(81) 99999-0001');
    expect(formatarTelefone('558133334444')).toBe('(81) 3333-4444');
    expect(mascararTelefone('5581999990001')).toBe('(81) *****-0001');
  });
});

describe('CT-U03 comissão (RN-09, RD-03)', () => {
  test.each([
    [5500, 40, 2200],
    [3500, 45, 1575],
    [999, 33.3, 333],
    [0, 50, 0],
    [3500, 0, 0],
    [3500, 100, 3500],
  ])('%p centavos com %p%% = %p', (valor, percentual, esperado) => {
    expect(calcularComissao(valor, percentual)).toBe(esperado);
  });

  test.each([[-1, 40], [10.5, 40], [1000, -1], [1000, 101], [1000, Number.NaN], [1000, '40']])(
    'recusa entrada inválida (%p, %p)', (valor, percentual) => {
      expect(() => calcularComissao(valor, percentual)).toThrow(RangeError);
    });

  test('formata em reais', () => {
    expect(formatarReais(5500)).toMatch(/R\$\s55,00/);
  });
});

describe('CT-U04 cores e contraste (RN-16)', () => {
  test('valida formato #RRGGBB', () => {
    expect(ehCorHex('#1f2937')).toBe(true);
    expect(ehCorHex('#FFF')).toBe(false);
    expect(ehCorHex('red')).toBe(false);
    expect(ehCorHex(null)).toBe(false);
  });

  test('calcula contraste WCAG', () => {
    expect(contraste('#000000', '#ffffff')).toBeCloseTo(21, 1);
    expect(contraste('#ffffff', '#ffffff')).toBeCloseTo(1, 5);
    expect(contraste('#1f2937', '#ffffff')).toBeGreaterThan(4.5);
    expect(contraste('#ffff00', '#ffffff')).toBeLessThan(4.5);
  });
});

describe('CT-U05 validações de entrada', () => {
  test('paraId aceita só inteiros positivos', () => {
    expect(paraId(5)).toBe(5);
    expect(paraId('12')).toBe(12);
    expect(paraId('0')).toBeNull();
    expect(paraId('-3')).toBeNull();
    expect(paraId('1.5')).toBeNull();
    expect(paraId('1 OR 1=1')).toBeNull();
    expect(paraId(['1'])).toBeNull();
    expect(paraId(undefined)).toBeNull();
  });

  test('validarNome limpa espaços e recusa conteúdo perigoso (RD-01)', () => {
    expect(validarNome('  João   da Silva ')).toBe('João da Silva');
    expect(validarNome("D'Ávila")).toBe("D'Ávila");
    expect(() => validarNome('A')).toThrow('Informe o nome');
    expect(() => validarNome('<script>alert(1)</script>')).toThrow();
    expect(() => validarNome('123')).toThrow();
    expect(() => validarNome(undefined)).toThrow();
    expect(() => validarNome('a'.repeat(81))).toThrow();
  });
});
