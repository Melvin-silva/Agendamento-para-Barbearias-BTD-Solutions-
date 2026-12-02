'use strict';

/* Dados de demonstração (src/db/seed.js): precisam respeitar as mesmas regras do sistema. */

const request = require('supertest');
const { abrirBanco, bancoVazio } = require('../../../src/db/banco');
const { popularDemonstracao } = require('../../../src/db/seed');
const { criarRelogioFixo } = require('../../../src/utils/relogio');
const { criarAplicacao } = require('../../../src/app');

const silencioso = { info() {}, warn() {}, error() {} };

test.each(['2026-12-01 08:00', '2026-12-01 12:20', '2026-12-01 23:00'])(
  'CT-DEMO.2 dados de demonstração são coerentes quando criados às %s', async (agora) => {
    const db = abrirBanco(':memory:');
    expect(bancoVazio(db)).toBe(true);
    const relogio = criarRelogioFixo(agora);
    popularDemonstracao(db, relogio);
    expect(bancoVazio(db)).toBe(false);

    // Nenhum agendamento no futuro está concluído ou com falta; nada no passado está aguardando.
    const incoerentes = db.prepare(`
      SELECT COUNT(*) AS n FROM agendamento
       WHERE (inicio > ? AND status IN ('CONCLUIDO', 'FALTOU'))
          OR (fim <= ? AND status IN ('AGENDADO', 'AGUARDANDO_CONFIRMACAO', 'CONFIRMADO'))`).get(agora, agora).n;
    expect(incoerentes).toBe(0);

    // Todo concluído tem atendimento com comissão.
    const semAtendimento = db.prepare(`
      SELECT COUNT(*) AS n FROM agendamento a LEFT JOIN atendimento t ON t.agendamento_id = a.id
       WHERE a.status = 'CONCLUIDO' AND t.id IS NULL`).get().n;
    expect(semAtendimento).toBe(0);

    const { app } = criarAplicacao({ db, relogio, logger: silencioso, config: { modoDemonstracao: true, tokenWebhookWhatsApp: 'x' } });
    const barbearias = await request(app).get('/api/barbearias');
    expect(barbearias.body.map((b) => b.slug)).toEqual(['barbearia-do-caua', 'navalha-de-ouro']);
  });
