'use strict';

/* RF-05, RF-06, RF-07, RF-09, RF-10, RF-11, RF-13, RN-09, RN-12, RN-14, RN-16 — área da equipe. */

const { criarContexto, TEL } = require('../apoio/contexto');

/**
 * Cenário do dia 01/12: três clientes marcados às 11h (Cauã), 11h (Rafael) e 12h (Cauã, Corte + barba).
 * Depois o relógio vai para 13:05, quando todos os horários já começaram.
 */
async function montarDia() {
  const ctx = criarContexto(); // 01/12/2026 10:00
  const { caua, rafael, corte, corteBarba } = ctx.cenario;
  const marcos = await ctx.loginCliente('alfa', TEL.marcos, 'Marcos Oliveira');
  const paulo = await ctx.loginCliente('alfa', TEL.paulo, 'Paulo Souza');
  const lucas = await ctx.loginCliente('alfa', TEL.lucas, 'Lucas Ferreira');
  const ids = {
    marcosCaua: (await ctx.agendar(marcos, { barbeiroId: caua.id, servicoId: corte.id, inicio: '2026-12-01 11:00' })).body.id,
    pauloRafael: (await ctx.agendar(paulo, { barbeiroId: rafael.id, servicoId: corte.id, inicio: '2026-12-01 11:00' })).body.id,
    lucasCaua: (await ctx.agendar(lucas, { barbeiroId: caua.id, servicoId: corteBarba.id, inicio: '2026-12-01 12:00' })).body.id,
  };
  const tokens = {
    dono: await ctx.loginEquipe('alfa', TEL.donoA),
    caua: await ctx.loginEquipe('alfa', TEL.caua),
    rafael: await ctx.loginEquipe('alfa', TEL.rafael),
    atendente: await ctx.loginEquipe('alfa', TEL.atendenteA),
    marcos,
  };
  ctx.relogio.definir('2026-12-01 13:05');
  return { ctx, ids, tokens };
}

describe('RF-09 / RN-14 agenda do dia por perfil', () => {
  let ctx; let ids; let tokens;
  beforeEach(async () => ({ ctx, ids, tokens } = await montarDia()));
  const agenda = (token, consulta = 'data=2026-12-01') => ctx.http.get(`/api/painel/agenda?${consulta}`).set(ctx.auth(token));

  test('CT-09.1 dono vê a agenda de todos os barbeiros, em ordem de horário', async () => {
    const r = await agenda(tokens.dono);
    expect(r.status).toBe(200);
    expect(r.body.agendamentos.map((a) => [a.inicio.slice(11), a.barbeiro])).toEqual([
      ['11:00', 'Cauã Silva'], ['11:00', 'Rafael Costa'], ['12:00', 'Cauã Silva'],
    ]);
    expect(r.body.agendamentos[0].cliente).toEqual({ nome: 'Marcos Oliveira', telefone: '(81) 91111-0001' });
  });

  test('CT-09.2 (US-08) barbeiro vê só a própria agenda', async () => {
    const r = await agenda(tokens.caua);
    expect(r.body.agendamentos.map((a) => a.id)).toEqual([ids.marcosCaua, ids.lucasCaua]);
    const outro = await agenda(tokens.caua, `data=2026-12-01&barbeiroId=${ctx.cenario.rafael.id}`);
    expect(outro.status).toBe(403);
  });

  test('CT-09.3 atendente e dono podem filtrar por barbeiro', async () => {
    const r = await agenda(tokens.atendente, `data=2026-12-01&barbeiroId=${ctx.cenario.rafael.id}`);
    expect(r.body.agendamentos.map((a) => a.id)).toEqual([ids.pauloRafael]);
  });

  test('CT-09.4 data e filtro inválidos são recusados; cliente não acessa o painel', async () => {
    expect((await agenda(tokens.dono, 'data=01-12-2026')).status).toBe(400);
    expect((await agenda(tokens.dono, 'data=2026-12-01&barbeiroId=x')).status).toBe(400);
    expect((await agenda(tokens.marcos)).status).toBe(403);
  });
});

describe('RF-05 / RN-09 registro do atendimento', () => {
  let ctx; let ids; let tokens;
  beforeEach(async () => ({ ctx, ids, tokens } = await montarDia()));
  const atender = (token, id, corpo = {}) =>
    ctx.http.post(`/api/painel/agendamentos/${id}/atendimento`).set(ctx.auth(token)).send(corpo);

  test('CT-05.1 (US-04) barbeiro registra o atendimento e a comissão é calculada', async () => {
    const r = await atender(tokens.caua, ids.marcosCaua);
    expect(r.status).toBe(200);
    expect(r.body.status).toBe('CONCLUIDO');
    expect(r.body.atendimento).toEqual({ valorCobradoCentavos: 3500, valorComissaoCentavos: 1400 });
  });

  test('CT-05.2 valor cobrado diferente do preço de tabela', async () => {
    const r = await atender(tokens.caua, ids.lucasCaua, { valorCobradoCentavos: 5000 });
    expect(r.body.atendimento).toEqual({ valorCobradoCentavos: 5000, valorComissaoCentavos: 2000 });
  });

  test('CT-05.3 barbeiro não registra atendimento de colega; atendente não registra atendimento', async () => {
    expect((await atender(tokens.caua, ids.pauloRafael)).status).toBe(403);
    expect((await atender(tokens.atendente, ids.pauloRafael)).status).toBe(403);
    expect((await atender(tokens.dono, ids.pauloRafael)).status).toBe(200);
  });

  test('CT-05.4 não registra antes do horário, duas vezes ou com valor inválido', async () => {
    ctx.relogio.definir('2026-12-01 10:59');
    expect((await atender(tokens.caua, ids.marcosCaua)).body.erro).toBe('AINDA_NAO_COMECOU');
    ctx.relogio.definir('2026-12-01 13:05');
    expect((await atender(tokens.caua, ids.marcosCaua, { valorCobradoCentavos: -10 })).status).toBe(400);
    expect((await atender(tokens.caua, ids.marcosCaua, { valorCobradoCentavos: 12.5 })).status).toBe(400);
    expect((await atender(tokens.caua, ids.marcosCaua, { valorCobradoCentavos: '3500' })).status).toBe(400);
    expect((await atender(tokens.caua, ids.marcosCaua)).status).toBe(200);
    expect((await atender(tokens.caua, ids.marcosCaua)).body.erro).toBe('TRANSICAO_INVALIDA');
    expect((await atender(tokens.caua, 99999)).status).toBe(404);
  });

  test('CT-05.5 a comissão gravada não muda se o percentual do barbeiro mudar depois (RN-09)', async () => {
    await atender(tokens.caua, ids.marcosCaua);
    ctx.db.prepare('UPDATE funcionario SET percentual_comissao = 60 WHERE id = ?').run(ctx.cenario.caua.id);
    const r = await ctx.http.get('/api/painel/fechamento?data=2026-12-01').set(ctx.auth(tokens.dono));
    expect(r.body.barbeiros[0].totalComissaoCentavos).toBe(1400);
  });
});

describe('RF-13 registro de falta', () => {
  let ctx; let ids; let tokens;
  beforeEach(async () => ({ ctx, ids, tokens } = await montarDia()));
  const faltar = (token, id) => ctx.http.post(`/api/painel/agendamentos/${id}/falta`).set(ctx.auth(token));

  test('CT-13.1 atendente registra falta depois do horário', async () => {
    const r = await faltar(tokens.atendente, ids.pauloRafael);
    expect(r.status).toBe(200);
    expect(r.body.status).toBe('FALTOU');
  });

  test('CT-13.2 não registra falta antes do horário nem em atendimento concluído', async () => {
    ctx.relogio.definir('2026-12-01 11:59');
    expect((await faltar(tokens.caua, ids.lucasCaua)).body.erro).toBe('AINDA_NAO_COMECOU');
    await ctx.http.post(`/api/painel/agendamentos/${ids.marcosCaua}/atendimento`).set(ctx.auth(tokens.caua)).expect(200);
    expect((await faltar(tokens.caua, ids.marcosCaua)).body.erro).toBe('TRANSICAO_INVALIDA');
  });

  test('CT-13.3 barbeiro não registra falta em agendamento de colega', async () => {
    expect((await faltar(tokens.caua, ids.pauloRafael)).status).toBe(403);
  });
});

describe('RF-06 fechamento do dia', () => {
  let ctx; let ids; let tokens;
  beforeEach(async () => {
    ({ ctx, ids, tokens } = await montarDia());
    const atender = (token, id) => ctx.http.post(`/api/painel/agendamentos/${id}/atendimento`).set(ctx.auth(token)).expect(200);
    await atender(tokens.caua, ids.marcosCaua);   // 3500 * 40% = 1400
    await atender(tokens.rafael, ids.pauloRafael); // 3500 * 50% = 1750
    await atender(tokens.caua, ids.lucasCaua);    // 5500 * 40% = 2200
  });
  const fechamento = (token, data = '2026-12-01') => ctx.http.get(`/api/painel/fechamento?data=${data}`).set(ctx.auth(token));

  test('CT-06.1 (US-05) dono vê o total por barbeiro, com comissão', async () => {
    const r = await fechamento(tokens.dono);
    expect(r.status).toBe(200);
    expect(r.body.totais).toEqual({ quantidade: 3, totalCobradoCentavos: 12500, totalComissaoCentavos: 5350, totalBarbeariaCentavos: 7150 });
    expect(r.body.barbeiros.map((b) => [b.barbeiro, b.quantidade, b.totalCobradoCentavos, b.totalComissaoCentavos])).toEqual([
      ['Cauã Silva', 2, 9000, 3600],
      ['Rafael Costa', 1, 3500, 1750],
    ]);
  });

  test('CT-06.2 barbeiro vê só o próprio fechamento; atendente não vê', async () => {
    const r = await fechamento(tokens.rafael);
    expect(r.body.barbeiros).toHaveLength(1);
    expect(r.body.totais.totalComissaoCentavos).toBe(1750);
    expect((await fechamento(tokens.atendente)).status).toBe(403);
  });

  test('CT-06.3 dia sem atendimentos e data inválida', async () => {
    expect((await fechamento(tokens.dono, '2026-12-02')).body.totais.quantidade).toBe(0);
    expect((await fechamento(tokens.dono, 'hoje')).status).toBe(400);
  });
});

describe('RF-10 / RN-12 histórico de faltas', () => {
  let ctx; let ids; let tokens;
  beforeEach(async () => {
    ({ ctx, ids, tokens } = await montarDia());
    await ctx.http.post(`/api/painel/agendamentos/${ids.marcosCaua}/falta`).set(ctx.auth(tokens.caua)).expect(200);
    await ctx.http.post(`/api/painel/agendamentos/${ids.pauloRafael}/atendimento`).set(ctx.auth(tokens.rafael)).expect(200);
  });

  test('CT-10.1 (US-09) dono vê faltas por cliente e a taxa de faltas', async () => {
    const r = await ctx.http.get('/api/painel/faltas').set(ctx.auth(tokens.dono));
    expect(r.status).toBe(200);
    expect(r.body.clientes[0]).toMatchObject({
      nome: 'Marcos Oliveira', telefone: '(81) 91111-0001', totalAgendamentos: 1, faltas: 1, ultimaFalta: '2026-12-01 11:00',
    });
    expect(r.body.indicador.geral).toEqual({ faltas: 1, comparecimentos: 1, taxaFaltasPercentual: 50 });
    expect(r.body.indicador.horarioNobre).toEqual({ faltas: 0, comparecimentos: 0, taxaFaltasPercentual: 0 });
    expect(r.body.indicador.metaPercentual).toBe(10);
  });

  test('CT-10.2 somente o dono acessa o histórico', async () => {
    expect((await ctx.http.get('/api/painel/faltas').set(ctx.auth(tokens.caua))).status).toBe(403);
    expect((await ctx.http.get('/api/painel/faltas').set(ctx.auth(tokens.atendente))).status).toBe(403);
  });

  test('CT-10.3 cliente com falta continua podendo agendar (sem bloqueio automático)', async () => {
    const r = await ctx.agendar(tokens.marcos, { barbeiroId: ctx.cenario.caua.id, servicoId: ctx.cenario.corte.id, inicio: '2026-12-02 10:00' });
    expect(r.status).toBe(201);
  });

  test('CT-10.4 horário nobre (hipótese P-02) conta sexta 17h–20h e sábado', () => {
    const { alfa, caua, corte } = ctx.cenario;
    const cliente = ctx.repos.clientes.buscarPorTelefone(alfa.id, `55${TEL.lucas}`);
    const inserir = (inicio, status) => ctx.repos.agendamentos.inserir({
      barbeariaId: alfa.id, clienteId: cliente.id, barbeiroId: caua.id, servicoId: corte.id,
      inicio, fim: inicio.replace(/:00$/, ':30'), status, origem: 'APP', criadoEm: '2026-11-01 10:00',
    });
    inserir('2026-11-27 18:00', 'FALTOU');    // sexta 18h  -> nobre
    inserir('2026-11-28 10:00', 'CONCLUIDO'); // sábado     -> nobre
    inserir('2026-11-27 10:00', 'FALTOU');    // sexta 10h  -> não nobre
    const r = ctx.servicos.equipe.historicoDeFaltas({ barbeariaId: alfa.id });
    expect(r.indicador.horarioNobre).toEqual({ faltas: 1, comparecimentos: 1, taxaFaltasPercentual: 50 });
  });
});

describe('RF-11 encaixe pelo atendente', () => {
  let ctx; let tokens;
  beforeEach(async () => ({ ctx, tokens } = await montarDia()));
  const encaixar = (token, corpo) => ctx.http.post('/api/painel/encaixes').set(ctx.auth(token)).send({
    barbeiroId: ctx.cenario.rafael.id, servicoId: ctx.cenario.corte.id, inicio: '2026-12-01 14:10', ...corpo,
  });

  test('CT-11.1 atendente encaixa cliente novo fora da grade de 30 min; já nasce confirmado', async () => {
    const r = await encaixar(tokens.atendente, { telefone: '(81) 97777-0000', nome: 'Cliente da Porta' });
    expect(r.status).toBe(201);
    expect(r.body).toMatchObject({ status: 'CONFIRMADO', origem: 'ENCAIXE', inicio: '2026-12-01 14:10', cliente: { nome: 'Cliente da Porta' } });
  });

  test('CT-11.2 encaixe de cliente que já existe não precisa de nome', async () => {
    const r = await encaixar(tokens.dono, { telefone: TEL.marcos });
    expect(r.status).toBe(201);
    expect(r.body.cliente.nome).toBe('Marcos Oliveira');
  });

  test('CT-11.3 encaixe respeita o conflito de horário (UC-07 inclui UC-03)', async () => {
    expect((await encaixar(tokens.atendente, { telefone: '81977770000', nome: 'Fulano', inicio: '2026-12-01 14:00' })).status).toBe(201);
    const sobreposto = await encaixar(tokens.atendente, { telefone: '81977770001', nome: 'Beltrano', inicio: '2026-12-01 14:15' });
    expect(sobreposto.status).toBe(409);
    expect(sobreposto.body.erro).toBe('HORARIO_OCUPADO');
  });

  test('CT-11.4 validações e permissões do encaixe', async () => {
    expect((await encaixar(tokens.atendente, { telefone: '81977770000' })).status).toBe(400); // cliente novo sem nome
    expect((await encaixar(tokens.atendente, { telefone: 'abc', nome: 'Fulano' })).status).toBe(400);
    expect((await encaixar(tokens.caua, { telefone: '81977770000', nome: 'Fulano' })).status).toBe(403);
    expect((await encaixar(tokens.marcos, { telefone: '81977770000', nome: 'Fulano' })).status).toBe(403);
  });
});

describe('RF-07 / RN-16 logo e cores da barbearia', () => {
  let ctx; let tokens;
  beforeEach(async () => ({ ctx, tokens } = await montarDia()));
  const salvar = (token, corpo) => ctx.http.put('/api/painel/aparencia').set(ctx.auth(token)).send({
    corPrimaria: '#14532d', corSecundaria: '#facc15', logoUrl: 'https://exemplo.com/logo.png', ...corpo,
  });

  test('CT-07.1 (US-06) dono troca logo e cores e o cliente passa a ver', async () => {
    expect((await salvar(tokens.dono, {})).status).toBe(200);
    const publico = await ctx.http.get('/api/barbearias/alfa');
    expect(publico.body).toMatchObject({ corPrimaria: '#14532d', corSecundaria: '#facc15', logoUrl: 'https://exemplo.com/logo.png' });
  });

  test('CT-07.2 logo pode ser removido ou apontar para arquivo local', async () => {
    expect((await salvar(tokens.dono, { logoUrl: '' })).body.logoUrl).toBeNull();
    expect((await salvar(tokens.dono, { logoUrl: '/img/logo.png' })).body.logoUrl).toBe('/img/logo.png');
  });

  test('CT-07.3 recusa cor inválida, cor sem contraste e endereço de logo perigoso', async () => {
    expect((await salvar(tokens.dono, { corPrimaria: 'verde' })).status).toBe(400);
    expect((await salvar(tokens.dono, { corPrimaria: '#ffff00' })).body.erro).toBe('CONTRASTE_INSUFICIENTE');
    expect((await salvar(tokens.dono, { logoUrl: 'javascript:alert(1)' })).status).toBe(400);
    expect((await salvar(tokens.dono, { logoUrl: 'http://exemplo.com/logo.png' })).status).toBe(400);
    expect((await salvar(tokens.dono, { logoUrl: '/../segredo' })).status).toBe(400);
    expect((await salvar(tokens.dono, { logoUrl: 'nao é url' })).status).toBe(400);
    expect((await salvar(tokens.dono, { logoUrl: `https://exemplo.com/${'a'.repeat(500)}` })).status).toBe(400);
  });

  test('CT-07.4 só o dono altera a aparência', async () => {
    expect((await salvar(tokens.caua, {})).status).toBe(403);
    expect((await salvar(tokens.atendente, {})).status).toBe(403);
  });
});
