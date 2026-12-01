'use strict';

const express = require('express');
const configPadrao = require('./config');
const { criarTransacao } = require('./db/banco');
const { criarRepositorios } = require('./repositorios');
const { WhatsAppSimulado } = require('./integracoes/whatsappSimulado');
const { AutenticacaoServico } = require('./servicos/autenticacaoServico');
const { AgendaServico } = require('./servicos/agendaServico');
const { LembreteServico } = require('./servicos/lembreteServico');
const { EquipeServico } = require('./servicos/equipeServico');
const { BarbeariaServico } = require('./servicos/barbeariaServico');
const { rotasPublicas, rotasAutenticadas, rotasIntegracao } = require('./web/rotas');
const { cabecalhosSeguranca, liberarCors, rotaNaoEncontrada, tratarErros } = require('./web/middlewares');

/**
 * Monta a aplicação: repositórios -> serviços -> rotas.
 * Banco, relógio e WhatsApp são recebidos de fora para que os testes possam
 * trocar cada um deles (banco em memória, relógio parado, WhatsApp com falha).
 */
function criarAplicacao({ db, relogio, config = configPadrao, whatsapp, logger = console }) {
  const transacao = criarTransacao(db);
  const repos = criarRepositorios(db);
  const canalWhatsApp = whatsapp || new WhatsAppSimulado({ repos, relogio });

  const servicos = {
    autenticacao: new AutenticacaoServico({ repos, whatsapp: canalWhatsApp, relogio, modoDemonstracao: config.modoDemonstracao }),
    agenda: new AgendaServico({ repos, relogio, transacao }),
    lembretes: new LembreteServico({ repos, whatsapp: canalWhatsApp, relogio, transacao, logger }),
    equipe: new EquipeServico({ repos, relogio, transacao }),
    barbearias: new BarbeariaServico({ repos }),
  };

  const app = express();
  app.disable('x-powered-by');
  app.use(cabecalhosSeguranca);
  app.use(express.json({ limit: '20kb' }));
  // Sem telas web: a interface do sistema é o app Flutter (app_flutter/), que usa esta API.
  app.get('/', (_req, res) => res.json({ sistema: 'BTD Barbearia', api: '/api', documentacao: 'docs/09-api.md' }));

  const contexto = { servicos, relogio, config, whatsapp: canalWhatsApp, repos };
  app.use('/api', liberarCors(config.origensPermitidas || '*'));
  app.use('/api', rotasPublicas(contexto), rotasIntegracao(contexto), rotasAutenticadas(contexto));
  app.use('/api', rotaNaoEncontrada);
  app.use(tratarErros(logger));

  return { app, servicos, repos, whatsapp: canalWhatsApp };
}

module.exports = { criarAplicacao };
