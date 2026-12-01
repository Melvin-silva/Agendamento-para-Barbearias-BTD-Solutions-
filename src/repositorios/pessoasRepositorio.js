'use strict';

/* Repositórios de funcionários (equipe) e clientes. Toda busca exige o id da barbearia (RNF-03). */

const mapearFuncionario = (l) => l && {
  id: l.id,
  barbeariaId: l.barbearia_id,
  nome: l.nome,
  telefone: l.telefone,
  perfil: l.perfil,
  percentualComissao: l.percentual_comissao,
  ativo: l.ativo === 1,
};

const mapearCliente = (l) => l && {
  id: l.id,
  barbeariaId: l.barbearia_id,
  nome: l.nome,
  telefone: l.telefone,
  criadoEm: l.criado_em,
};

class FuncionarioRepositorio {
  constructor(db) { this.db = db; }

  inserir({ barbeariaId, nome, telefone, perfil, percentualComissao = null }) {
    const r = this.db.prepare(`
      INSERT INTO funcionario (barbearia_id, nome, telefone, perfil, percentual_comissao)
      VALUES (?, ?, ?, ?, ?)`).run(barbeariaId, nome, telefone, perfil, percentualComissao);
    return this.buscarPorId(barbeariaId, Number(r.lastInsertRowid));
  }

  buscarPorId(barbeariaId, id) {
    return mapearFuncionario(this.db.prepare(
      'SELECT * FROM funcionario WHERE barbearia_id = ? AND id = ?').get(barbeariaId, id));
  }

  buscarAtivoPorTelefone(barbeariaId, telefone) {
    return mapearFuncionario(this.db.prepare(
      'SELECT * FROM funcionario WHERE barbearia_id = ? AND telefone = ? AND ativo = 1').get(barbeariaId, telefone));
  }

  listarBarbeiros(barbeariaId) {
    return this.db.prepare(`
      SELECT * FROM funcionario WHERE barbearia_id = ? AND perfil = 'BARBEIRO' AND ativo = 1 ORDER BY nome`)
      .all(barbeariaId).map(mapearFuncionario);
  }

  listarTodos(barbeariaId) {
    return this.db.prepare('SELECT * FROM funcionario WHERE barbearia_id = ? AND ativo = 1 ORDER BY perfil, nome')
      .all(barbeariaId).map(mapearFuncionario);
  }
}

class ClienteRepositorio {
  constructor(db) { this.db = db; }

  inserir({ barbeariaId, nome, telefone, criadoEm }) {
    const r = this.db.prepare('INSERT INTO cliente (barbearia_id, nome, telefone, criado_em) VALUES (?, ?, ?, ?)')
      .run(barbeariaId, nome, telefone, criadoEm);
    return this.buscarPorId(barbeariaId, Number(r.lastInsertRowid));
  }

  buscarPorId(barbeariaId, id) {
    return mapearCliente(this.db.prepare(
      'SELECT * FROM cliente WHERE barbearia_id = ? AND id = ?').get(barbeariaId, id));
  }

  buscarPorTelefone(barbeariaId, telefone) {
    return mapearCliente(this.db.prepare(
      'SELECT * FROM cliente WHERE barbearia_id = ? AND telefone = ?').get(barbeariaId, telefone));
  }

  listarTodos(barbeariaId) {
    return this.db.prepare('SELECT * FROM cliente WHERE barbearia_id = ? ORDER BY nome').all(barbeariaId).map(mapearCliente);
  }
}

module.exports = { FuncionarioRepositorio, ClienteRepositorio };
