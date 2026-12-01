'use strict';

const path = require('node:path');

const producao = process.env.NODE_ENV === 'production';

/** Configuração lida de variáveis de ambiente, com valores padrão para rodar localmente. */
module.exports = Object.freeze({
  porta: Number(process.env.PORT) || 3000,
  caminhoBanco: process.env.CAMINHO_BANCO || path.join(__dirname, '..', 'dados', 'barbearia.db'),
  fusoHorario: process.env.FUSO_HORARIO || 'America/Recife',
  /** Mostra o código de acesso no app e libera o simulador de WhatsApp (API /api/demo). Desligado em produção. */
  modoDemonstracao: process.env.MODO_DEMONSTRACAO ? process.env.MODO_DEMONSTRACAO === 'true' : !producao,
  tokenWebhookWhatsApp: process.env.WHATSAPP_WEBHOOK_TOKEN || 'token-de-desenvolvimento',
  intervaloAgendadorMs: Number(process.env.INTERVALO_AGENDADOR_MS) || 60_000,
  /** Origens que podem chamar a API pelo navegador (ex.: o app Flutter rodando no navegador). '*' = qualquer uma. */
  origensPermitidas: process.env.ORIGENS_PERMITIDAS || '*',
});
