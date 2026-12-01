'use strict';

const { BarbeariaRepositorio } = require('./barbeariaRepositorio');
const { FuncionarioRepositorio, ClienteRepositorio } = require('./pessoasRepositorio');
const { ServicoRepositorio } = require('./servicoRepositorio');
const { AgendamentoRepositorio } = require('./agendamentoRepositorio');
const {
  LembreteRepositorio, AtendimentoRepositorio, CodigoAcessoRepositorio, SessaoRepositorio, MensagemRepositorio,
} = require('./apoioRepositorio');

function criarRepositorios(db) {
  return {
    barbearias: new BarbeariaRepositorio(db),
    funcionarios: new FuncionarioRepositorio(db),
    clientes: new ClienteRepositorio(db),
    servicos: new ServicoRepositorio(db),
    agendamentos: new AgendamentoRepositorio(db),
    lembretes: new LembreteRepositorio(db),
    atendimentos: new AtendimentoRepositorio(db),
    codigos: new CodigoAcessoRepositorio(db),
    sessoes: new SessaoRepositorio(db),
    mensagens: new MensagemRepositorio(db),
  };
}

module.exports = { criarRepositorios };
