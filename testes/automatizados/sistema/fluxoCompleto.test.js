'use strict';

/*
 * Teste de sistema: percorre um dia inteiro da barbearia pela API, do agendamento ao fechamento,
 * na ordem em que as histórias US-01 a US-09 acontecem na vida real.
 */

const { criarContexto, TEL, TOKEN_WEBHOOK } = require('../apoio/contexto');

test('CT-SIS.1 dia completo: agenda, conflito, lembrete, confirmação, liberação, atendimento, falta e fechamento', async () => {
  const ctx = criarContexto({ agora: '2026-12-01 09:00' });
  const { caua, corte, corteBarba } = ctx.cenario;
  const responder = (telefone, texto) => ctx.http.post('/api/webhooks/whatsapp')
    .set('x-webhook-token', TOKEN_WEBHOOK).send({ barbearia: 'alfa', telefone, texto });

  // US-07 + US-01: Marcos entra com o celular e marca Corte + barba amanhã às 15h com o Cauã.
  const marcos = await ctx.loginCliente('alfa', TEL.marcos, 'Marcos Oliveira');
  const agMarcos = await ctx.agendar(marcos, { barbeiroId: caua.id, servicoId: corteBarba.id, inicio: '2026-12-02 15:00' });
  expect(agMarcos.status).toBe(201);

  // US-02: Paulo tenta o mesmo horário e é impedido; marca às 16h.
  const paulo = await ctx.loginCliente('alfa', TEL.paulo, 'Paulo Souza');
  expect((await ctx.agendar(paulo, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-02 15:00' })).status).toBe(409);
  const agPaulo = await ctx.agendar(paulo, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-02 16:00' });
  expect(agPaulo.status).toBe(201);

  // US-03a: 24h antes os lembretes saem; Marcos responde SIM, Paulo não responde.
  ctx.relogio.definir('2026-12-01 16:00');
  expect(ctx.servicos.lembretes.enviarLembretes().enviados).toBe(2);
  expect((await responder(TEL.marcos, 'SIM')).body.resultado).toBe('CONFIRMADO');

  // US-03b: às 14h do dia seguinte o horário do Paulo é liberado; Lucas marca no lugar.
  ctx.relogio.definir('2026-12-02 14:00');
  expect(ctx.servicos.lembretes.liberarNaoConfirmados().liberados).toBe(1);
  const lucas = await ctx.loginCliente('alfa', TEL.lucas, 'Lucas Ferreira');
  const agLucas = await ctx.agendar(lucas, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-02 16:00' });
  expect(agLucas.status).toBe(201);
  expect(agLucas.body.status).toBe('CONFIRMADO');

  // US-08 + US-04: Cauã vê a própria agenda e registra o atendimento do Marcos.
  ctx.relogio.definir('2026-12-02 16:05');
  const cauaToken = await ctx.loginEquipe('alfa', TEL.caua);
  const agenda = await ctx.http.get('/api/painel/agenda?data=2026-12-02').set(ctx.auth(cauaToken));
  expect(agenda.body.agendamentos.map((a) => [a.cliente.nome, a.status])).toEqual([
    ['Marcos Oliveira', 'CONFIRMADO'], ['Paulo Souza', 'LIBERADO'], ['Lucas Ferreira', 'CONFIRMADO'],
  ]);
  await ctx.http.post(`/api/painel/agendamentos/${agMarcos.body.id}/atendimento`).set(ctx.auth(cauaToken)).expect(200);

  // Lucas não aparece: falta registrada.
  ctx.relogio.definir('2026-12-02 16:40');
  await ctx.http.post(`/api/painel/agendamentos/${agLucas.body.id}/falta`).set(ctx.auth(cauaToken)).expect(200);

  // US-05 + US-09: o dono fecha o dia e consulta as faltas.
  const dono = await ctx.loginEquipe('alfa', TEL.donoA);
  const fechamento = await ctx.http.get('/api/painel/fechamento?data=2026-12-02').set(ctx.auth(dono));
  expect(fechamento.body.totais).toEqual({ quantidade: 1, totalCobradoCentavos: 5500, totalComissaoCentavos: 2200, totalBarbeariaCentavos: 3300 });
  const faltas = await ctx.http.get('/api/painel/faltas').set(ctx.auth(dono));
  expect(faltas.body.clientes.find((c) => c.nome === 'Lucas Ferreira').faltas).toBe(1);
  expect(faltas.body.indicador.geral.taxaFaltasPercentual).toBe(50);

  // Conversa do Marcos no WhatsApp: código, lembrete, resposta SIM e confirmação.
  const textos = ctx.conversa('alfa', TEL.marcos).map((m) => `${m.direcao}: ${m.texto.slice(0, 30)}`);
  expect(textos).toEqual([
    expect.stringMatching(/^ENVIADA: Barbearia Alfa: seu código/),
    expect.stringMatching(/^ENVIADA: Olá, Marcos! Lembrete/),
    'RECEBIDA: SIM',
    expect.stringMatching(/^ENVIADA: Horário confirmado!/),
  ]);
});
