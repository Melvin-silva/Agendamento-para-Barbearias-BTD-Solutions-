'use strict';

/**
 * Normaliza um telefone brasileiro para o formato usado pelo WhatsApp (RD-02):
 * 55 + DDD + número, só dígitos. Ex.: '(81) 99999-0001' -> '5581999990001'.
 * Retorna null se o número não for válido.
 */
function normalizarTelefone(valor) {
  if (typeof valor !== 'string' && typeof valor !== 'number') return null;
  let digitos = String(valor).replace(/\D/g, '');
  if (digitos.length === 10 || digitos.length === 11) digitos = `55${digitos}`;
  if (!/^55[1-9][1-9]\d{8,9}$/.test(digitos)) return null;
  const local = digitos.slice(4);
  if (local.length === 9 && local[0] !== '9') return null; // celular tem 9 dígitos e começa com 9
  return digitos;
}

/** '5581999990001' -> '(81) 99999-0001' */
function formatarTelefone(numero) {
  const ddd = numero.slice(2, 4);
  const local = numero.slice(4);
  const corte = local.length === 9 ? 5 : 4;
  return `(${ddd}) ${local.slice(0, corte)}-${local.slice(corte)}`;
}

/** Versão mascarada para logs, sem expor o número completo (RNF-05). */
function mascararTelefone(numero) {
  return `(${numero.slice(2, 4)}) *****-${numero.slice(-4)}`;
}

module.exports = { normalizarTelefone, formatarTelefone, mascararTelefone };
