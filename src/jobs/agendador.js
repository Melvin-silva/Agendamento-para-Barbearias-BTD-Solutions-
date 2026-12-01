'use strict';

/**
 * Tarefa programada do diagrama de sequência (modelagem/04-sequencia-lembrete-whatsapp.puml):
 * a cada minuto envia os lembretes de 24h (RF-03) e libera os horários não confirmados (RF-04).
 */
function iniciarAgendador({ lembreteServico, intervaloMs = 60_000, logger = console }) {
  const executar = () => {
    try {
      const { enviados, falhas } = lembreteServico.enviarLembretes();
      const { liberados } = lembreteServico.liberarNaoConfirmados();
      if (enviados || falhas || liberados) {
        logger.info(`[agendador] lembretes enviados: ${enviados}, falhas: ${falhas}, horários liberados: ${liberados}`);
      }
    } catch (erro) {
      logger.error('[agendador] erro na execução:', erro);
    }
  };

  executar();
  const timer = setInterval(executar, intervaloMs);
  timer.unref();
  return { executar, parar: () => clearInterval(timer) };
}

module.exports = { iniciarAgendador };
