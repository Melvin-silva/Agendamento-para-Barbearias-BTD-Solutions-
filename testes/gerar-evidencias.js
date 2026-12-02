'use strict';

/*
 * Roda a suíte automatizada com cobertura e grava as evidências em testes/evidencias:
 *   execucao-testes.txt   saída completa do Jest (lista de cada teste)
 *   relatorio-testes.md   relatório legível no GitHub, teste por teste
 *   cobertura.txt         tabela de cobertura por arquivo
 *   cobertura-resumo.json números de cobertura (usados em docs de métricas)
 *   desempenho.json       medições do RNF-01
 *
 * Uso: npm run evidencias
 */

const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawnSync } = require('node:child_process');

const RAIZ = path.join(__dirname, '..');
const PASTA = path.join(__dirname, 'evidencias');
const semCores = (texto) => texto.replace(/\u001b\[[0-9;]*m/g, '');

fs.mkdirSync(PASTA, { recursive: true });
const arquivoJson = path.join(os.tmpdir(), `jest-resultado-${process.pid}.json`);
const jest = require.resolve('jest/bin/jest');
const execucao = spawnSync(process.execPath, [
  jest, '--coverage', '--verbose', '--reporters=default', `--reporters=${path.join(__dirname, 'apoio', 'reporterJson.js')}`,
], {
  cwd: RAIZ,
  env: { ...process.env, PASTA_EVIDENCIAS: PASTA, JEST_RESULTADO_JSON: arquivoJson, FORCE_COLOR: '0' },
  encoding: 'utf8',
});

const quando = new Date().toLocaleString('pt-BR', { timeZone: 'America/Recife' });
const ambiente = `Node ${process.version} · ${os.type()} ${os.release()} (${process.arch})`;
const cabecalho = `Execução: ${quando} (horário de Recife)\nAmbiente: ${ambiente}\nComando: npm run evidencias\n\n`;

fs.writeFileSync(path.join(PASTA, 'execucao-testes.txt'), cabecalho + semCores(execucao.stderr));
const saidaPadrao = semCores(execucao.stdout);
const tabelaCobertura = saidaPadrao.slice(Math.max(0, saidaPadrao.search(/^-{5,}\|/m))).trim();
fs.writeFileSync(path.join(PASTA, 'cobertura.txt'), `${cabecalho}${tabelaCobertura}\n`);
fs.copyFileSync(path.join(RAIZ, 'coverage', 'coverage-summary.json'), path.join(PASTA, 'cobertura-resumo.json'));

const resultado = JSON.parse(fs.readFileSync(arquivoJson, 'utf8'));
fs.rmSync(arquivoJson, { force: true });
const cobertura = JSON.parse(fs.readFileSync(path.join(PASTA, 'cobertura-resumo.json'), 'utf8')).total;
const duracaoTotal = resultado.testResults.reduce((s, r) => s + (r.endTime - r.startTime), 0) / 1000;

const linhas = [
  '# Relatório de execução dos testes automatizados',
  '',
  `- **Execução:** ${quando} (horário de Recife)`,
  `- **Ambiente:** ${ambiente}`,
  '- **Comando:** `npm run evidencias`',
  '',
  '| Indicador | Resultado |',
  '| --- | --- |',
  `| Arquivos de teste | ${resultado.numPassedTestSuites} de ${resultado.numTotalTestSuites} passaram |`,
  `| Casos de teste | **${resultado.numPassedTests} de ${resultado.numTotalTests} passaram** (${resultado.numFailedTests} falharam) |`,
  `| Tempo somado dos arquivos (rodam em paralelo) | ${duracaoTotal.toFixed(1)} s |`,
  `| Cobertura de linhas | ${cobertura.lines.pct}% |`,
  `| Cobertura de desvios (branches) | ${cobertura.branches.pct}% |`,
  `| Cobertura de funções | ${cobertura.functions.pct}% |`,
  '',
];

for (const arquivo of [...resultado.testResults].sort((a, b) => a.name.localeCompare(b.name))) {
  const relativo = path.relative(RAIZ, arquivo.name).split(path.sep).join('/');
  const aprovados = arquivo.assertionResults.filter((t) => t.status === 'passed').length;
  linhas.push(`## \`${relativo}\``, '', `${aprovados} de ${arquivo.assertionResults.length} passaram.`, '');
  linhas.push('| Resultado | Caso de teste | Tempo |', '| --- | --- | --- |');
  for (const teste of arquivo.assertionResults) {
    const icone = teste.status === 'passed' ? '✅' : '❌';
    const nome = [...teste.ancestorTitles, teste.title].join(' › ').replace(/\|/g, '\\|');
    linhas.push(`| ${icone} | ${nome} | ${teste.duration ?? 0} ms |`);
  }
  linhas.push('');
}

fs.writeFileSync(path.join(PASTA, 'relatorio-testes.md'), `${linhas.join('\n')}\n`);
console.log(`${resultado.numPassedTests}/${resultado.numTotalTests} testes passaram. Cobertura de linhas: ${cobertura.lines.pct}%.`);
console.log(`Evidências gravadas em ${path.relative(RAIZ, PASTA)}`);
process.exitCode = execucao.status;
