'use strict';

/* RF-08, RD-01, RNF-03, RNF-05, RNF-06, RN-13 — login por telefone e código de uso único. */

const { criarContexto, TEL } = require('../apoio/contexto');

const pedirCodigo = (ctx, telefone, tipo = 'CLIENTE', slug = 'alfa') =>
  ctx.http.post(`/api/barbearias/${slug}/auth/codigo`).send({ telefone, tipo });
const verificar = (ctx, corpo, slug = 'alfa') =>
  ctx.http.post(`/api/barbearias/${slug}/auth/verificar`).send({ tipo: 'CLIENTE', ...corpo });

describe('RF-08 login do cliente por telefone e código', () => {
  let ctx;
  beforeEach(() => { ctx = criarContexto(); });

  test('CT-08.1 cliente novo recebe o código no WhatsApp e entra informando o nome', async () => {
    const pedido = await pedirCodigo(ctx, '(81) 91111-0001');
    expect(pedido.status).toBe(200);
    expect(pedido.body.clienteNovo).toBe(true);
    const mensagem = ctx.ultimaMensagem('alfa', TEL.marcos);
    expect(mensagem.direcao).toBe('ENVIADA');
    expect(mensagem.texto).toMatch(/código de acesso é \d{6}.*5 minutos/);

    const r = await verificar(ctx, { telefone: TEL.marcos, codigo: ctx.codigoRecebido('alfa', TEL.marcos), nome: 'Marcos Oliveira' });
    expect(r.status).toBe(200);
    expect(r.body.token).toMatch(/^[a-f0-9]{64}$/);
    expect(r.body.usuario).toEqual({ id: expect.any(Number), nome: 'Marcos Oliveira', telefone: '(81) 91111-0001', perfil: 'CLIENTE' });

    const eu = await ctx.http.get('/api/eu').set(ctx.auth(r.body.token));
    expect(eu.status).toBe(200);
    expect(eu.body.barbearia.slug).toBe('alfa');
  });

  test('CT-08.2 cliente que já existe entra sem informar o nome de novo', async () => {
    await ctx.loginCliente('alfa', TEL.marcos, 'Marcos Oliveira');
    const pedido = await pedirCodigo(ctx, TEL.marcos);
    expect(pedido.body.clienteNovo).toBe(false);
    const r = await verificar(ctx, { telefone: TEL.marcos, codigo: ctx.codigoRecebido('alfa', TEL.marcos) });
    expect(r.status).toBe(200);
    expect(r.body.usuario.nome).toBe('Marcos Oliveira');
  });

  test('CT-08.3 primeiro acesso sem nome é recusado e o código continua valendo', async () => {
    await pedirCodigo(ctx, TEL.marcos);
    const codigo = ctx.codigoRecebido('alfa', TEL.marcos);
    const semNome = await verificar(ctx, { telefone: TEL.marcos, codigo });
    expect(semNome.status).toBe(400);
    const comNome = await verificar(ctx, { telefone: TEL.marcos, codigo, nome: 'Marcos' });
    expect(comNome.status).toBe(200);
  });

  test('CT-08.4 código errado é recusado e, após 5 erros, o código é bloqueado', async () => {
    await pedirCodigo(ctx, TEL.marcos);
    const certo = ctx.codigoRecebido('alfa', TEL.marcos);
    const errado = certo === '000000' ? '111111' : '000000';
    for (let i = 0; i < 5; i++) {
      const r = await verificar(ctx, { telefone: TEL.marcos, codigo: errado, nome: 'Marcos' });
      expect(r.status).toBe(401);
      expect(r.body.erro).toBe('CODIGO_INVALIDO');
    }
    const bloqueado = await verificar(ctx, { telefone: TEL.marcos, codigo: certo, nome: 'Marcos' });
    expect(bloqueado.status).toBe(429);
    expect(bloqueado.body.erro).toBe('CODIGO_BLOQUEADO');
  });

  test('CT-08.5 código vale por 5 minutos (RNF-03)', async () => {
    await pedirCodigo(ctx, TEL.marcos);
    const codigo = ctx.codigoRecebido('alfa', TEL.marcos);
    ctx.relogio.avancar(5);
    const expirado = await verificar(ctx, { telefone: TEL.marcos, codigo, nome: 'Marcos' });
    expect(expirado.status).toBe(401);
    expect(expirado.body.erro).toBe('CODIGO_EXPIRADO');

    await pedirCodigo(ctx, TEL.paulo);
    ctx.relogio.avancar(4);
    const valido = await verificar(ctx, { telefone: TEL.paulo, codigo: ctx.codigoRecebido('alfa', TEL.paulo), nome: 'Paulo' });
    expect(valido.status).toBe(200);
  });

  test('CT-08.6 código é de uso único e um código novo invalida o anterior (RN-13)', async () => {
    await pedirCodigo(ctx, TEL.marcos);
    const primeiro = ctx.codigoRecebido('alfa', TEL.marcos);
    await pedirCodigo(ctx, TEL.marcos);
    const segundo = ctx.codigoRecebido('alfa', TEL.marcos);

    if (primeiro !== segundo) {
      const antigo = await verificar(ctx, { telefone: TEL.marcos, codigo: primeiro, nome: 'Marcos' });
      expect(antigo.status).toBe(401);
    }
    const ok = await verificar(ctx, { telefone: TEL.marcos, codigo: segundo, nome: 'Marcos' });
    expect(ok.status).toBe(200);
    const reuso = await verificar(ctx, { telefone: TEL.marcos, codigo: segundo });
    expect(reuso.status).toBe(401);
    expect(reuso.body.erro).toBe('CODIGO_EXPIRADO');
  });

  test('CT-08.7 no máximo 5 códigos por hora para o mesmo telefone (RNF-05)', async () => {
    for (let i = 0; i < 5; i++) expect((await pedirCodigo(ctx, TEL.marcos)).status).toBe(200);
    const sexto = await pedirCodigo(ctx, TEL.marcos);
    expect(sexto.status).toBe(429);
    ctx.relogio.avancar(61);
    expect((await pedirCodigo(ctx, TEL.marcos)).status).toBe(200);
  });

  test('CT-08.8 telefone, tipo e código mal formatados são recusados', async () => {
    expect((await pedirCodigo(ctx, '12345')).status).toBe(400);
    expect((await pedirCodigo(ctx, TEL.marcos, 'ADMIN')).status).toBe(400);
    expect((await verificar(ctx, { telefone: TEL.marcos, codigo: '12ab56' })).status).toBe(400);
    expect((await ctx.http.post('/api/barbearias/alfa/auth/codigo').send('nada')).status).toBe(400);
    expect((await ctx.http.post('/api/barbearias/nao-existe/auth/codigo').send({ telefone: TEL.marcos, tipo: 'CLIENTE' })).status).toBe(404);
  });

  test('CT-08.9 falha no WhatsApp ao enviar o código devolve 503', async () => {
    jest.spyOn(ctx.whatsapp, 'enviar').mockImplementation(() => { throw new Error('fora do ar'); });
    const r = await pedirCodigo(ctx, TEL.marcos);
    expect(r.status).toBe(503);
    expect(r.body.erro).toBe('WHATSAPP_INDISPONIVEL');
  });
});

describe('RD-01 / RNF-05 dados pessoais e guarda do código', () => {
  let ctx;
  beforeEach(() => { ctx = criarContexto(); });

  test('CT-RD01.1 a tabela de clientes só tem nome e telefone como dados pessoais (sem CPF)', () => {
    const colunas = ctx.db.prepare('PRAGMA table_info(cliente)').all().map((c) => c.name);
    expect(colunas).toEqual(['id', 'barbearia_id', 'nome', 'telefone', 'criado_em']);
  });

  test('CT-RD01.2 um CPF enviado no cadastro é ignorado', async () => {
    await pedirCodigo(ctx, TEL.marcos);
    const r = await verificar(ctx, {
      telefone: TEL.marcos, codigo: ctx.codigoRecebido('alfa', TEL.marcos), nome: 'Marcos', cpf: '123.456.789-00',
    });
    expect(r.status).toBe(200);
    const linha = ctx.db.prepare('SELECT * FROM cliente WHERE id = ?').get(r.body.usuario.id);
    expect(JSON.stringify(linha)).not.toContain('123.456.789');
  });

  test('CT-RNF05.1 o código não fica gravado em texto puro', async () => {
    await pedirCodigo(ctx, TEL.marcos);
    const codigo = ctx.codigoRecebido('alfa', TEL.marcos);
    const { codigo_hash: hash } = ctx.db.prepare('SELECT codigo_hash FROM codigo_acesso').get();
    expect(hash).not.toContain(codigo);
    expect(hash).toMatch(/^[a-f0-9]{16}:[a-f0-9]{64}$/);
  });

  test('CT-RNF05.2 o token de sessão também só é guardado como hash', async () => {
    const token = await ctx.loginCliente('alfa', TEL.marcos);
    const { token_hash: hash } = ctx.db.prepare('SELECT token_hash FROM sessao').get();
    expect(hash).not.toBe(token);
  });
});

describe('Login da equipe e sessão (RNF-06)', () => {
  let ctx;
  beforeEach(() => { ctx = criarContexto(); });

  test('CT-08.10 telefone fora da equipe recebe resposta genérica e nenhum código', async () => {
    const r = await pedirCodigo(ctx, TEL.marcos, 'FUNCIONARIO');
    expect(r.status).toBe(200);
    expect(r.body.codigoDemonstracao).toBeUndefined();
    expect(ctx.conversa('alfa', TEL.marcos)).toHaveLength(0);
  });

  test('CT-08.11 dono entra pelo próprio celular e recebe o perfil DONO', async () => {
    const token = await ctx.loginEquipe('alfa', TEL.donoA);
    const eu = await ctx.http.get('/api/eu').set(ctx.auth(token));
    expect(eu.body.usuario).toEqual({ id: ctx.cenario.donoA.id, nome: 'Ricardo Lima', perfil: 'DONO' });
  });

  test('CT-RNF06.1 sessão da equipe expira em 12 horas; a do cliente dura 30 dias', async () => {
    const equipe = await ctx.loginEquipe('alfa', TEL.caua);
    const cliente = await ctx.loginCliente('alfa', TEL.marcos);
    ctx.relogio.avancar(12 * 60 - 1);
    expect((await ctx.http.get('/api/eu').set(ctx.auth(equipe))).status).toBe(200);
    ctx.relogio.avancar(1);
    expect((await ctx.http.get('/api/eu').set(ctx.auth(equipe))).status).toBe(401);
    expect((await ctx.http.get('/api/eu').set(ctx.auth(cliente))).status).toBe(200);
    ctx.relogio.avancar(30 * 24 * 60);
    expect((await ctx.http.get('/api/eu').set(ctx.auth(cliente))).status).toBe(401);
  });

  test('CT-RNF06.2 sair invalida o token', async () => {
    const token = await ctx.loginCliente('alfa', TEL.marcos);
    expect((await ctx.http.post('/api/auth/sair').set(ctx.auth(token))).status).toBe(204);
    expect((await ctx.http.get('/api/eu').set(ctx.auth(token))).status).toBe(401);
  });

  test('CT-RNF06.3 token ausente, malformado ou inventado é recusado', async () => {
    expect((await ctx.http.get('/api/eu')).status).toBe(401);
    expect((await ctx.http.get('/api/eu').set({ Authorization: 'Bearer abc' })).status).toBe(401);
    expect((await ctx.http.get('/api/eu').set({ Authorization: `Bearer ${'a'.repeat(64)}` })).status).toBe(401);
    expect((await ctx.http.get('/api/eu').set({ Authorization: 'Basic xyz' })).status).toBe(401);
  });

  test('CT-RNF06.4 funcionário desativado perde o acesso na hora', async () => {
    const token = await ctx.loginEquipe('alfa', TEL.caua);
    ctx.db.prepare('UPDATE funcionario SET ativo = 0 WHERE id = ?').run(ctx.cenario.caua.id);
    expect((await ctx.http.get('/api/eu').set(ctx.auth(token))).status).toBe(401);
  });
});
