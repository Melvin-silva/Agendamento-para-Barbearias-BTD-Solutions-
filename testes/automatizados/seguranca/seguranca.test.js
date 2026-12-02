'use strict';

/* RNF-03 isolamento entre barbearias e RNF-05 proteções da aplicação web. */

const { criarContexto, TEL } = require('../apoio/contexto');

describe('RNF-03 dados de uma barbearia nunca aparecem em outra', () => {
  let ctx;
  let tok;
  let agendamentoBeta;

  beforeEach(async () => {
    ctx = criarContexto(); // 01/12/2026 10:00
    tok = {
      clienteAlfa: await ctx.loginCliente('alfa', TEL.marcos, 'Marcos na Alfa'),
      clienteBeta: await ctx.loginCliente('beta', TEL.marcos, 'Marcos na Beta'),
      donoAlfa: await ctx.loginEquipe('alfa', TEL.donoA),
      cauaAlfa: await ctx.loginEquipe('alfa', TEL.caua),
      atendenteAlfa: await ctx.loginEquipe('alfa', TEL.atendenteA),
    };
    const r = await ctx.agendar(tok.clienteBeta, { barbeiroId: ctx.cenario.bruno.id, servicoId: ctx.cenario.corteBeta.id, inicio: '2026-12-01 11:00' });
    agendamentoBeta = r.body.id;
    ctx.relogio.definir('2026-12-01 11:10');
  });

  test('CT-RNF03.1 o mesmo telefone é um cliente diferente em cada barbearia', async () => {
    const alfa = await ctx.http.get('/api/eu').set(ctx.auth(tok.clienteAlfa));
    const beta = await ctx.http.get('/api/eu').set(ctx.auth(tok.clienteBeta));
    expect(alfa.body.usuario.nome).toBe('Marcos na Alfa');
    expect(beta.body.usuario.nome).toBe('Marcos na Beta');
    expect(alfa.body.usuario.id).not.toBe(beta.body.usuario.id);
    const meus = await ctx.http.get('/api/agendamentos/meus').set(ctx.auth(tok.clienteAlfa));
    expect(meus.body).toEqual([]);
  });

  test('CT-RNF03.2 cliente da Alfa não cancela agendamento da Beta', async () => {
    const r = await ctx.http.post(`/api/agendamentos/${agendamentoBeta}/cancelar`).set(ctx.auth(tok.clienteAlfa));
    expect(r.status).toBe(404);
    expect(ctx.statusDe(agendamentoBeta)).toBe('CONFIRMADO');
  });

  test('CT-RNF03.3 cliente da Alfa não agenda com barbeiro ou serviço da Beta', async () => {
    const { bruno, corteBeta, caua, corte } = ctx.cenario;
    expect((await ctx.agendar(tok.clienteAlfa, { barbeiroId: bruno.id, servicoId: corte.id, inicio: '2026-12-02 10:00' })).status).toBe(404);
    expect((await ctx.agendar(tok.clienteAlfa, { barbeiroId: caua.id, servicoId: corteBeta.id, inicio: '2026-12-02 10:00' })).status).toBe(404);
  });

  test('CT-RNF03.4 equipe da Alfa não lê nem altera agenda da Beta', async () => {
    const agenda = await ctx.http.get(`/api/painel/agenda?data=2026-12-01&barbeiroId=${ctx.cenario.bruno.id}`).set(ctx.auth(tok.donoAlfa));
    expect(agenda.body.agendamentos).toEqual([]);
    const tudo = await ctx.http.get('/api/painel/agenda?data=2026-12-01').set(ctx.auth(tok.donoAlfa));
    expect(tudo.body.agendamentos).toEqual([]);
    expect((await ctx.http.post(`/api/painel/agendamentos/${agendamentoBeta}/atendimento`).set(ctx.auth(tok.donoAlfa))).status).toBe(404);
    expect((await ctx.http.post(`/api/painel/agendamentos/${agendamentoBeta}/falta`).set(ctx.auth(tok.atendenteAlfa))).status).toBe(404);
    expect(ctx.statusDe(agendamentoBeta)).toBe('CONFIRMADO');
  });

  test('CT-RNF03.5 fechamento e faltas da Alfa não incluem a Beta', async () => {
    const dono = await ctx.loginEquipe('beta', TEL.donoB);
    await ctx.http.post(`/api/painel/agendamentos/${agendamentoBeta}/atendimento`).set(ctx.auth(dono)).expect(200);
    const fechamento = await ctx.http.get('/api/painel/fechamento?data=2026-12-01').set(ctx.auth(tok.donoAlfa));
    expect(fechamento.body.totais.quantidade).toBe(0);
    const faltas = await ctx.http.get('/api/painel/faltas').set(ctx.auth(tok.donoAlfa));
    expect(faltas.body.clientes).toEqual([]);
  });

  test('CT-RNF03.6 encaixe na Alfa com barbeiro da Beta é recusado', async () => {
    const r = await ctx.http.post('/api/painel/encaixes').set(ctx.auth(tok.atendenteAlfa))
      .send({ telefone: TEL.paulo, nome: 'Paulo', barbeiroId: ctx.cenario.bruno.id, servicoId: ctx.cenario.corte.id, inicio: '2026-12-01 15:00' });
    expect(r.status).toBe(404);
  });

  test('CT-RNF03.7 a aparência alterada pela Alfa não muda a Beta', async () => {
    await ctx.http.put('/api/painel/aparencia').set(ctx.auth(tok.donoAlfa))
      .send({ corPrimaria: '#14532d', corSecundaria: '#facc15', logoUrl: '' }).expect(200);
    expect((await ctx.http.get('/api/barbearias/beta')).body.corPrimaria).toBe('#7c2d12');
  });

  test('CT-RNF03.8 login com telefone da equipe da Beta na Alfa não dá acesso', async () => {
    const r = await ctx.http.post('/api/barbearias/alfa/auth/codigo').send({ telefone: TEL.donoB, tipo: 'FUNCIONARIO' });
    expect(r.body.codigoDemonstracao).toBeUndefined();
  });
});

describe('RNF-05 proteções da aplicação web', () => {
  let ctx;
  beforeEach(() => { ctx = criarContexto(); });

  test('CT-RNF05.3 respostas trazem cabeçalhos de segurança e escondem a tecnologia', async () => {
    const r = await ctx.http.get('/api/saude');
    expect(r.headers['content-security-policy']).toContain("default-src 'self'");
    expect(r.headers['content-security-policy']).toContain("frame-ancestors 'none'");
    expect(r.headers['x-content-type-options']).toBe('nosniff');
    expect(r.headers['x-frame-options']).toBe('DENY');
    expect(r.headers['x-powered-by']).toBeUndefined();
    const raiz = await ctx.http.get('/');
    expect(raiz.status).toBe(200);
    expect(raiz.body.api).toBe('/api');
    expect(raiz.headers['content-security-policy']).toBeDefined();
  });

  test('CT-RNF05.4 nome com HTML é recusado no cadastro (evita XSS)', async () => {
    await ctx.http.post('/api/barbearias/alfa/auth/codigo').send({ telefone: TEL.marcos, tipo: 'CLIENTE' });
    const r = await ctx.http.post('/api/barbearias/alfa/auth/verificar').send({
      telefone: TEL.marcos, codigo: ctx.codigoRecebido('alfa', TEL.marcos), tipo: 'CLIENTE', nome: '<img src=x onerror=alert(1)>',
    });
    expect(r.status).toBe(400);
  });

  test('CT-RNF05.5 tentativa de SQL injection no endereço não acha nada', async () => {
    const r = await ctx.http.get(`/api/barbearias/${encodeURIComponent("alfa' OR '1'='1")}/servicos`);
    expect(r.status).toBe(404);
    const total = ctx.db.prepare('SELECT COUNT(*) AS n FROM barbearia').get().n;
    expect(total).toBe(2);
  });

  test('CT-RNF05.6 JSON inválido e corpo grande demais são recusados sem erro interno', async () => {
    const invalido = await ctx.http.post('/api/barbearias/alfa/auth/codigo').set('Content-Type', 'application/json').send('{"telefone":');
    expect(invalido.status).toBe(400);
    expect(invalido.body.erro).toBe('JSON_INVALIDO');
    const grande = await ctx.http.post('/api/barbearias/alfa/auth/codigo').send({ telefone: 'x'.repeat(30_000), tipo: 'CLIENTE' });
    expect(grande.status).toBe(413);
  });

  test('CT-RNF05.7 endereço inexistente da API devolve 404 em JSON', async () => {
    const r = await ctx.http.get('/api/nao-existe');
    expect(r.status).toBe(404);
    expect(r.body.erro).toBe('NAO_ENCONTRADO');
  });

  test('CT-RNF05.8 erro inesperado vira 500 sem expor detalhes internos', async () => {
    jest.spyOn(ctx.servicos.agenda, 'listarServicos').mockImplementation(() => { throw new Error('SQLITE_BUSY detalhe interno'); });
    const r = await ctx.http.get('/api/barbearias/alfa/servicos');
    expect(r.status).toBe(500);
    expect(JSON.stringify(r.body)).not.toContain('SQLITE');
  });

  test('CT-RNF05.9 em produção (modo demonstração desligado) o código não aparece e o simulador some', async () => {
    const producao = criarContexto({ modoDemonstracao: false });
    const r = await producao.http.post('/api/barbearias/alfa/auth/codigo').send({ telefone: TEL.marcos, tipo: 'CLIENTE' });
    expect(r.status).toBe(200);
    expect(r.body.codigoDemonstracao).toBeUndefined();
    expect((await producao.http.get('/api/demo/relogio')).status).toBe(404);
    expect((await producao.http.post('/api/demo/rotinas/executar')).status).toBe(404);
  });
});

describe('RNF-13 acesso do app Flutter à API (CORS)', () => {
  test('CT-RNF13.1 a API aceita chamadas de outra origem e responde ao pré-voo (OPTIONS)', async () => {
    const ctx = criarContexto();
    const pre = await ctx.http.options('/api/agendamentos').set('Origin', 'http://localhost:5000')
      .set('Access-Control-Request-Method', 'POST').set('Access-Control-Request-Headers', 'authorization,content-type');
    expect(pre.status).toBe(204);
    expect(pre.headers['access-control-allow-origin']).toBe('*');
    expect(pre.headers['access-control-allow-headers']).toMatch(/Authorization/);
    const r = await ctx.http.get('/api/barbearias').set('Origin', 'http://localhost:5000');
    expect(r.headers['access-control-allow-origin']).toBe('*');
  });

  test('CT-RNF13.2 com lista de origens, só as permitidas recebem liberação', async () => {
    const { liberarCors } = require('../../../src/web/middlewares');
    const express = require('express');
    const request = require('supertest');
    const app = express();
    app.use(liberarCors('https://app.btd.com.br'));
    app.get('/x', (_req, res) => res.json({ ok: true }));
    const ok = await request(app).get('/x').set('Origin', 'https://app.btd.com.br');
    expect(ok.headers['access-control-allow-origin']).toBe('https://app.btd.com.br');
    const negado = await request(app).get('/x').set('Origin', 'https://site-qualquer.com');
    expect(negado.headers['access-control-allow-origin']).toBeUndefined();
  });
});

describe('RNF-02 monitoramento de disponibilidade', () => {
  test('CT-RNF02.1 endpoint de saúde responde sem login, para o monitor externo', async () => {
    const ctx = criarContexto();
    const r = await ctx.http.get('/api/saude');
    expect(r.status).toBe(200);
    expect(r.body).toEqual({ status: 'ok', agora: '2026-12-01 10:00' });
  });
});

describe('Simulador (somente modo demonstração)', () => {
  test('CT-DEMO.1 rotas do simulador funcionam e validam entrada', async () => {
    const ctx = criarContexto();
    await ctx.loginCliente('alfa', TEL.marcos, 'Marcos');
    const contatos = await ctx.http.get('/api/demo/contatos?b=alfa');
    expect(contatos.body[0]).toMatchObject({ nome: 'Marcos', papel: 'CLIENTE', telefoneFormatado: '(81) 91111-0001' });
    const conversa = await ctx.http.get(`/api/demo/whatsapp?b=alfa&telefone=${TEL.marcos}`);
    expect(conversa.body.mensagens).toHaveLength(1);
    expect((await ctx.http.get('/api/demo/whatsapp?b=alfa&telefone=1')).status).toBe(400);
    expect((await ctx.http.post('/api/demo/whatsapp/responder').send({ barbearia: 'alfa', telefone: TEL.marcos, texto: 'SIM' })).body.resultado)
      .toBe('SEM_AGENDAMENTO');
    expect((await ctx.http.post('/api/demo/relogio/avancar').send({ minutos: 60 })).body.agora).toBe('2026-12-01 11:00');
    expect((await ctx.http.post('/api/demo/relogio/avancar').send({ minutos: 0 })).status).toBe(400);
    expect((await ctx.http.get('/api/demo/relogio')).body.agora).toBe('2026-12-01 11:00');
    expect((await ctx.http.post('/api/demo/relogio/reiniciar')).body.agora).toBe('2026-12-01 10:00');
    expect((await ctx.http.post('/api/demo/rotinas/executar')).body).toMatchObject({ lembretes: { enviados: 0 }, liberacao: { liberados: 0 } });
  });
});
