'use strict';

/*
 * Teste de mutação manual (métrica de qualidade da própria suíte de testes).
 * Cada "mutante" introduz de propósito um defeito realista no código; em seguida a suíte roda.
 * Se algum teste falhar, o mutante foi "morto" (a suíte detectou o defeito). O arquivo original
 * é sempre restaurado no final.
 *
 * Uso: npm run mutacao   (resultado em testes/evidencias/mutacao.json)
 */

const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');

const RAIZ = path.join(__dirname, '..');

const MUTANTES = [
  {
    id: 'M1', regra: 'RN-01 / RF-02', descricao: 'Verificação de conflito sempre diz "livre"',
    arquivo: 'src/repositorios/agendamentoRepositorio.js', de: 'return !!this.db.prepare(', para: 'return false && !!this.db.prepare(',
  },
  {
    id: 'M2', regra: 'RN-06', descricao: 'Limite de 2h com "<" em vez de "<="',
    arquivo: 'src/servicos/agendaServico.js', de: 'diferencaMinutos(inicio, agora) <= R.LIMITE_CONFIRMACAO_MIN', para: 'diferencaMinutos(inicio, agora) < R.LIMITE_CONFIRMACAO_MIN',
  },
  {
    id: 'M3', regra: 'RN-09', descricao: 'Comissão arredondada para baixo em vez de para o centavo mais próximo',
    arquivo: 'src/utils/dinheiro.js', de: 'return Math.round((valorCentavos * percentual) / 100);', para: 'return Math.floor((valorCentavos * percentual) / 100);',
  },
  {
    id: 'M4', regra: 'RN-14 / RF-09', descricao: 'Barbeiro deixa de ser filtrado para a própria agenda',
    arquivo: 'src/servicos/equipeServico.js', de: '      filtro = funcionario.id;\n', para: '',
  },
  {
    id: 'M5', regra: 'RN-13 / RNF-03', descricao: 'Código de acesso não expira',
    arquivo: 'src/servicos/autenticacaoServico.js', de: 'if (!registro || registro.expiraEm <= agora)', para: 'if (!registro)',
  },
  {
    id: 'M6', regra: 'RN-05 / RNF-08', descricao: 'Liberação também atinge agendamentos sem lembrete (AGENDADO)',
    arquivo: 'src/repositorios/agendamentoRepositorio.js', de: "WHERE a.status = '${STATUS.AGUARDANDO_CONFIRMACAO}' AND a.inicio <= ? ORDER BY a.inicio`)",
    para: "WHERE a.status IN ('${STATUS.AGUARDANDO_CONFIRMACAO}', 'AGENDADO') AND a.inicio <= ? ORDER BY a.inicio`)",
    equivalente: 'A gravação só muda o status se ele ainda for AGUARDANDO_CONFIRMACAO (atualizarStatus com status esperado), '
      + 'então o defeito na consulta não tem efeito: é um mutante equivalente, não uma falha dos testes.',
  },
  {
    id: 'M7', regra: 'RN-05 / RF-04', descricao: 'Libera o horário quando faltam 24h, e não 2h',
    arquivo: 'src/servicos/lembreteServico.js',
    de: 'listarParaLiberacao(somarMinutos(agora, R.LIMITE_CONFIRMACAO_MIN))', para: 'listarParaLiberacao(somarMinutos(agora, R.ANTECEDENCIA_LEMBRETE_MIN))',
  },
];

const jest = require.resolve('jest/bin/jest');
const resultados = [];

for (const m of MUTANTES) {
  const caminho = path.join(RAIZ, m.arquivo);
  const original = fs.readFileSync(caminho, 'utf8');
  if (!original.includes(m.de)) throw new Error(`${m.id}: trecho não encontrado em ${m.arquivo}`);
  try {
    fs.writeFileSync(caminho, original.replace(m.de, m.para));
    const r = spawnSync(process.execPath, [jest, '--silent'], { cwd: RAIZ, encoding: 'utf8', env: { ...process.env, FORCE_COLOR: '0' } });
    const falhas = Number((/Tests:\s+(\d+) failed/.exec(r.stderr) || [])[1] || 0);
    const morto = falhas > 0;
    const resultado = morto ? 'morto' : (m.equivalente ? 'equivalente' : 'SOBREVIVEU');
    resultados.push({
      id: m.id, regra: m.regra, descricao: m.descricao, arquivo: m.arquivo, testesQueFalharam: falhas, resultado,
      ...(m.equivalente && !morto ? { observacao: m.equivalente } : {}),
    });
    console.log(`${m.id} ${resultado.padEnd(11)} (${falhas} teste(s) falharam) — ${m.descricao}`);
  } finally {
    fs.writeFileSync(caminho, original);
  }
}

// Escore de mutação = mortos / (total − equivalentes)
const mortos = resultados.filter((r) => r.resultado === 'morto').length;
const equivalentes = resultados.filter((r) => r.resultado === 'equivalente').length;
const validos = resultados.length - equivalentes;
const escore = Math.round((mortos / validos) * 1000) / 10;
fs.writeFileSync(path.join(__dirname, 'evidencias', 'mutacao.json'), `${JSON.stringify({
  data: new Date().toISOString(), mutantes: resultados.length, equivalentes, mortos, escorePercentual: escore, resultados,
}, null, 2)}\n`);
console.log(`\nEscore de mutação: ${mortos}/${validos} = ${escore}% (${equivalentes} equivalente(s) fora da conta)`);
