'use strict';

/** Parâmetros das regras de negócio, num lugar só para facilitar a manutenção (RNF-09). */
module.exports = Object.freeze({
  /** RF-03 / RN-04: o lembrete sai quando faltam 24h ou menos. */
  ANTECEDENCIA_LEMBRETE_MIN: 24 * 60,
  /** RF-04 / RN-05: sem confirmação até 2h antes, o horário é liberado. */
  LIMITE_CONFIRMACAO_MIN: 2 * 60,
  /** RF-08 / RN-13: o código de acesso vale 5 minutos. */
  VALIDADE_CODIGO_MIN: 5,
  /** RN-13: tentativas erradas permitidas por código. */
  MAX_TENTATIVAS_CODIGO: 5,
  /** RNF-05: códigos que um mesmo telefone pode pedir por hora. */
  MAX_CODIGOS_POR_HORA: 5,
  /** RNF-06: duração das sessões de login. */
  DURACAO_SESSAO_CLIENTE_MIN: 30 * 24 * 60,
  DURACAO_SESSAO_FUNCIONARIO_MIN: 12 * 60,
  /** RN-03: até quantos dias à frente o cliente pode marcar. */
  DIAS_MAXIMOS_ANTECEDENCIA: 60,
  /** RN-16: contraste mínimo entre a cor primária e o texto branco (WCAG AA). */
  CONTRASTE_MINIMO: 4.5,
});
