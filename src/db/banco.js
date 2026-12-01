'use strict';

const fs = require('node:fs');
const path = require('node:path');
const { DatabaseSync } = require('node:sqlite');

const CAMINHO_SCHEMA = path.join(__dirname, 'schema.sql');

/**
 * Abre (ou cria) o banco SQLite e aplica o schema.
 * Usa o SQLite que já vem no Node.js 22.13+, sem dependência nativa (RNF-11).
 * @param {string} caminho caminho do arquivo ou ':memory:' (usado nos testes)
 */
function abrirBanco(caminho = ':memory:') {
  if (caminho !== ':memory:') fs.mkdirSync(path.dirname(caminho), { recursive: true });
  const db = new DatabaseSync(caminho);
  db.exec('PRAGMA foreign_keys = ON;');
  if (caminho !== ':memory:') db.exec('PRAGMA journal_mode = WAL;');
  db.exec(fs.readFileSync(CAMINHO_SCHEMA, 'utf8'));
  return db;
}

/**
 * Executa `fn` dentro de uma transação. Se `fn` lançar erro, tudo é desfeito.
 * BEGIN IMMEDIATE reserva a escrita logo no início e impede que dois processos
 * verifiquem o mesmo horário livre ao mesmo tempo (RF-02 / RNF-07).
 */
function criarTransacao(db) {
  let profundidade = 0;
  return function transacao(fn) {
    if (profundidade > 0) return fn();
    profundidade++;
    db.exec('BEGIN IMMEDIATE');
    try {
      const resultado = fn();
      db.exec('COMMIT');
      return resultado;
    } catch (erro) {
      db.exec('ROLLBACK');
      throw erro;
    } finally {
      profundidade--;
    }
  };
}

function bancoVazio(db) {
  return db.prepare('SELECT COUNT(*) AS total FROM barbearia').get().total === 0;
}

module.exports = { abrirBanco, criarTransacao, bancoVazio };
