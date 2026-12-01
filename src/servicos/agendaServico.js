'use strict';

const { erros } = require('../erros');
const R = require('../dominio/regras');
const { STATUS } = require('../dominio/statusAgendamento');
const { paraId, validarNome, transitar } = require('../dominio/validacoes');
const { normalizarTelefone } = require('../utils/telefone');
const {
  somarMinutos, somarDias, diferencaMinutos, ehDataHoraValida, ehDataValida,
  horaParaMinutos, minutosParaHora, dataDe, horaDe,
} = require('../utils/tempo');

/**
 * Agendamento de horários.
 * RF-01 (agendar), RF-02 / RN-01 (sem conflito), RF-11 (encaixe), RF-12 (cancelar).
 */
class AgendaServico {
  constructor({ repos, relogio, transacao }) {
    this.repos = repos;
    this.relogio = relogio;
    this.transacao = transacao;
  }

  listarServicos(barbeariaId) {
    return this.repos.servicos.listarAtivos(barbeariaId)
      .map(({ id, nome, precoCentavos, duracaoMinutos }) => ({ id, nome, precoCentavos, duracaoMinutos }));
  }

  listarBarbeiros(barbeariaId) {
    return this.repos.funcionarios.listarBarbeiros(barbeariaId).map(({ id, nome }) => ({ id, nome }));
  }

  obterBarbeiro(barbeariaId, barbeiroId) {
    const id = paraId(barbeiroId);
    if (!id) throw erros.validacao('Escolha um barbeiro.');
    const barbeiro = this.repos.funcionarios.buscarPorId(barbeariaId, id);
    if (!barbeiro || barbeiro.perfil !== 'BARBEIRO' || !barbeiro.ativo) throw erros.naoEncontrado('Barbeiro não encontrado.');
    return barbeiro;
  }

  obterServico(barbeariaId, servicoId) {
    const id = paraId(servicoId);
    if (!id) throw erros.validacao('Escolha um serviço.');
    const servico = this.repos.servicos.buscarPorId(barbeariaId, id);
    if (!servico || !servico.ativo) throw erros.naoEncontrado('Serviço não encontrado.');
    return servico;
  }

  /** Horários livres ('HH:MM') do barbeiro no dia, para a duração do serviço. */
  horariosLivres({ barbearia, barbeiroId, servicoId, data }) {
    if (!ehDataValida(data)) throw erros.validacao('Data inválida. Use o formato AAAA-MM-DD.');
    const barbeiro = this.obterBarbeiro(barbearia.id, barbeiroId);
    const servico = this.obterServico(barbearia.id, servicoId);
    const agora = this.relogio.agora();
    if (data < dataDe(agora) || data > somarDias(dataDe(agora), R.DIAS_MAXIMOS_ANTECEDENCIA)) return [];

    const ocupados = this.repos.agendamentos.listarOcupadosNoDia(barbeiro.id, data);
    const abre = horaParaMinutos(barbearia.abreAs);
    const fecha = horaParaMinutos(barbearia.fechaAs);
    const livres = [];
    for (let m = abre; m + servico.duracaoMinutos <= fecha; m += barbearia.intervaloMinutos) {
      const inicio = `${data} ${minutosParaHora(m)}`;
      const fim = somarMinutos(inicio, servico.duracaoMinutos);
      if (inicio <= agora) continue;
      if (ocupados.some((o) => o.inicio < fim && o.fim > inicio)) continue;
      livres.push(minutosParaHora(m));
    }
    return livres;
  }

  /**
   * Cria o agendamento. A verificação de conflito e a gravação ficam na mesma
   * transação, então dois pedidos para o mesmo horário nunca passam juntos (RF-02).
   */
  agendar({ barbearia, clienteId, barbeiroId, servicoId, inicio, origem = 'APP' }) {
    if (!ehDataHoraValida(inicio)) throw erros.validacao('Horário inválido. Use o formato AAAA-MM-DD HH:MM.');
    const barbeiro = this.obterBarbeiro(barbearia.id, barbeiroId);
    const servico = this.obterServico(barbearia.id, servicoId);
    const agora = this.relogio.agora();

    if (inicio <= agora) throw erros.regra('HORARIO_PASSADO', 'Esse horário já passou. Escolha outro.');
    if (diferencaMinutos(inicio, agora) > R.DIAS_MAXIMOS_ANTECEDENCIA * 1440) {
      throw erros.regra('MUITO_DISTANTE', `Só é possível marcar com até ${R.DIAS_MAXIMOS_ANTECEDENCIA} dias de antecedência.`);
    }

    const fim = somarMinutos(inicio, servico.duracaoMinutos);
    const minutoInicio = horaParaMinutos(horaDe(inicio));
    const abre = horaParaMinutos(barbearia.abreAs);
    const fecha = horaParaMinutos(barbearia.fechaAs);
    if (dataDe(fim) !== dataDe(inicio) || minutoInicio < abre || horaParaMinutos(horaDe(fim)) > fecha) {
      throw erros.regra('FORA_DO_EXPEDIENTE', `A barbearia atende das ${barbearia.abreAs} às ${barbearia.fechaAs}.`);
    }
    if (origem === 'APP' && (minutoInicio - abre) % barbearia.intervaloMinutos !== 0) {
      throw erros.validacao('Escolha um dos horários da lista.');
    }

    // RN-06: encaixe e marcação com 2h ou menos de antecedência já nascem confirmados
    // (não haveria tempo para o lembrete e a confirmação).
    const status = origem === 'ENCAIXE' || diferencaMinutos(inicio, agora) <= R.LIMITE_CONFIRMACAO_MIN
      ? STATUS.CONFIRMADO
      : STATUS.AGENDADO;

    return this.transacao(() => {
      if (this.repos.agendamentos.existeConflito(barbeiro.id, inicio, fim)) {
        throw erros.conflito('HORARIO_OCUPADO', 'Esse horário não está mais disponível para este barbeiro. Escolha outro.');
      }
      let id;
      try {
        id = this.repos.agendamentos.inserir({
          barbeariaId: barbearia.id, clienteId, barbeiroId: barbeiro.id, servicoId: servico.id,
          inicio, fim, status, origem, criadoEm: agora,
        });
      } catch (erro) {
        if (/UNIQUE constraint failed: agendamento/.test(erro.message)) {
          throw erros.conflito('HORARIO_OCUPADO', 'Esse horário não está mais disponível para este barbeiro. Escolha outro.');
        }
        throw erro;
      }
      return this.repos.agendamentos.buscarDetalhado(barbearia.id, id);
    });
  }

  /** RF-11: atendente ou dono marca um cliente que ligou ou chegou na porta. */
  encaixar({ barbearia, telefone, nome, barbeiroId, servicoId, inicio }) {
    const numero = normalizarTelefone(telefone);
    if (!numero) throw erros.validacao('Informe o celular do cliente com DDD.');
    return this.transacao(() => {
      let cliente = this.repos.clientes.buscarPorTelefone(barbearia.id, numero);
      if (!cliente) {
        cliente = this.repos.clientes.inserir({
          barbeariaId: barbearia.id, nome: validarNome(nome), telefone: numero, criadoEm: this.relogio.agora(),
        });
      }
      return this.agendar({ barbearia, clienteId: cliente.id, barbeiroId, servicoId, inicio, origem: 'ENCAIXE' });
    });
  }

  listarDoCliente(barbeariaId, clienteId) {
    return this.repos.agendamentos.listarDoCliente(barbeariaId, clienteId);
  }

  /** RF-12: o cliente cancela um agendamento seu antes do horário. */
  cancelarPeloCliente({ barbeariaId, clienteId, agendamentoId }) {
    const id = paraId(agendamentoId);
    const agendamento = id && this.repos.agendamentos.buscarDetalhado(barbeariaId, id);
    if (!agendamento || agendamento.clienteId !== clienteId) throw erros.naoEncontrado('Agendamento não encontrado.');
    const agora = this.relogio.agora();
    if (agendamento.inicio <= agora) {
      throw erros.regra('JA_INICIADO', 'Não é possível cancelar um horário que já começou ou já passou.');
    }
    transitar(this.repos, agendamento, STATUS.CANCELADO, agora);
    return this.repos.agendamentos.buscarDetalhado(barbeariaId, id);
  }
}

module.exports = { AgendaServico };
