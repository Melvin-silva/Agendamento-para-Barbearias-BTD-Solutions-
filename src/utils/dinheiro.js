'use strict';

/**
 * Calcula a comissão do barbeiro (RN-09). Valores em centavos inteiros (RD-03),
 * arredondando para o centavo mais próximo.
 * @param {number} valorCentavos valor cobrado, em centavos
 * @param {number} percentual percentual de comissão (0 a 100)
 */
function calcularComissao(valorCentavos, percentual) {
  if (!Number.isInteger(valorCentavos) || valorCentavos < 0) {
    throw new RangeError('O valor cobrado deve ser um número inteiro de centavos, maior ou igual a zero.');
  }
  if (typeof percentual !== 'number' || Number.isNaN(percentual) || percentual < 0 || percentual > 100) {
    throw new RangeError('O percentual de comissão deve estar entre 0 e 100.');
  }
  return Math.round((valorCentavos * percentual) / 100);
}

/** 5500 -> 'R$ 55,00' */
function formatarReais(centavos) {
  return (centavos / 100).toLocaleString('pt-BR', { style: 'currency', currency: 'BRL' });
}

module.exports = { calcularComissao, formatarReais };
