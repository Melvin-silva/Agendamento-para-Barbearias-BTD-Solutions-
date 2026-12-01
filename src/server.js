'use strict';

const config = require('./config');
const { abrirBanco, bancoVazio } = require('./db/banco');
const { popularDemonstracao } = require('./db/seed');
const { criarRelogioReal } = require('./utils/relogio');
const { criarAplicacao } = require('./app');
const { iniciarAgendador } = require('./jobs/agendador');

const db = abrirBanco(config.caminhoBanco);
const relogio = criarRelogioReal(config.fusoHorario);

if (bancoVazio(db)) {
  popularDemonstracao(db, relogio);
  console.log('Banco criado com dados de demonstração.');
}

const { app, servicos } = criarAplicacao({ db, relogio, config });
iniciarAgendador({ lembreteServico: servicos.lembretes, intervaloMs: config.intervaloAgendadorMs });

app.listen(config.porta, () => {
  const base = `http://localhost:${config.porta}`;
  console.log(`Sistema de agendamento rodando em ${base}`);
  console.log(`  API para o app:     ${base}/api`);
  if (config.modoDemonstracao) console.log('  Modo demonstração: código de acesso na tela e simulador de WhatsApp no app.');
});
