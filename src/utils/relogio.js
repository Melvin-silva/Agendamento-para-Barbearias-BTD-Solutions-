'use strict';

const { agoraNoFuso, somarMinutos } = require('./tempo');

/*
 * O relógio é injetado nos serviços (em vez de usar `new Date()` direto) para que
 * as regras de 24h e 2h possam ser testadas sem esperar o tempo passar (RNF-09).
 */

/** Relógio real, no fuso da barbearia. Em modo demonstração pode ser adiantado. */
function criarRelogioReal(fuso = 'America/Recife') {
  let deslocamentoMinutos = 0;
  return {
    agora: () => somarMinutos(agoraNoFuso(fuso), deslocamentoMinutos),
    avancar(minutos) { deslocamentoMinutos += minutos; },
    reiniciar() { deslocamentoMinutos = 0; },
    get deslocamentoMinutos() { return deslocamentoMinutos; },
  };
}

/** Relógio parado num horário fixo, usado nos testes automatizados. */
function criarRelogioFixo(inicial) {
  let atual = inicial;
  return {
    agora: () => atual,
    definir(valor) { atual = valor; },
    avancar(minutos) { atual = somarMinutos(atual, minutos); },
    reiniciar() { atual = inicial; },
    get deslocamentoMinutos() { return 0; },
  };
}

module.exports = { criarRelogioReal, criarRelogioFixo };
