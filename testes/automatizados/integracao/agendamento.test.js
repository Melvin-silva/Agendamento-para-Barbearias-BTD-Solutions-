'use strict';

/* RF-01, RF-02, RF-12, RN-01, RN-03, RN-06 — agendamento pelo cliente. Agora = 01/12/2026 10:00. */

const { criarContexto, TEL } = require('../apoio/contexto');

describe('RF-01 agendamento pelo celular', () => {
  let ctx;
  let marcos;
  beforeEach(async () => {
    ctx = criarContexto();
    marcos = await ctx.loginCliente('alfa', TEL.marcos, 'Marcos Oliveira');
  });

  test('CT-01.1 lista serviços e barbeiros sem expor telefone nem comissão', async () => {
    const servicos = await ctx.http.get('/api/barbearias/alfa/servicos');
    expect(servicos.body).toEqual([
      { id: ctx.cenario.corte.id, nome: 'Corte', precoCentavos: 3500, duracaoMinutos: 30 },
      { id: ctx.cenario.corteBarba.id, nome: 'Corte + barba', precoCentavos: 5500, duracaoMinutos: 60 },
    ]);
    const barbeiros = await ctx.http.get('/api/barbearias/alfa/barbeiros');
    expect(barbeiros.body).toEqual([{ id: ctx.cenario.caua.id, nome: 'Cauã Silva' }, { id: ctx.cenario.rafael.id, nome: 'Rafael Costa' }]);
    expect(JSON.stringify(barbeiros.body)).not.toMatch(/telefone|percentual/);
  });

  test('CT-01.2 mostra só horários futuros e dentro do expediente', async () => {
    const { caua, corte, corteBarba } = ctx.cenario;
    const hoje = await ctx.http.get(`/api/barbearias/alfa/horarios?barbeiroId=${caua.id}&servicoId=${corte.id}&data=2026-12-01`);
    expect(hoje.body.horarios[0]).toBe('10:30');
    expect(hoje.body.horarios.at(-1)).toBe('18:30');
    expect(hoje.body.horarios).toHaveLength(17);

    const amanha = await ctx.http.get(`/api/barbearias/alfa/horarios?barbeiroId=${caua.id}&servicoId=${corteBarba.id}&data=2026-12-02`);
    expect(amanha.body.horarios[0]).toBe('09:00');
    expect(amanha.body.horarios.at(-1)).toBe('18:00'); // 18:00 + 60 min = 19:00 (fechamento)

    const ontem = await ctx.http.get(`/api/barbearias/alfa/horarios?barbeiroId=${caua.id}&servicoId=${corte.id}&data=2026-11-30`);
    expect(ontem.body.horarios).toEqual([]);
    const longe = await ctx.http.get(`/api/barbearias/alfa/horarios?barbeiroId=${caua.id}&servicoId=${corte.id}&data=2027-03-01`);
    expect(longe.body.horarios).toEqual([]);
  });

  test('CT-01.3 (US-01 cenário 1) cliente agenda horário livre e ele deixa de aparecer', async () => {
    const { caua, corteBarba } = ctx.cenario;
    const r = await ctx.agendar(marcos, { barbeiroId: caua.id, servicoId: corteBarba.id, inicio: '2026-12-02 15:00' });
    expect(r.status).toBe(201);
    expect(r.body).toMatchObject({
      inicio: '2026-12-02 15:00', fim: '2026-12-02 16:00', status: 'AGENDADO',
      servico: 'Corte + barba', barbeiro: 'Cauã Silva', barbearia: 'Barbearia Alfa', precoCentavos: 5500,
    });
    const livres = await ctx.http.get(`/api/barbearias/alfa/horarios?barbeiroId=${caua.id}&servicoId=${ctx.cenario.corte.id}&data=2026-12-02`);
    expect(livres.body.horarios).not.toContain('15:00');
    expect(livres.body.horarios).not.toContain('15:30');
    expect(livres.body.horarios).toContain('16:00');
  });

  test('CT-01.4 aparece em "meus agendamentos" só do próprio cliente', async () => {
    const { caua, corte } = ctx.cenario;
    await ctx.agendar(marcos, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-02 09:00' });
    const paulo = await ctx.loginCliente('alfa', TEL.paulo, 'Paulo Souza');
    await ctx.agendar(paulo, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-02 10:00' });
    const meus = await ctx.http.get('/api/agendamentos/meus').set(ctx.auth(marcos));
    expect(meus.body).toHaveLength(1);
    expect(meus.body[0].inicio).toBe('2026-12-02 09:00');
  });

  test('CT-01.5 RN-03: recusa horário passado, fora do expediente, fora da grade ou distante demais', async () => {
    const { caua, corte, corteBarba } = ctx.cenario;
    const tentar = (inicio, servicoId = corte.id) => ctx.agendar(marcos, { barbeiroId: caua.id, servicoId, inicio });
    expect((await tentar('2026-12-01 09:30')).body.erro).toBe('HORARIO_PASSADO');
    expect((await tentar('2026-12-02 08:30')).body.erro).toBe('FORA_DO_EXPEDIENTE');
    expect((await tentar('2026-12-02 18:30', corteBarba.id)).body.erro).toBe('FORA_DO_EXPEDIENTE');
    expect((await tentar('2026-12-02 10:15')).status).toBe(400);
    expect((await tentar('2027-02-15 10:00')).body.erro).toBe('MUITO_DISTANTE');
    expect((await tentar('02/12/2026 10:00')).status).toBe(400);
    expect((await tentar('2026-12-02 10:00', 9999)).status).toBe(404);
    expect((await ctx.agendar(marcos, { servicoId: corte.id, inicio: '2026-12-02 10:00' })).status).toBe(400);
    expect((await ctx.agendar(marcos, { barbeiroId: caua.id, inicio: '2026-12-02 10:00' })).status).toBe(400);
  });

  test('CT-01.6 RN-06: marcação com 2h ou menos de antecedência já nasce confirmada', async () => {
    const { caua, corte } = ctx.cenario;
    const r1 = await ctx.agendar(marcos, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-01 12:00' });
    expect(r1.body.status).toBe('CONFIRMADO');
    const r2 = await ctx.agendar(marcos, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-01 12:30' });
    expect(r2.body.status).toBe('AGENDADO');
  });

  test('CT-01.7 não é possível agendar com barbeiro que não é barbeiro (dono, atendente)', async () => {
    const r = await ctx.agendar(marcos, { barbeiroId: ctx.cenario.donoA.id, servicoId: ctx.cenario.corte.id, inicio: '2026-12-02 10:00' });
    expect(r.status).toBe(404);
  });

  test('CT-01.8 sem login não agenda; equipe não usa a rota do cliente', async () => {
    const corpo = { barbeiroId: ctx.cenario.caua.id, servicoId: ctx.cenario.corte.id, inicio: '2026-12-02 10:00' };
    expect((await ctx.http.post('/api/agendamentos').send(corpo)).status).toBe(401);
    const dono = await ctx.loginEquipe('alfa', TEL.donoA);
    expect((await ctx.agendar(dono, corpo)).status).toBe(403);
  });

  test('CT-01.9 consulta de horários valida os parâmetros', async () => {
    const { caua, corte } = ctx.cenario;
    expect((await ctx.http.get(`/api/barbearias/alfa/horarios?barbeiroId=${caua.id}&servicoId=${corte.id}&data=amanha`)).status).toBe(400);
    expect((await ctx.http.get(`/api/barbearias/alfa/horarios?barbeiroId=${caua.id}&data=2026-12-02`)).status).toBe(400);
    expect((await ctx.http.get(`/api/barbearias/alfa/horarios?barbeiroId=abc&servicoId=${corte.id}&data=2026-12-02`)).status).toBe(400);
  });
});

describe('RF-02 / RN-01 sem dois clientes no mesmo horário', () => {
  let ctx;
  let marcos;
  let paulo;
  beforeEach(async () => {
    ctx = criarContexto();
    marcos = await ctx.loginCliente('alfa', TEL.marcos, 'Marcos Oliveira');
    paulo = await ctx.loginCliente('alfa', TEL.paulo, 'Paulo Souza');
  });

  test('CT-02.1 (US-02 cenário 2) segundo cliente no mesmo horário e barbeiro é impedido', async () => {
    const { caua, corte } = ctx.cenario;
    expect((await ctx.agendar(marcos, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-02 10:00' })).status).toBe(201);
    const segundo = await ctx.agendar(paulo, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-02 10:00' });
    expect(segundo.status).toBe(409);
    expect(segundo.body).toEqual({ erro: 'HORARIO_OCUPADO', mensagem: expect.stringMatching(/não está mais disponível/) });
  });

  test('CT-02.2 sobreposição parcial também é conflito', async () => {
    const { caua, corte, corteBarba } = ctx.cenario;
    await ctx.agendar(marcos, { barbeiroId: caua.id, servicoId: corteBarba.id, inicio: '2026-12-02 10:30' }); // 10:30–11:30
    expect((await ctx.agendar(paulo, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-02 11:00' })).status).toBe(409);
    expect((await ctx.agendar(paulo, { barbeiroId: caua.id, servicoId: corteBarba.id, inicio: '2026-12-02 10:00' })).status).toBe(409);
    expect((await ctx.agendar(paulo, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-02 11:30' })).status).toBe(201);
    expect((await ctx.agendar(paulo, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-02 10:00' })).status).toBe(201);
  });

  test('CT-02.3 o mesmo horário com outro barbeiro é permitido', async () => {
    const { caua, rafael, corte } = ctx.cenario;
    expect((await ctx.agendar(marcos, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-02 10:00' })).status).toBe(201);
    expect((await ctx.agendar(paulo, { barbeiroId: rafael.id, servicoId: corte.id, inicio: '2026-12-02 10:00' })).status).toBe(201);
  });

  test('CT-02.4 (RNF-07) 10 pedidos simultâneos para o mesmo horário: só 1 é aceito', async () => {
    const { caua, corte } = ctx.cenario;
    const tokens = [];
    for (let i = 0; i < 10; i++) tokens.push(await ctx.loginCliente('alfa', `8191234000${i}`, `Cliente ${String.fromCharCode(65 + i)}`));
    const respostas = await Promise.all(tokens.map((t) =>
      ctx.agendar(t, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-03 14:00' })));
    const codigos = respostas.map((r) => r.status).sort();
    expect(codigos.filter((c) => c === 201)).toHaveLength(1);
    expect(codigos.filter((c) => c === 409)).toHaveLength(9);
    const total = ctx.db.prepare("SELECT COUNT(*) AS n FROM agendamento WHERE inicio = '2026-12-03 14:00'").get().n;
    expect(total).toBe(1);
  });

  test('CT-02.5 o índice único do banco barra duplicidade mesmo fora do serviço', () => {
    const { alfa, caua, corte } = ctx.cenario;
    const cliente = ctx.repos.clientes.buscarPorTelefone(alfa.id, `55${TEL.marcos}`);
    const dados = {
      barbeariaId: alfa.id, clienteId: cliente.id, barbeiroId: caua.id, servicoId: corte.id,
      inicio: '2026-12-04 10:00', fim: '2026-12-04 10:30', status: 'AGENDADO', origem: 'APP', criadoEm: '2026-12-01 10:00',
    };
    ctx.repos.agendamentos.inserir(dados);
    expect(() => ctx.repos.agendamentos.inserir(dados)).toThrow(/UNIQUE constraint failed/);
  });

  test('CT-02.6 horário cancelado volta a ficar livre', async () => {
    const { caua, corte } = ctx.cenario;
    const ag = await ctx.agendar(marcos, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-02 10:00' });
    await ctx.http.post(`/api/agendamentos/${ag.body.id}/cancelar`).set(ctx.auth(marcos)).expect(200);
    expect((await ctx.agendar(paulo, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-02 10:00' })).status).toBe(201);
  });
});

describe('RF-12 cancelamento pelo cliente', () => {
  let ctx;
  let marcos;
  let agendamentoId;
  beforeEach(async () => {
    ctx = criarContexto();
    marcos = await ctx.loginCliente('alfa', TEL.marcos, 'Marcos Oliveira');
    const r = await ctx.agendar(marcos, { barbeiroId: ctx.cenario.caua.id, servicoId: ctx.cenario.corte.id, inicio: '2026-12-01 14:00' });
    agendamentoId = r.body.id;
  });

  const cancelar = (id, token) => ctx.http.post(`/api/agendamentos/${id}/cancelar`).set(ctx.auth(token));

  test('CT-12.1 cliente cancela antes do horário', async () => {
    const r = await cancelar(agendamentoId, marcos);
    expect(r.status).toBe(200);
    expect(r.body.status).toBe('CANCELADO');
  });

  test('CT-12.2 não cancela depois que o horário começou', async () => {
    ctx.relogio.definir('2026-12-01 14:00');
    const r = await cancelar(agendamentoId, marcos);
    expect(r.status).toBe(422);
    expect(r.body.erro).toBe('JA_INICIADO');
  });

  test('CT-12.3 não cancela agendamento de outro cliente nem um que não existe', async () => {
    const paulo = await ctx.loginCliente('alfa', TEL.paulo, 'Paulo Souza');
    expect((await cancelar(agendamentoId, paulo)).status).toBe(404);
    expect((await cancelar(99999, marcos)).status).toBe(404);
    expect((await cancelar('abc', marcos)).status).toBe(404);
    expect(ctx.statusDe(agendamentoId)).toBe('AGENDADO');
  });

  test('CT-12.4 cancelar duas vezes é recusado pela máquina de estados', async () => {
    await cancelar(agendamentoId, marcos);
    const r = await cancelar(agendamentoId, marcos);
    expect(r.status).toBe(422);
    expect(r.body.erro).toBe('TRANSICAO_INVALIDA');
  });
});
