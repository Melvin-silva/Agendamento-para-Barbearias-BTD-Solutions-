'use strict';

const mapear = (l) => l && {
  id: l.id,
  barbeariaId: l.barbearia_id,
  nome: l.nome,
  precoCentavos: l.preco_centavos,
  duracaoMinutos: l.duracao_minutos,
  ativo: l.ativo === 1,
};

class ServicoRepositorio {
  constructor(db) { this.db = db; }

  inserir({ barbeariaId, nome, precoCentavos, duracaoMinutos }) {
    const r = this.db.prepare(
      'INSERT INTO servico (barbearia_id, nome, preco_centavos, duracao_minutos) VALUES (?, ?, ?, ?)')
      .run(barbeariaId, nome, precoCentavos, duracaoMinutos);
    return this.buscarPorId(barbeariaId, Number(r.lastInsertRowid));
  }

  buscarPorId(barbeariaId, id) {
    return mapear(this.db.prepare('SELECT * FROM servico WHERE barbearia_id = ? AND id = ?').get(barbeariaId, id));
  }

  listarAtivos(barbeariaId) {
    return this.db.prepare('SELECT * FROM servico WHERE barbearia_id = ? AND ativo = 1 ORDER BY preco_centavos, nome')
      .all(barbeariaId).map(mapear);
  }
}

module.exports = { ServicoRepositorio };
