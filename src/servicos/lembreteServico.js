'use strict';

const { erros } = require('../erros');
const R = require('../dominio/regras');
const { STATUS } = require('../dominio/statusAgendamento');
const { transitar } = require('../dominio/validacoes');
const { normalizarTelefone, mascararTelefone } = require('../utils/telefone');
const { somarMinutos, formatarDataHoraBR } = require('../utils/tempo');

const RESPOSTAS_CONFIRMAR = new Set(['SIM', 'S', '1', 'CONFIRMO', 'CONFIRMAR', 'CONFIRMADO', 'OK']);
const RESPOSTAS_CANCELAR = new Set(['NAO', 'N', '2', 'CANCELAR', 'CANCELA', 'CANCELO']);

/** Entende a resposta do cliente ao lembrete (RN-07). */
function interpretarResposta(texto) {
  const limpo = String(texto ?? '')
    .normalize('NFD').replace(/[̀-ͯ]/g, '')
    .toUpperCase().replace(/[^A-Z0-9 ]/g, '').trim();
  const primeira = limpo.split(/\s+/)[0];
  if (RESPOSTAS_CONFIRMAR.has(limpo) || RESPOSTAS_CONFIRMAR.has(primeira)) return 'CONFIRMAR';
  if (RESPOSTAS_CANCELAR.has(limpo) || RESPOSTAS_CANCELAR.has(primeira)) return 'CANCELAR';
  return null;
}

const primeiroNome = (nome) => nome.split(' ')[0];

/**
 * Lembrete de 24h com confirmação (RF-03) e liberação do horário
 * não confirmado até 2h antes (RF-04). Diagrama: modelagem/04-sequencia-lembrete-whatsapp.puml
 */
class LembreteServico {
  constructor({ repos, whatsapp, relogio, transacao, logger = console }) {
    this.repos = repos;
    this.whatsapp = whatsapp;
    this.relogio = relogio;
    this.transacao = transacao;
    this.logger = logger;
  }

  /** RN-04: envia lembrete para agendamentos que começam entre 2h e 24h a partir de agora. */
  enviarLembretes() {
    const agora = this.relogio.agora();
    const candidatos = this.repos.agendamentos.listarParaLembrete(
      somarMinutos(agora, R.LIMITE_CONFIRMACAO_MIN), somarMinutos(agora, R.ANTECEDENCIA_LEMBRETE_MIN));
    let enviados = 0;
    let falhas = 0;

    for (const ag of candidatos) {
      const limite = somarMinutos(ag.inicio, -R.LIMITE_CONFIRMACAO_MIN);
      const texto = `Olá, ${primeiroNome(ag.cliente.nome)}! Lembrete da ${ag.barbeariaNome}: ${ag.servico.nome} ` +
        `com ${ag.barbeiro.nome} em ${formatarDataHoraBR(ag.inicio)}. Responda SIM para confirmar ou NÃO para cancelar. ` +
        `Sem confirmação até ${formatarDataHoraBR(limite)}, o horário será liberado.`;
      try {
        this.whatsapp.enviar(ag.barbeariaId, ag.cliente.telefone, texto);
      } catch (erro) {
        // RNF-08: falha no WhatsApp não derruba a rotina; o agendamento continua AGENDADO
        // e o envio é tentado de novo na próxima execução.
        falhas++;
        this.logger.warn(`[lembrete] falha ao enviar para ${mascararTelefone(ag.cliente.telefone)}: ${erro.message}`);
        continue;
      }
      try {
        this.transacao(() => {
          this.repos.lembretes.inserir(ag.id, agora);
          transitar(this.repos, ag, STATUS.AGUARDANDO_CONFIRMACAO, agora);
        });
        enviados++;
      } catch (erro) {
        // O agendamento mudou entre a leitura e a gravação (ex.: foi cancelado). Segue para o próximo.
        this.logger.warn(`[lembrete] agendamento ${ag.id} não atualizado: ${erro.message}`);
      }
    }
    return { enviados, falhas };
  }

  /** RN-05: libera o horário que continua sem confirmação quando faltam 2h ou menos. */
  liberarNaoConfirmados() {
    const agora = this.relogio.agora();
    const vencidos = this.repos.agendamentos.listarParaLiberacao(somarMinutos(agora, R.LIMITE_CONFIRMACAO_MIN));
    let liberados = 0;

    for (const ag of vencidos) {
      const alterados = this.repos.agendamentos.atualizarStatus(ag.id, STATUS.LIBERADO, agora, STATUS.AGUARDANDO_CONFIRMACAO);
      if (alterados === 0) continue; // o cliente confirmou ou cancelou no meio do caminho
      liberados++;
      try {
        this.whatsapp.enviar(ag.barbeariaId, ag.barbeiro.telefone,
          `Horário liberado: ${ag.cliente.nome} não confirmou ${ag.servico.nome} em ${formatarDataHoraBR(ag.inicio)}. ` +
          'O horário voltou a ficar livre na agenda.');
      } catch (erro) {
        this.logger.warn(`[liberacao] falha ao avisar o barbeiro: ${erro.message}`);
      }
    }
    return { liberados };
  }

  /** Resposta do cliente ao lembrete, recebida pelo webhook do WhatsApp (RF-03 / RF-12). */
  processarResposta({ barbearia, telefone, texto }) {
    const numero = normalizarTelefone(telefone);
    if (!numero || typeof texto !== 'string' || !texto.trim()) throw erros.validacao('Mensagem inválida.');
    const textoLimpo = texto.trim().slice(0, 500);
    this.whatsapp.registrarRecebida(barbearia.id, numero, textoLimpo);

    const agora = this.relogio.agora();
    const responder = (mensagem) => {
      try { this.whatsapp.enviar(barbearia.id, numero, mensagem); } catch (erro) {
        this.logger.warn(`[resposta] falha ao responder: ${erro.message}`);
      }
    };

    const cliente = this.repos.clientes.buscarPorTelefone(barbearia.id, numero);
    const ag = cliente && this.repos.agendamentos.proximoAguardandoDoCliente(barbearia.id, cliente.id, agora);
    if (!ag) {
      responder('Não encontramos nenhum horário aguardando confirmação para este número.');
      return { resultado: 'SEM_AGENDAMENTO' };
    }

    const intencao = interpretarResposta(textoLimpo);
    if (!intencao) {
      responder('Não entendi. Responda SIM para confirmar ou NÃO para cancelar.');
      return { resultado: 'NAO_ENTENDIDO', agendamentoId: ag.id };
    }

    const novoStatus = intencao === 'CONFIRMAR' ? STATUS.CONFIRMADO : STATUS.CANCELADO;
    this.transacao(() => {
      transitar(this.repos, ag, novoStatus, agora);
      this.repos.lembretes.registrarResposta(ag.id, agora, textoLimpo);
    });

    if (novoStatus === STATUS.CONFIRMADO) {
      responder(`Horário confirmado! Te esperamos em ${formatarDataHoraBR(ag.inicio)} com ${ag.barbeiro.nome}.`);
      return { resultado: 'CONFIRMADO', agendamentoId: ag.id };
    }
    responder('Horário cancelado. Quando quiser, é só marcar de novo.');
    return { resultado: 'CANCELADO', agendamentoId: ag.id };
  }
}

module.exports = { LembreteServico, interpretarResposta };
