'use strict';

/* Repositórios menores: lembrete, atendimento, código de acesso, sessão e mensagens do WhatsApp. */

const { somarDias } = require('../utils/tempo');

class LembreteRepositorio {
  constructor(db) { this.db = db; }

  inserir(agendamentoId, enviadoEm) {
    this.db.prepare('INSERT INTO lembrete (agendamento_id, enviado_em) VALUES (?, ?)').run(agendamentoId, enviadoEm);
  }

  registrarResposta(agendamentoId, respondidoEm, resposta) {
    this.db.prepare('UPDATE lembrete SET respondido_em = ?, resposta = ? WHERE agendamento_id = ?')
      .run(respondidoEm, resposta, agendamentoId);
  }

  buscarPorAgendamento(agendamentoId) {
    const l = this.db.prepare('SELECT * FROM lembrete WHERE agendamento_id = ?').get(agendamentoId);
    return l && { agendamentoId: l.agendamento_id, enviadoEm: l.enviado_em, respondidoEm: l.respondido_em, resposta: l.resposta };
  }
}

class AtendimentoRepositorio {
  constructor(db) { this.db = db; }

  inserir({ agendamentoId, concluidoEm, valorCobradoCentavos, percentualComissao, valorComissaoCentavos }) {
    this.db.prepare(`
      INSERT INTO atendimento (agendamento_id, concluido_em, valor_cobrado_centavos, percentual_comissao, valor_comissao_centavos)
      VALUES (?, ?, ?, ?, ?)`).run(agendamentoId, concluidoEm, valorCobradoCentavos, percentualComissao, valorComissaoCentavos);
  }

  /** RF-06: atendimentos concluídos no dia, opcionalmente de um barbeiro só. */
  listarDoDia(barbeariaId, data, barbeiroId = null) {
    return this.db.prepare(`
      SELECT a.id AS agendamento_id, a.inicio, a.barbeiro_id, f.nome AS barbeiro_nome,
             c.nome AS cliente_nome, s.nome AS servico_nome,
             at.valor_cobrado_centavos, at.percentual_comissao, at.valor_comissao_centavos
        FROM atendimento at
        JOIN agendamento a ON a.id = at.agendamento_id
        JOIN funcionario f ON f.id = a.barbeiro_id
        JOIN cliente     c ON c.id = a.cliente_id
        JOIN servico     s ON s.id = a.servico_id
       WHERE a.barbearia_id = ? AND a.inicio >= ? AND a.inicio < ? AND (? IS NULL OR a.barbeiro_id = ?)
       ORDER BY f.nome, a.inicio`)
      .all(barbeariaId, `${data} 00:00`, `${somarDias(data, 1)} 00:00`, barbeiroId, barbeiroId)
      .map((l) => ({
        agendamentoId: l.agendamento_id,
        inicio: l.inicio,
        barbeiroId: l.barbeiro_id,
        barbeiroNome: l.barbeiro_nome,
        clienteNome: l.cliente_nome,
        servicoNome: l.servico_nome,
        valorCobradoCentavos: l.valor_cobrado_centavos,
        percentualComissao: l.percentual_comissao,
        valorComissaoCentavos: l.valor_comissao_centavos,
      }));
  }
}

class CodigoAcessoRepositorio {
  constructor(db) { this.db = db; }

  contarDesde(barbeariaId, telefone, desde) {
    return this.db.prepare(
      'SELECT COUNT(*) AS total FROM codigo_acesso WHERE barbearia_id = ? AND telefone = ? AND criado_em >= ?')
      .get(barbeariaId, telefone, desde).total;
  }

  /** Um código novo invalida os anteriores do mesmo telefone (RN-13). */
  invalidarAnteriores(barbeariaId, telefone, agora) {
    this.db.prepare(
      'UPDATE codigo_acesso SET usado_em = ? WHERE barbearia_id = ? AND telefone = ? AND usado_em IS NULL')
      .run(agora, barbeariaId, telefone);
  }

  inserir({ barbeariaId, telefone, tipo, codigoHash, expiraEm, criadoEm }) {
    this.db.prepare(`
      INSERT INTO codigo_acesso (barbearia_id, telefone, tipo, codigo_hash, expira_em, criado_em)
      VALUES (?, ?, ?, ?, ?, ?)`).run(barbeariaId, telefone, tipo, codigoHash, expiraEm, criadoEm);
  }

  buscarVigente(barbeariaId, telefone, tipo) {
    const l = this.db.prepare(`
      SELECT * FROM codigo_acesso
       WHERE barbearia_id = ? AND telefone = ? AND tipo = ? AND usado_em IS NULL
       ORDER BY id DESC LIMIT 1`).get(barbeariaId, telefone, tipo);
    return l && { id: l.id, codigoHash: l.codigo_hash, expiraEm: l.expira_em, tentativas: l.tentativas };
  }

  registrarTentativa(id) {
    this.db.prepare('UPDATE codigo_acesso SET tentativas = tentativas + 1 WHERE id = ?').run(id);
  }

  marcarUsado(id, agora) {
    this.db.prepare('UPDATE codigo_acesso SET usado_em = ? WHERE id = ?').run(agora, id);
  }
}

class SessaoRepositorio {
  constructor(db) { this.db = db; }

  inserir({ tokenHash, barbeariaId, tipo, usuarioId, expiraEm }) {
    this.db.prepare('INSERT INTO sessao (token_hash, barbearia_id, tipo, usuario_id, expira_em) VALUES (?, ?, ?, ?, ?)')
      .run(tokenHash, barbeariaId, tipo, usuarioId, expiraEm);
  }

  buscar(tokenHash) {
    const l = this.db.prepare('SELECT * FROM sessao WHERE token_hash = ?').get(tokenHash);
    return l && { barbeariaId: l.barbearia_id, tipo: l.tipo, usuarioId: l.usuario_id, expiraEm: l.expira_em };
  }

  remover(tokenHash) {
    this.db.prepare('DELETE FROM sessao WHERE token_hash = ?').run(tokenHash);
  }
}

class MensagemRepositorio {
  constructor(db) { this.db = db; }

  inserir({ barbeariaId, telefone, direcao, texto, criadoEm }) {
    this.db.prepare(
      'INSERT INTO mensagem_whatsapp (barbearia_id, telefone, direcao, texto, criado_em) VALUES (?, ?, ?, ?, ?)')
      .run(barbeariaId, telefone, direcao, texto, criadoEm);
  }

  listarConversa(barbeariaId, telefone, limite = 100) {
    return this.db.prepare(`
      SELECT * FROM (
        SELECT * FROM mensagem_whatsapp WHERE barbearia_id = ? AND telefone = ? ORDER BY id DESC LIMIT ?
      ) ORDER BY id`).all(barbeariaId, telefone, limite)
      .map((l) => ({ id: l.id, direcao: l.direcao, texto: l.texto, criadoEm: l.criado_em }));
  }
}

module.exports = {
  LembreteRepositorio, AtendimentoRepositorio, CodigoAcessoRepositorio, SessaoRepositorio, MensagemRepositorio,
};
