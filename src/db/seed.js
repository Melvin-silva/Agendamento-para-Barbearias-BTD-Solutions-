'use strict';

/*
 * Dados de demonstração (fictícios). Criados automaticamente na primeira execução
 * ou recriados com `npm run seed`. As datas são relativas ao dia de hoje.
 */

const fs = require('node:fs');
const { criarRepositorios } = require('../repositorios');
const { calcularComissao } = require('../utils/dinheiro');
const { somarMinutos, somarDias, dataDe, diferencaMinutos } = require('../utils/tempo');

const BARBEARIAS = [
  {
    dados: { nome: 'Barbearia do Cauã', slug: 'barbearia-do-caua', corPrimaria: '#1f2937', corSecundaria: '#c9a227' },
    equipe: [
      { nome: 'Ricardo Lima', telefone: '5581900000001', perfil: 'DONO' },
      { nome: 'Cauã Silva', telefone: '5581900000002', perfil: 'BARBEIRO', percentualComissao: 40 },
      { nome: 'Rafael Costa', telefone: '5581900000003', perfil: 'BARBEIRO', percentualComissao: 50 },
      { nome: 'Júlia Santos', telefone: '5581900000004', perfil: 'ATENDENTE' },
    ],
    servicos: [
      { nome: 'Corte', precoCentavos: 3500, duracaoMinutos: 30 },
      { nome: 'Barba', precoCentavos: 2500, duracaoMinutos: 30 },
      { nome: 'Corte + barba', precoCentavos: 5500, duracaoMinutos: 60 },
    ],
    clientes: [
      { nome: 'Marcos Oliveira', telefone: '5581911110001' },
      { nome: 'Paulo Souza', telefone: '5581911110002' },
      { nome: 'Lucas Ferreira', telefone: '5581911110003' },
      { nome: 'André Gomes', telefone: '5581911110004' },
      { nome: 'Gustavo Ramos', telefone: '5581911110005' },
    ],
    // [dias a partir de hoje, hora, cliente, barbeiro, serviço, status previsto]
    agenda: [
      [-28, '15:30', 'André Gomes', 'Cauã Silva', 'Corte', 'CONCLUIDO'],
      [-27, '09:00', 'Lucas Ferreira', 'Rafael Costa', 'Corte', 'CONCLUIDO'],
      [-21, '17:00', 'Paulo Souza', 'Cauã Silva', 'Barba', 'FALTOU'],
      [-20, '11:00', 'Marcos Oliveira', 'Cauã Silva', 'Corte', 'CONCLUIDO'],
      [-14, '16:00', 'Paulo Souza', 'Rafael Costa', 'Corte', 'CONCLUIDO'],
      [-13, '10:00', 'André Gomes', 'Cauã Silva', 'Corte + barba', 'CONCLUIDO'],
      [-8, '14:00', 'Lucas Ferreira', 'Cauã Silva', 'Corte', 'FALTOU'],
      [-7, '09:30', 'Marcos Oliveira', 'Rafael Costa', 'Corte + barba', 'CONCLUIDO'],
      [-6, '18:00', 'Paulo Souza', 'Cauã Silva', 'Corte', 'FALTOU'],
      [-3, '17:30', 'André Gomes', 'Rafael Costa', 'Corte', 'CONCLUIDO'],
      [-2, '15:00', 'Lucas Ferreira', 'Cauã Silva', 'Barba', 'CONCLUIDO'],
      [-1, '10:00', 'Marcos Oliveira', 'Cauã Silva', 'Corte', 'CONCLUIDO'],
      [-1, '11:00', 'Paulo Souza', 'Rafael Costa', 'Corte + barba', 'FALTOU'],
      [0, '09:00', 'Marcos Oliveira', 'Cauã Silva', 'Corte', 'CONCLUIDO'],
      [0, '10:00', 'Lucas Ferreira', 'Rafael Costa', 'Corte + barba', 'CONCLUIDO'],
      [0, '11:30', 'André Gomes', 'Cauã Silva', 'Barba', 'FALTOU'],
      [0, '14:00', 'Paulo Souza', 'Cauã Silva', 'Corte + barba', 'CONCLUIDO'],
      [0, '15:00', 'Gustavo Ramos', 'Rafael Costa', 'Corte', 'CONCLUIDO'],
      [0, '16:30', 'André Gomes', 'Rafael Costa', 'Barba', 'CONCLUIDO'],
      [0, '17:00', 'Lucas Ferreira', 'Cauã Silva', 'Corte', 'AGENDADO'],
      [1, '10:00', 'Marcos Oliveira', 'Cauã Silva', 'Corte + barba', 'AGENDADO'],
      [1, '15:00', 'Paulo Souza', 'Rafael Costa', 'Corte', 'AGENDADO'],
      [1, '16:00', 'Gustavo Ramos', 'Cauã Silva', 'Corte', 'AGENDADO'],
    ],
  },
  {
    dados: { nome: 'Navalha de Ouro', slug: 'navalha-de-ouro', corPrimaria: '#7c2d12', corSecundaria: '#ca8a04' },
    equipe: [
      { nome: 'Fernanda Rocha', telefone: '5581900000011', perfil: 'DONO' },
      { nome: 'Bruno Alves', telefone: '5581900000012', perfil: 'BARBEIRO', percentualComissao: 45 },
    ],
    servicos: [
      { nome: 'Corte', precoCentavos: 4000, duracaoMinutos: 30 },
      { nome: 'Corte + barba', precoCentavos: 6500, duracaoMinutos: 60 },
    ],
    clientes: [{ nome: 'Tiago Melo', telefone: '5581922220001' }],
    agenda: [
      [-1, '10:00', 'Tiago Melo', 'Bruno Alves', 'Corte', 'CONCLUIDO'],
      [1, '11:00', 'Tiago Melo', 'Bruno Alves', 'Corte + barba', 'AGENDADO'],
    ],
  },
];

/** Ajusta o status previsto ao horário atual: o que já passou fica concluído (ou falta). */
function statusReal(inicio, fim, previsto, agora) {
  if (fim <= agora) return previsto === 'FALTOU' ? 'FALTOU' : 'CONCLUIDO';
  if (inicio <= agora) return 'CONFIRMADO';
  if (previsto === 'AGENDADO' && diferencaMinutos(inicio, agora) > 120) return 'AGENDADO';
  return 'CONFIRMADO';
}

function popularDemonstracao(db, relogio) {
  const repos = criarRepositorios(db);
  const agora = relogio.agora();
  const hoje = dataDe(agora);

  for (const modelo of BARBEARIAS) {
    const barbearia = repos.barbearias.inserir(modelo.dados);
    const equipe = new Map(modelo.equipe.map((f) => [f.nome, repos.funcionarios.inserir({ barbeariaId: barbearia.id, ...f })]));
    const servicos = new Map(modelo.servicos.map((s) => [s.nome, repos.servicos.inserir({ barbeariaId: barbearia.id, ...s })]));
    const clientes = new Map(modelo.clientes.map((c) => [c.nome, repos.clientes.inserir({
      barbeariaId: barbearia.id, ...c, criadoEm: `${somarDias(hoje, -40)} 12:00`,
    })]));

    for (const [dias, hora, nomeCliente, nomeBarbeiro, nomeServico, previsto] of modelo.agenda) {
      const barbeiro = equipe.get(nomeBarbeiro);
      const servico = servicos.get(nomeServico);
      const inicio = `${somarDias(hoje, dias)} ${hora}`;
      const fim = somarMinutos(inicio, servico.duracaoMinutos);
      const status = statusReal(inicio, fim, previsto, agora);
      const criadoEm = somarMinutos(inicio, -3 * 1440);
      const id = repos.agendamentos.inserir({
        barbeariaId: barbearia.id, clienteId: clientes.get(nomeCliente).id, barbeiroId: barbeiro.id,
        servicoId: servico.id, inicio, fim, status, origem: 'APP', criadoEm: criadoEm < agora ? criadoEm : agora,
      });
      if (status === 'CONCLUIDO') {
        repos.atendimentos.inserir({
          agendamentoId: id,
          concluidoEm: fim,
          valorCobradoCentavos: servico.precoCentavos,
          percentualComissao: barbeiro.percentualComissao,
          valorComissaoCentavos: calcularComissao(servico.precoCentavos, barbeiro.percentualComissao),
        });
      }
    }
  }
}

if (require.main === module) {
  const config = require('../config');
  const { abrirBanco } = require('./banco');
  const { criarRelogioReal } = require('../utils/relogio');
  for (const sufixo of ['', '-wal', '-shm']) fs.rmSync(config.caminhoBanco + sufixo, { force: true });
  const db = abrirBanco(config.caminhoBanco);
  popularDemonstracao(db, criarRelogioReal(config.fusoHorario));
  db.close();
  console.log(`Banco recriado com dados de demonstração em ${config.caminhoBanco}`);
}

module.exports = { popularDemonstracao };
