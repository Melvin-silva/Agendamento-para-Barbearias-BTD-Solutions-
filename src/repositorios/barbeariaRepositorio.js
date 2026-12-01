'use strict';

const mapear = (l) => l && {
  id: l.id,
  nome: l.nome,
  slug: l.slug,
  logoUrl: l.logo_url,
  corPrimaria: l.cor_primaria,
  corSecundaria: l.cor_secundaria,
  abreAs: l.abre_as,
  fechaAs: l.fecha_as,
  intervaloMinutos: l.intervalo_minutos,
};

class BarbeariaRepositorio {
  constructor(db) { this.db = db; }

  inserir({ nome, slug, logoUrl = null, corPrimaria, corSecundaria, abreAs = '09:00', fechaAs = '19:00', intervaloMinutos = 30 }) {
    const r = this.db.prepare(`
      INSERT INTO barbearia (nome, slug, logo_url, cor_primaria, cor_secundaria, abre_as, fecha_as, intervalo_minutos)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?)`).run(nome, slug, logoUrl, corPrimaria, corSecundaria, abreAs, fechaAs, intervaloMinutos);
    return this.buscarPorId(Number(r.lastInsertRowid));
  }

  buscarPorId(id) {
    return mapear(this.db.prepare('SELECT * FROM barbearia WHERE id = ?').get(id));
  }

  buscarPorSlug(slug) {
    return mapear(this.db.prepare('SELECT * FROM barbearia WHERE slug = ?').get(slug));
  }

  listar() {
    return this.db.prepare('SELECT * FROM barbearia ORDER BY nome').all().map(mapear);
  }

  atualizarVisual(id, { logoUrl, corPrimaria, corSecundaria }) {
    this.db.prepare('UPDATE barbearia SET logo_url = ?, cor_primaria = ?, cor_secundaria = ? WHERE id = ?')
      .run(logoUrl, corPrimaria, corSecundaria, id);
    return this.buscarPorId(id);
  }
}

module.exports = { BarbeariaRepositorio };
