'use strict';

/*
 * Teste de ponta a ponta pela interface: o APP FLUTTER ligado ao SERVIDOR REAL (APP-E2E).
 * 1. Sobe o servidor Node (src/server.js) com um banco novo, na porta 3200.
 * 2. Serve o app Flutter compilado para web (flutter build web --dart-define=SERVIDOR=http://localhost:3200).
 * 3. Usa o app no Edge/Chrome em tamanho de celular e confere, pela API, que os dados foram gravados no banco.
 * 4. Desliga o servidor e confere o modo demonstração (offline).
 * Salva capturas em app_flutter/capturas.
 *
 * Uso: node testes/e2e/app-flutter.e2e.js <pasta do build web do app>
 */

const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const assert = require('node:assert/strict');
const { spawn } = require('node:child_process');
const express = require('express');
const puppeteer = require('puppeteer-core');

const RAIZ = path.join(__dirname, '..', '..');
const PASTA_WEB = path.resolve(process.argv[2] || path.join(RAIZ, 'app_flutter', 'build', 'web'));
const PASTA_CAPTURAS = path.join(RAIZ, 'app_flutter', 'capturas');
const PORTA_API = 3200;
const API = `http://localhost:${PORTA_API}/api`;
const NAVEGADORES = [
  process.env.CHROME_PATH,
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
  'C:/Program Files/Microsoft/Edge/Application/msedge.exe',
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  '/usr/bin/google-chrome',
  '/usr/bin/chromium',
].filter(Boolean);

const esperar = (ms) => new Promise((ok) => setTimeout(ok, ms));
const passos = [];
function ok(id, descricao, extra = {}) {
  passos.push({ id, descricao, resultado: 'passou', ...extra });
  console.log(`  ✔ ${id} ${descricao}`);
}

function subirServidor() {
  const banco = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'btd-e2e-')), 'barbearia.db');
  const processo = spawn(process.execPath, [path.join(RAIZ, 'src', 'server.js')], {
    env: { ...process.env, PORT: String(PORTA_API), CAMINHO_BANCO: banco, MODO_DEMONSTRACAO: 'true' },
    stdio: ['ignore', 'pipe', 'pipe'],
  });
  return new Promise((resolver, rejeitar) => {
    processo.stdout.on('data', (d) => { if (String(d).includes('rodando em')) resolver(processo); });
    processo.on('exit', (c) => rejeitar(new Error(`servidor saiu com código ${c}`)));
  });
}

async function api(caminho, { metodo = 'GET', corpo, token } = {}) {
  const r = await fetch(`${API}${caminho}`, {
    method: metodo,
    headers: { ...(corpo ? { 'Content-Type': 'application/json' } : {}), ...(token ? { Authorization: `Bearer ${token}` } : {}) },
    body: corpo ? JSON.stringify(corpo) : undefined,
  });
  return r.json();
}

async function principal() {
  const executavel = NAVEGADORES.find((c) => fs.existsSync(c));
  if (!executavel) throw new Error('Nenhum Edge/Chrome encontrado. Defina CHROME_PATH.');
  if (!fs.existsSync(path.join(PASTA_WEB, 'index.html'))) throw new Error(`Build web não encontrado em ${PASTA_WEB}`);
  fs.mkdirSync(PASTA_CAPTURAS, { recursive: true });
  // Apaga só as capturas antigas (a saída do flutter test fica na mesma pasta).
  for (const f of fs.readdirSync(PASTA_CAPTURAS)) if (f.endsWith('.png')) fs.rmSync(path.join(PASTA_CAPTURAS, f));

  let servidor = await subirServidor();
  const web = express().use(express.static(PASTA_WEB));
  const servidorWeb = await new Promise((r) => { const s = web.listen(0, () => r(s)); });
  const base = `http://localhost:${servidorWeb.address().port}/`;
  const navegador = await puppeteer.launch({ executablePath: executavel, headless: true });
  const pagina = await navegador.newPage();
  await pagina.setViewport({ width: 390, height: 844, deviceScaleFactor: 2, isMobile: true });
  const erros = [];
  pagina.on('pageerror', (e) => erros.push(e.message));

  const textos = () => pagina.evaluate(() => [...document.querySelectorAll('flt-semantics')]
    .map((e) => (e.getAttribute('aria-label') || e.textContent || '').trim()).filter(Boolean));

  async function ligarAcessibilidade() {
    await esperar(1200);
    await pagina.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
    await esperar(800);
  }

  async function abrir() {
    await pagina.goto(base, { waitUntil: 'networkidle0' });
    await pagina.waitForSelector('flutter-view', { timeout: 30000 });
    await ligarAcessibilidade();
  }

  /** Espera aparecer um texto na tela (o app busca dados no servidor). */
  async function aguardar(texto, ms = 10000) {
    const fim = Date.now() + ms;
    while (Date.now() < fim) {
      if ((await textos()).some((t) => t.includes(texto))) return;
      await esperar(250);
    }
    throw new Error(`"${texto}" não apareceu. Na tela: ${(await textos()).slice(0, 30).join(' | ')}`);
  }

  async function clicar(texto, n = 0) {
    const pos = await pagina.evaluate((alvo, indice) => {
      const todos = [...document.querySelectorAll('flt-semantics')].filter((e) => {
        const t = (e.getAttribute('aria-label') || e.textContent || '').trim();
        return t === alvo || t.startsWith(alvo) || t.split('\n').map((l) => l.trim()).includes(alvo);
      });
      const interativos = ['button', 'tab', 'checkbox', 'radio', 'link', 'menuitem'];
      const botoes = todos.filter((c) => interativos.includes(c.getAttribute('role')))
        .filter((c) => !todos.some((o) => o !== c && c.contains(o) && interativos.includes(o.getAttribute('role'))));
      const folhas = todos.filter((c) => !todos.some((o) => o !== c && c.contains(o)));
      const el = (botoes.length ? botoes : folhas)[indice];
      if (!el) return null;
      const r = el.getBoundingClientRect();
      return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
    }, texto, n);
    if (!pos) throw new Error(`não achei "${texto}". Na tela: ${(await textos()).slice(0, 30).join(' | ')}`);
    await pagina.mouse.click(pos.x, pos.y);
    await esperar(900);
  }

  async function digitar(rotulo, valor) {
    const pos = await pagina.evaluate((r) => {
      const el = [...document.querySelectorAll('input,textarea')].find((e) => e.getAttribute('aria-label') === r);
      if (!el) return null;
      const b = el.getBoundingClientRect();
      return { x: b.x + b.width / 2, y: b.y + b.height / 2 };
    }, rotulo);
    if (!pos) throw new Error(`campo "${rotulo}" não encontrado`);
    await pagina.mouse.click(pos.x, pos.y);
    await esperar(300);
    await pagina.keyboard.type(valor, { delay: 15 });
    await esperar(300);
  }

  async function foto(nome) {
    await esperar(600);
    await pagina.screenshot({ path: path.join(PASTA_CAPTURAS, `${nome}.png`) });
    return `capturas/${nome}.png`;
  }

  async function login(telefone, nome) {
    await digitar('Celular (WhatsApp)', telefone);
    await clicar('Receber código');
    await aguardar('o código é');
    const aviso = (await textos()).find((t) => t.includes('o código é'));
    if (nome) await digitar('Seu nome', nome);
    await digitar('Código de 6 dígitos', /(\d{6})/.exec(aviso)[1]);
    await clicar('Entrar');
  }

  try {
    console.log('App Flutter + servidor real:');
    await abrir();
    await aguardar('Escolha a barbearia');
    let img = await foto('01-escolher-barbearia');
    ok('APP-E2E.1', 'conecta ao servidor e lista as barbearias cadastradas no banco (RNF-10)', { evidencia: img });

    await clicar('Barbearia do Cauã');
    await aguardar('Entrar para agendar');
    img = await foto('02-login-cliente');
    ok('APP-E2E.2', 'tela de login da barbearia, com nome e cores vindos do servidor (RF-07, RF-08)', { evidencia: img });

    // ---------------- Cliente
    await login('81988887777', 'Cliente do App');
    await aguardar('Olá, Cliente!');
    await aguardar('Nenhum horário marcado');
    img = await foto('03-cliente-inicio');
    ok('APP-E2E.3', 'cliente novo entra só com celular, nome e código; início com serviços e preços do servidor', { evidencia: img });

    await clicar('Agendar');
    await aguardar('Passo 1 de 2');
    await clicar('Corte + barba');
    await clicar('Cauã');
    // O passo 7 adianta o relógio 22 h e o lembrete sai quando faltam de 2 h a 24 h.
    // Por isso o horário precisa estar entre 24 h e 46 h à frente: amanhã, depois da hora atual;
    // se amanhã não houver (teste rodando à noite), depois de amanhã, de manhã.
    const agora = new Date();
    const minutosAgora = agora.getHours() * 60 + agora.getMinutes();
    let amanha, dd, dia, horario;
    for (const somar of [1, 2]) {
      amanha = new Date(agora);
      amanha.setDate(agora.getDate() + somar);
      dd = String(amanha.getDate()).padStart(2, '0');
      dia = (await textos()).find((t) => new RegExp(`^(seg|ter|qua|qui|sex|sáb|dom)\\s+${dd}$`).test(t));
      if (!dia) continue;
      await clicar(dia);
      await esperar(1500);
      horario = (await textos()).find((t) => {
        if (!/^\d\d:\d\d$/.test(t)) return false;
        const minutos = Number(t.slice(0, 2)) * 60 + Number(t.slice(3));
        const faltam = somar * 24 * 60 + minutos - minutosAgora;
        return faltam > 24 * 60 + 30 && faltam < 46 * 60 - 30;
      });
      if (horario) break;
    }
    assert.ok(horario, 'nenhum horário livre entre 24 h e 46 h à frente');
    await clicar(horario);
    img = await foto('04-cliente-escolher-horario');
    ok('APP-E2E.4', `escolha de serviço, barbeiro, dia (${dia.replace(/\s+/, ' ')}) e horário livre do servidor (RF-01)`, { evidencia: img });

    await clicar('Continuar');
    await aguardar('Passo 2 de 2');
    await foto('05-cliente-confirmar');
    await clicar('Confirmar agendamento');
    await aguardar('Horário marcado!');
    img = await foto('06-cliente-agendado');

    // Confere no banco, pela API, como a equipe veria.
    const pedido = await api('/barbearias/barbearia-do-caua/auth/codigo', { metodo: 'POST', corpo: { telefone: '81900000001', tipo: 'FUNCIONARIO' } });
    const dono = await api('/barbearias/barbearia-do-caua/auth/verificar', {
      metodo: 'POST', corpo: { telefone: '81900000001', tipo: 'FUNCIONARIO', codigo: pedido.codigoDemonstracao },
    });
    const dataISO = `${amanha.getFullYear()}-${String(amanha.getMonth() + 1).padStart(2, '0')}-${dd}`;
    const agenda = await api(`/painel/agenda?data=${dataISO}`, { token: dono.token });
    const gravado = agenda.agendamentos.find((a) => a.cliente.nome === 'Cliente do App');
    assert.ok(gravado, 'agendamento feito no app não está no banco');
    assert.equal(gravado.servico.nome, 'Corte + barba');
    assert.equal(gravado.inicio.slice(11), horario);
    ok('APP-E2E.5', `agendamento confirmado no app está gravado no banco do servidor (${gravado.inicio}, ${gravado.status})`, { evidencia: img });

    await clicar('Meus horários');
    await aguardar('Cancelar');
    img = await foto('07-cliente-meus-horarios');
    ok('APP-E2E.6', '"Meus horários" vem do servidor, com próximos, histórico e cancelar (RF-12)', { evidencia: img });

    // ---------------- Lembrete 24h antes pelo WhatsApp (simulador do app, RF-03)
    await clicar('Perfil');
    await clicar('Simulador de WhatsApp');
    await aguardar('seu código de acesso');
    await clicar('+22 h');
    await aguardar('adiantado 22 h');
    await clicar('Rodar lembretes');
    await aguardar('Lembretes enviados');
    await aguardar('Responda SIM para confirmar');
    await clicar('Responder SIM');
    await aguardar('Horário confirmado!');
    img = await foto('08-whatsapp-lembrete-confirmado');
    await clicar('Horário real'); // volta o relógio (o login da equipe vale 12 h)
    await esperar(800);
    const depois = await api(`/painel/agenda?data=${dataISO}`, { token: dono.token });
    assert.equal(depois.agendamentos.find((a) => a.id === gravado.id).status, 'CONFIRMADO');
    ok('APP-E2E.7', 'simulador de WhatsApp: o lembrete 24h antes chega e a resposta SIM confirma o horário no banco (RF-03)', { evidencia: img });

    // Reabre o app: o login fica guardado no aparelho.
    await abrir();
    await aguardar('Olá, Cliente!');
    await aguardar('PRÓXIMO HORÁRIO');
    img = await foto('09-inicio-com-proximo-horario');
    ok('APP-E2E.8', 'ao reabrir o app, o login continua salvo e o próximo horário aparece no início', { evidencia: img });

    // ---------------- Servidor e conexão: testar a conexão com o servidor na nuvem
    await clicar('Perfil');
    await clicar('Servidor e conexão');
    await aguardar('Conectado ao servidor');
    await clicar('Testar conexão');
    await aguardar('média de 5 pedidos');
    img = await foto('10-servidor-testar-conexao');
    ok('APP-E2E.9', 'servidor e conexão: "Testar conexão" mede o tempo de resposta do servidor real', { evidencia: img });
    await clicar('Back');

    // ---------------- Equipe
    await clicar('Perfil');
    await clicar('Área da equipe');
    await aguardar('Entrar na área da equipe');
    await foto('11-login-equipe');
    await login('81900000001');
    await aguardar('Ricardo Lima · Dono');
    await aguardar('Agenda de');
    img = await foto('12-dono-agenda');
    ok('APP-E2E.10', 'dono entra pelo celular e vê a agenda de todos (RF-09)', { evidencia: img });

    await clicar('Encaixe');
    await aguardar('Para clientes que ligaram');
    await foto('13-dono-encaixe');
    await clicar('Fechamento');
    await aguardar('Fica para a barbearia');
    img = await foto('14-dono-fechamento');
    await clicar('Faltas');
    await aguardar('Meta');
    await foto('15-dono-faltas');
    ok('APP-E2E.11', 'encaixe, fechamento do dia com comissão e faltas calculados pelo servidor (RF-06, RF-10, RF-11)', { evidencia: img });

    await clicar('Aparência');
    await aguardar('COR PRINCIPAL');
    await clicar('Cor #14532d');
    await clicar('Salvar aparência');
    await aguardar('Aparência salva');
    img = await foto('16-dono-aparencia-salva');
    const publico = await api('/barbearias/barbearia-do-caua');
    assert.equal(publico.corPrimaria, '#14532d');
    ok('APP-E2E.12', 'dono troca a cor no app; o servidor grava e o app inteiro muda de cor (RF-07)', { evidencia: img });

    await clicar('Sair');
    await aguardar('Entrar na área da equipe');
    await login('81900000002');
    await aguardar('Cauã Silva · Barbeiro');
    await aguardar('Agenda de');
    const naTela = await textos();
    assert.ok(!naTela.some((t) => t.includes('Faltas')), 'barbeiro não deveria ver a aba de faltas');
    img = await foto('17-barbeiro-agenda-propria');
    ok('APP-E2E.13', 'barbeiro vê só a própria agenda e as próprias abas (RN-14)', { evidencia: img });

    // ---------------- Servidor fora do ar → modo demonstração
    servidor.kill();
    servidor = null;
    await esperar(800);
    await pagina.evaluate(() => localStorage.clear());
    await abrir();
    await aguardar('Não foi possível conectar ao servidor', 20000);
    img = await foto('18-servidor-fora-do-ar');
    await clicar('Usar modo demonstração');
    await aguardar('Modo demonstração');
    img = await foto('19-modo-demonstracao');
    ok('APP-E2E.14', 'sem servidor, o app avisa e funciona no modo demonstração (offline)', { evidencia: img });

    assert.deepEqual(erros, [], `erros de JavaScript: ${erros.join(' | ')}`);
    ok('APP-E2E.15', 'nenhum erro de JavaScript durante todo o roteiro');
    fs.writeFileSync(path.join(PASTA_CAPTURAS, 'e2e-app.json'), `${JSON.stringify({
      quando: new Date().toISOString(), navegador: await navegador.version(), node: process.version, passos,
    }, null, 2)}\n`);
    console.log(`\n${passos.length} verificações passaram.`);
  } finally {
    await navegador.close();
    servidorWeb.close();
    if (servidor) servidor.kill();
  }
}

principal().catch((e) => {
  console.error('\n✘ Falhou:', e.message);
  process.exitCode = 1;
});
