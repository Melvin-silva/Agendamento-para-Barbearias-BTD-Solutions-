'use strict';

/*
 * Converte objetos internos no que cada público pode ver.
 * O cliente nunca recebe telefone de barbeiro nem percentual de comissão (RNF-03 / LGPD).
 */

const { formatarTelefone } = require('../utils/telefone');

const barbeariaPublica = (b) => ({
  nome: b.nome,
  slug: b.slug,
  logoUrl: b.logoUrl,
  corPrimaria: b.corPrimaria,
  corSecundaria: b.corSecundaria,
  abreAs: b.abreAs,
  fechaAs: b.fechaAs,
});

const agendamentoParaCliente = (a) => ({
  id: a.id,
  inicio: a.inicio,
  fim: a.fim,
  status: a.status,
  servico: a.servico.nome,
  precoCentavos: a.servico.precoCentavos,
  barbeiro: a.barbeiro.nome,
  barbearia: a.barbeariaNome,
});

const agendamentoParaEquipe = (a) => ({
  id: a.id,
  inicio: a.inicio,
  fim: a.fim,
  status: a.status,
  origem: a.origem,
  barbeiroId: a.barbeiroId,
  barbeiro: a.barbeiro.nome,
  cliente: { nome: a.cliente.nome, telefone: formatarTelefone(a.cliente.telefone) },
  servico: { nome: a.servico.nome, precoCentavos: a.servico.precoCentavos, duracaoMinutos: a.servico.duracaoMinutos },
  atendimento: a.atendimento,
});

function usuarioPublico(tipo, usuario) {
  if (tipo === 'CLIENTE') {
    return { id: usuario.id, nome: usuario.nome, telefone: formatarTelefone(usuario.telefone), perfil: 'CLIENTE' };
  }
  return { id: usuario.id, nome: usuario.nome, perfil: usuario.perfil };
}

module.exports = { barbeariaPublica, agendamentoParaCliente, agendamentoParaEquipe, usuarioPublico };
