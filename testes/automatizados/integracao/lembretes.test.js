'use strict';

/* RF-03, RF-04, RN-04, RN-05, RN-07, RNF-08 — lembrete de 24h, confirmação e liberação. */

const { criarContexto, TEL, TOKEN_WEBHOOK } = require('../apoio/contexto');

describe('RF-03 / RF-04 lembrete, confirmação e liberação', () => {
  let ctx;
  let marcos;
  let agendamentoId;

  beforeEach(async () => {
    ctx = criarContexto(); // 01/12/2026 10:00
    marcos = await ctx.loginCliente('alfa', TEL.marcos, 'Marcos Oliveira');
    const r = await ctx.agendar(marcos, { barbeiroId: ctx.cenario.caua.id, servicoId: ctx.cenario.corte.id, inicio: '2026-12-02 15:00' });
    agendamentoId = r.body.id;
  });

  const rodarLembretes = () => ctx.servicos.lembretes.enviarLembretes();
  const rodarLiberacao = () => ctx.servicos.lembretes.liberarNaoConfirmados();
  const responder = (texto, { telefone = TEL.marcos, barbearia = 'alfa', token = TOKEN_WEBHOOK } = {}) =>
    ctx.http.post('/api/webhooks/whatsapp').set('x-webhook-token', token).send({ barbearia, telefone, texto });

  test('CT-03.1 nada é enviado antes de faltarem 24h', () => {
    ctx.relogio.definir('2026-12-01 14:59');
    expect(rodarLembretes()).toEqual({ enviados: 0, falhas: 0 });
    expect(ctx.statusDe(agendamentoId)).toBe('AGENDADO');
  });

  test('CT-03.2 (US-03a cenário 1) faltando 24h o lembrete sai pelo WhatsApp e o status muda', () => {
    ctx.relogio.definir('2026-12-01 15:00');
    expect(rodarLembretes()).toEqual({ enviados: 1, falhas: 0 });
    expect(ctx.statusDe(agendamentoId)).toBe('AGUARDANDO_CONFIRMACAO');
    const mensagem = ctx.ultimaMensagem('alfa', TEL.marcos);
    expect(mensagem.texto).toContain('Olá, Marcos!');
    expect(mensagem.texto).toContain('Corte com Cauã Silva em 02/12 às 15:00');
    expect(mensagem.texto).toContain('Responda SIM');
    expect(mensagem.texto).toContain('até 02/12 às 13:00');
    expect(ctx.repos.lembretes.buscarPorAgendamento(agendamentoId).enviadoEm).toBe('2026-12-01 15:00');
  });

  test('CT-03.3 o lembrete não é enviado duas vezes', () => {
    ctx.relogio.definir('2026-12-01 15:00');
    rodarLembretes();
    ctx.relogio.avancar(30);
    expect(rodarLembretes().enviados).toBe(0);
  });

  test('CT-03.4 resposta SIM confirma e registra a confirmação', async () => {
    ctx.relogio.definir('2026-12-01 15:00');
    rodarLembretes();
    ctx.relogio.definir('2026-12-01 16:20');
    const r = await responder('Sim');
    expect(r.status).toBe(200);
    expect(r.body).toEqual({ resultado: 'CONFIRMADO', agendamentoId });
    expect(ctx.statusDe(agendamentoId)).toBe('CONFIRMADO');
    expect(ctx.repos.lembretes.buscarPorAgendamento(agendamentoId)).toMatchObject({ respondidoEm: '2026-12-01 16:20', resposta: 'Sim' });
    expect(ctx.ultimaMensagem('alfa', TEL.marcos).texto).toMatch(/Horário confirmado/);
  });

  test('CT-03.5 resposta NÃO cancela e libera o horário', async () => {
    ctx.relogio.definir('2026-12-01 15:00');
    rodarLembretes();
    expect((await responder('Não')).body.resultado).toBe('CANCELADO');
    expect(ctx.statusDe(agendamentoId)).toBe('CANCELADO');
    const paulo = await ctx.loginCliente('alfa', TEL.paulo, 'Paulo');
    expect((await ctx.agendar(paulo, { barbeiroId: ctx.cenario.caua.id, servicoId: ctx.cenario.corte.id, inicio: '2026-12-02 15:00' })).status).toBe(201);
  });

  test('CT-03.6 resposta que o sistema não entende não muda nada', async () => {
    ctx.relogio.definir('2026-12-01 15:00');
    rodarLembretes();
    expect((await responder('talvez')).body.resultado).toBe('NAO_ENTENDIDO');
    expect(ctx.statusDe(agendamentoId)).toBe('AGUARDANDO_CONFIRMACAO');
    expect(ctx.ultimaMensagem('alfa', TEL.marcos).texto).toMatch(/Não entendi/);
  });

  test('CT-03.7 número sem horário aguardando confirmação recebe aviso', async () => {
    const r = await responder('SIM', { telefone: TEL.lucas });
    expect(r.body.resultado).toBe('SEM_AGENDAMENTO');
    expect((await responder('SIM')).body.resultado).toBe('SEM_AGENDAMENTO'); // Marcos ainda não recebeu lembrete
  });

  test('CT-03.8 webhook sem token válido é recusado', async () => {
    expect((await responder('SIM', { token: 'errado' })).status).toBe(401);
    expect((await ctx.http.post('/api/webhooks/whatsapp').send({ barbearia: 'alfa', telefone: TEL.marcos, texto: 'SIM' })).status).toBe(401);
    expect((await responder('', {})).status).toBe(400);
    expect((await responder('SIM', { barbearia: 'nao-existe' })).status).toBe(404);
  });

  test('CT-04.1 (US-03a cenário 2) sem confirmação até 2h antes o horário é liberado e o barbeiro avisado', async () => {
    ctx.relogio.definir('2026-12-01 15:00');
    rodarLembretes();
    ctx.relogio.definir('2026-12-02 12:59');
    expect(rodarLiberacao()).toEqual({ liberados: 0 });
    expect(ctx.statusDe(agendamentoId)).toBe('AGUARDANDO_CONFIRMACAO');

    ctx.relogio.definir('2026-12-02 13:00');
    expect(rodarLiberacao()).toEqual({ liberados: 1 });
    expect(ctx.statusDe(agendamentoId)).toBe('LIBERADO');
    expect(ctx.ultimaMensagem('alfa', TEL.caua).texto).toMatch(/Horário liberado: Marcos Oliveira não confirmou Corte em 02\/12 às 15:00/);

    const paulo = await ctx.loginCliente('alfa', TEL.paulo, 'Paulo');
    const novo = await ctx.agendar(paulo, { barbeiroId: ctx.cenario.caua.id, servicoId: ctx.cenario.corte.id, inicio: '2026-12-02 15:00' });
    expect(novo.status).toBe(201);
    expect(novo.body.status).toBe('CONFIRMADO'); // RN-06: faltam 2h ou menos
  });

  test('CT-04.2 agendamento confirmado não é liberado', async () => {
    ctx.relogio.definir('2026-12-01 15:00');
    rodarLembretes();
    await responder('SIM');
    ctx.relogio.definir('2026-12-02 14:00');
    expect(rodarLiberacao().liberados).toBe(0);
    expect(ctx.statusDe(agendamentoId)).toBe('CONFIRMADO');
  });

  test('CT-04.3 depois de liberado, a resposta SIM chega tarde e não reativa o horário', async () => {
    ctx.relogio.definir('2026-12-01 15:00');
    rodarLembretes();
    ctx.relogio.definir('2026-12-02 13:00');
    rodarLiberacao();
    expect((await responder('SIM')).body.resultado).toBe('SEM_AGENDAMENTO');
    expect(ctx.statusDe(agendamentoId)).toBe('LIBERADO');
  });

  test('CT-RNF08.1 falha no WhatsApp não derruba a rotina; o lembrete é reenviado na próxima execução', () => {
    ctx.relogio.definir('2026-12-01 15:00');
    const original = ctx.whatsapp.enviar.bind(ctx.whatsapp);
    const espiao = jest.spyOn(ctx.whatsapp, 'enviar').mockImplementation(() => { throw new Error('API fora do ar'); });
    expect(rodarLembretes()).toEqual({ enviados: 0, falhas: 1 });
    expect(ctx.statusDe(agendamentoId)).toBe('AGENDADO');

    espiao.mockImplementation(original);
    ctx.relogio.avancar(1);
    expect(rodarLembretes()).toEqual({ enviados: 1, falhas: 0 });
    expect(ctx.statusDe(agendamentoId)).toBe('AGUARDANDO_CONFIRMACAO');
  });

  test('CT-RNF08.2 sem lembrete enviado (WhatsApp fora do ar) o horário não é liberado', () => {
    jest.spyOn(ctx.whatsapp, 'enviar').mockImplementation(() => { throw new Error('API fora do ar'); });
    ctx.relogio.definir('2026-12-01 15:00');
    rodarLembretes();
    ctx.relogio.definir('2026-12-02 14:00');
    expect(rodarLiberacao().liberados).toBe(0);
    expect(ctx.statusDe(agendamentoId)).toBe('AGENDADO');
  });

  test('CT-RNF08.3 falha ao avisar o barbeiro não impede a liberação', () => {
    ctx.relogio.definir('2026-12-01 15:00');
    rodarLembretes();
    jest.spyOn(ctx.whatsapp, 'enviar').mockImplementation(() => { throw new Error('API fora do ar'); });
    ctx.relogio.definir('2026-12-02 13:00');
    expect(rodarLiberacao().liberados).toBe(1);
  });

  test('CT-03.9 a resposta só vale na barbearia do agendamento (RNF-03)', async () => {
    ctx.relogio.definir('2026-12-01 15:00');
    rodarLembretes();
    expect((await responder('SIM', { barbearia: 'beta' })).body.resultado).toBe('SEM_AGENDAMENTO');
    expect(ctx.statusDe(agendamentoId)).toBe('AGUARDANDO_CONFIRMACAO');
  });
});
