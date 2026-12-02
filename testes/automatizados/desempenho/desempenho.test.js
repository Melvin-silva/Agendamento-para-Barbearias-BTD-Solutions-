'use strict';

/*
 * RNF-01: a agenda do dia deve abrir em até 2 s em 95% das vezes, com até 500 agendamentos no mês.
 * Este teste mede a parte do servidor (consulta + resposta HTTP). A meta interna é p95 < 200 ms,
 * deixando o restante dos 2 s para rede 4G e celular, que são medidos no teste manual CT-RNF01.2.
 */

const fs = require('node:fs');
const path = require('node:path');
const { performance } = require('node:perf_hooks');
const { criarContexto, TEL } = require('../apoio/contexto');
const { somarDias, minutosParaHora, somarMinutos } = require('../../../src/utils/tempo');

const REPETICOES = 200;
const META_P95_MS = 200;

function percentil(valores, p) {
  const ordenados = [...valores].sort((a, b) => a - b);
  return ordenados[Math.min(ordenados.length - 1, Math.ceil((p / 100) * ordenados.length) - 1)];
}

/** Insere `total` agendamentos em dezembro, espalhados entre os dois barbeiros da Alfa. */
function popularMes(ctx, total) {
  const { alfa, caua, rafael, corte } = ctx.cenario;
  const clientes = [];
  for (let i = 0; i < 50; i++) {
    clientes.push(ctx.repos.clientes.inserir({
      barbeariaId: alfa.id, nome: `Cliente ${i}`, telefone: `55819800000${String(i).padStart(2, '0')}`, criadoEm: '2026-11-01 10:00',
    }));
  }
  const status = ['CONCLUIDO', 'CONCLUIDO', 'CONFIRMADO', 'FALTOU', 'AGENDADO'];
  let criados = 0;
  for (let dia = 0; criados < total; dia++) {
    const data = somarDias('2026-12-01', dia % 31);
    for (let slot = 0; slot < 20 && criados < total; slot++) {
      const inicio = `${data} ${minutosParaHora(9 * 60 + slot * 30)}`;
      ctx.repos.agendamentos.inserir({
        barbeariaId: alfa.id, clienteId: clientes[criados % 50].id, barbeiroId: slot % 2 ? rafael.id : caua.id,
        servicoId: corte.id, inicio, fim: somarMinutos(inicio, 30), status: status[criados % status.length],
        origem: 'APP', criadoEm: '2026-11-20 10:00',
      });
      criados++;
    }
  }
  return criados;
}

async function medir(fn) {
  const tempos = [];
  for (let i = 0; i < REPETICOES; i++) {
    const inicio = performance.now();
    await fn();
    tempos.push(performance.now() - inicio);
  }
  return {
    repeticoes: REPETICOES,
    mediaMs: Number((tempos.reduce((s, t) => s + t, 0) / tempos.length).toFixed(2)),
    p95Ms: Number(percentil(tempos, 95).toFixed(2)),
    maximoMs: Number(Math.max(...tempos).toFixed(2)),
  };
}

describe('RNF-01 desempenho da agenda do dia', () => {
  let ctx;
  let tokenDono;
  const resultados = {};

  beforeAll(async () => {
    ctx = criarContexto();
    resultados.agendamentosNoMes = popularMes(ctx, 500);
    tokenDono = await ctx.loginEquipe('alfa', TEL.donoA);
  });

  afterAll(() => {
    const destino = process.env.PASTA_EVIDENCIAS;
    if (!destino) return;
    fs.mkdirSync(destino, { recursive: true });
    fs.writeFileSync(path.join(destino, 'desempenho.json'), `${JSON.stringify({
      requisito: 'RNF-01', metaServidorP95Ms: META_P95_MS, node: process.version, plataforma: `${process.platform} ${process.arch}`, ...resultados,
    }, null, 2)}\n`);
  });

  test('CT-RNF01.1 agenda do dia (dono, todos os barbeiros) com 500 agendamentos no mês: p95 < 200 ms', async () => {
    const r = await ctx.http.get('/api/painel/agenda?data=2026-12-02').set(ctx.auth(tokenDono));
    expect(r.status).toBe(200);
    expect(r.body.agendamentos.length).toBeGreaterThan(0);

    resultados.agendaDoDia = await medir(() => ctx.http.get('/api/painel/agenda?data=2026-12-02').set(ctx.auth(tokenDono)));
    console.log('[RNF-01] agenda do dia:', resultados.agendaDoDia);
    expect(resultados.agendaDoDia.p95Ms).toBeLessThan(META_P95_MS);
  });

  test('CT-RNF01.3 consulta de horários livres com 500 agendamentos no mês: p95 < 200 ms', async () => {
    const { caua, corte } = ctx.cenario;
    const url = `/api/barbearias/alfa/horarios?barbeiroId=${caua.id}&servicoId=${corte.id}&data=2026-12-02`;
    resultados.horariosLivres = await medir(() => ctx.http.get(url));
    console.log('[RNF-01] horários livres:', resultados.horariosLivres);
    expect(resultados.horariosLivres.p95Ms).toBeLessThan(META_P95_MS);
  });
});
