'use strict';

const { erros } = require('../erros');
const { STATUS } = require('../dominio/statusAgendamento');
const { paraId, transitar } = require('../dominio/validacoes');
const { calcularComissao } = require('../utils/dinheiro');
const { ehDataValida, somarDias, dataDe } = require('../utils/tempo');

const VALOR_MAXIMO_CENTAVOS = 1_000_000; // R$ 10.000,00

/**
 * Funções da área da equipe: agenda do dia (RF-09), registro de atendimento (RF-05),
 * registro de falta (RF-13), fechamento do dia (RF-06) e histórico de faltas (RF-10).
 * RN-14: o barbeiro só enxerga e altera o que é dele; dono e atendente veem tudo.
 */
class EquipeServico {
  constructor({ repos, relogio, transacao }) {
    this.repos = repos;
    this.relogio = relogio;
    this.transacao = transacao;
  }

  agendaDoDia({ barbeariaId, funcionario, data, barbeiroId }) {
    if (!ehDataValida(data)) throw erros.validacao('Data inválida. Use o formato AAAA-MM-DD.');
    let filtro = barbeiroId == null || barbeiroId === '' ? null : paraId(barbeiroId);
    if (barbeiroId != null && barbeiroId !== '' && !filtro) throw erros.validacao('Barbeiro inválido.');
    if (funcionario.perfil === 'BARBEIRO') {
      if (filtro && filtro !== funcionario.id) throw erros.proibido('Você só pode ver a sua própria agenda.');
      filtro = funcionario.id;
    }
    return this.repos.agendamentos.listarDoDia(barbeariaId, data, filtro);
  }

  obterParaAlterar(barbeariaId, funcionario, agendamentoId) {
    const id = paraId(agendamentoId);
    const agendamento = id && this.repos.agendamentos.buscarDetalhado(barbeariaId, id);
    if (!agendamento) throw erros.naoEncontrado('Agendamento não encontrado.');
    if (funcionario.perfil === 'BARBEIRO' && agendamento.barbeiroId !== funcionario.id) {
      throw erros.proibido('Você só pode alterar os seus próprios atendimentos.');
    }
    return agendamento;
  }

  /** RF-05 + RN-09: conclui o atendimento e grava a comissão do momento. */
  registrarAtendimento({ barbeariaId, funcionario, agendamentoId, valorCobradoCentavos }) {
    const ag = this.obterParaAlterar(barbeariaId, funcionario, agendamentoId);
    const agora = this.relogio.agora();
    if (ag.inicio > agora) {
      throw erros.regra('AINDA_NAO_COMECOU', 'Só é possível registrar o atendimento depois do horário de início.');
    }
    const valor = valorCobradoCentavos == null ? ag.servico.precoCentavos : valorCobradoCentavos;
    if (!Number.isInteger(valor) || valor < 0 || valor > VALOR_MAXIMO_CENTAVOS) {
      throw erros.validacao('Valor cobrado inválido.');
    }
    const barbeiro = this.repos.funcionarios.buscarPorId(barbeariaId, ag.barbeiroId);
    const percentual = barbeiro.percentualComissao ?? 0;

    this.transacao(() => {
      transitar(this.repos, ag, STATUS.CONCLUIDO, agora);
      this.repos.atendimentos.inserir({
        agendamentoId: ag.id,
        concluidoEm: agora,
        valorCobradoCentavos: valor,
        percentualComissao: percentual,
        valorComissaoCentavos: calcularComissao(valor, percentual),
      });
    });
    return this.repos.agendamentos.buscarDetalhado(barbeariaId, ag.id);
  }

  /** RF-13: registra que o cliente não apareceu (alimenta o RF-10). */
  registrarFalta({ barbeariaId, funcionario, agendamentoId }) {
    const ag = this.obterParaAlterar(barbeariaId, funcionario, agendamentoId);
    const agora = this.relogio.agora();
    if (ag.inicio > agora) {
      throw erros.regra('AINDA_NAO_COMECOU', 'Só é possível registrar falta depois do horário marcado.');
    }
    transitar(this.repos, ag, STATUS.FALTOU, agora);
    return this.repos.agendamentos.buscarDetalhado(barbeariaId, ag.id);
  }

  /** RF-06 + RN-10: totais do dia por barbeiro, com comissão. */
  fechamentoDoDia({ barbeariaId, funcionario, data }) {
    if (!ehDataValida(data)) throw erros.validacao('Data inválida. Use o formato AAAA-MM-DD.');
    const barbeiroId = funcionario.perfil === 'BARBEIRO' ? funcionario.id : null;
    const linhas = this.repos.atendimentos.listarDoDia(barbeariaId, data, barbeiroId);

    const porBarbeiro = new Map();
    for (const l of linhas) {
      if (!porBarbeiro.has(l.barbeiroId)) {
        porBarbeiro.set(l.barbeiroId, {
          barbeiroId: l.barbeiroId, barbeiro: l.barbeiroNome, quantidade: 0,
          totalCobradoCentavos: 0, totalComissaoCentavos: 0, atendimentos: [],
        });
      }
      const grupo = porBarbeiro.get(l.barbeiroId);
      grupo.quantidade++;
      grupo.totalCobradoCentavos += l.valorCobradoCentavos;
      grupo.totalComissaoCentavos += l.valorComissaoCentavos;
      grupo.atendimentos.push({
        agendamentoId: l.agendamentoId, inicio: l.inicio, cliente: l.clienteNome, servico: l.servicoNome,
        valorCobradoCentavos: l.valorCobradoCentavos, percentualComissao: l.percentualComissao,
        valorComissaoCentavos: l.valorComissaoCentavos,
      });
    }

    const barbeiros = [...porBarbeiro.values()];
    const totalCobrado = barbeiros.reduce((s, b) => s + b.totalCobradoCentavos, 0);
    const totalComissao = barbeiros.reduce((s, b) => s + b.totalComissaoCentavos, 0);
    return {
      data,
      barbeiros,
      totais: {
        quantidade: linhas.length,
        totalCobradoCentavos: totalCobrado,
        totalComissaoCentavos: totalComissao,
        totalBarbeariaCentavos: totalCobrado - totalComissao,
      },
    };
  }

  /** RF-10 + RN-12: histórico de faltas (só exibe; não bloqueia ninguém). */
  historicoDeFaltas({ barbeariaId }) {
    const agora = this.relogio.agora();
    const desde = `${somarDias(dataDe(agora), -60)} 00:00`;
    const taxa = ({ faltas, comparecimentos }) => {
      const total = faltas + comparecimentos;
      return { faltas, comparecimentos, taxaFaltasPercentual: total ? Math.round((faltas / total) * 1000) / 10 : 0 };
    };
    return {
      indicador: {
        periodo: { desde: dataDe(desde), ate: dataDe(agora) },
        geral: taxa(this.repos.agendamentos.contarFaltasEComparecimentos(barbeariaId, desde, agora)),
        horarioNobre: taxa(this.repos.agendamentos.contarFaltasEComparecimentos(barbeariaId, desde, agora, true)),
        metaPercentual: 10,
      },
      clientes: this.repos.agendamentos.resumoFaltasPorCliente(barbeariaId),
    };
  }
}

module.exports = { EquipeServico };
