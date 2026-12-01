'use strict';

const REGEX_COR_HEX = /^#[0-9a-fA-F]{6}$/;

const ehCorHex = (valor) => typeof valor === 'string' && REGEX_COR_HEX.test(valor);

/** Luminância relativa segundo a WCAG 2.1. */
function luminancia(hex) {
  const canais = [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16) / 255);
  const [r, g, b] = canais.map((c) => (c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4));
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

/** Razão de contraste entre duas cores (1 a 21). */
function contraste(corA, corB) {
  const [maior, menor] = [luminancia(corA), luminancia(corB)].sort((a, b) => b - a);
  return (maior + 0.05) / (menor + 0.05);
}

module.exports = { ehCorHex, contraste };
