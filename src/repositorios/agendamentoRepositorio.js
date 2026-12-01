'use strict';

const { STATUS, STATUS_QUE_OCUPAM_HORARIO } = require('../dominio/statusAgendamento');
const { somarDias } = require('../utils/tempo');

const LISTA_OCUPAM = STATUS_QUE_OCUPAM_HORARIO.map((s) => `'${s}'`).join(', ');

const SELECT_DETALHADO = `
  SELECT a.*,
         c.nome  AS cliente_nome,  c.telefone AS cliente_telefone,
         f.nome  AS barbeiro_nome, f.telefone AS barbeiro_telefone,
         s.nome  AS servico_nome,  s.preco_centavos, s.duracao_minutos,
         b.nome  AS barbearia_nome,
         at.valor_cobrado_centavos, at.valor_comissao_centavos
    FROM agendamento a
    JOIN cliente     c  ON c.id = a.cliente_id
    JOIN funcionario f  ON f.id = a.barbeiro_id
    JOIN servico     s  ON s.id = a.servico_id
    JOIN barbearia   b  ON b.id = a.barbearia_id
    LEFT JOIN atendimento at ON at.agendamento_id = a.id`;

const mapear = (l) => l && {
  id: l.id,
  barbeariaId: l.barbearia_id,
  barbeariaNome: l.barbearia_nome,
  clienteId: l.cliente_id,
  barbeiroId: l.barbeiro_id,
  servicoId: l.servico_id,
  inicio: l.inicio,
  fim: l.fim,
  status: l.status,
  origem: l.origem,
  criadoEm: l.criado_em,
  atualizadoEm: l.atualizado_em,
  cliente: { nome: l.cliente_nome, telefone: l.cliente_telefone },
  barbeiro: { nome: l.barbeiro_nome, telefone: l.barbeiro_telefone },
  servico: { nome: l.servico_nome, precoCentavos: l.preco_centavos, duracaoMinutos: l.duracao_minutos },
  atendimento: l.valor_cobrado_centavos == null ? null : {
    valorCobradoCentavos: l.valor_cobrado_centavos,
    valorComissaoCentavos: l.valor_comissao_centavos,
  },
};

/** Intervalo [início do dia, início do dia seguinte) para filtrar por data. */
const limitesDoDia = (data) => [`${data} 00:00`, `${somarDias(data, 1)} 00:00`];

class AgendamentoRepositorio {
  constructor(db) { this.db = db; }

  inserir({ barbeariaId, clienteId, barbeiroId, servicoId, inicio, fim, status, origem, criadoEm }) {
    const r = this.db.prepare(`
      INSERT INTO agendamento (barbearia_id, cliente_id, barbeiro_id, servico_id, inicio, fim, status, origem, criado_em, atualizado_em)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`)
      .run(barbeariaId, clienteId, barbeiroId, servicoId, inicio, fim, status, origem, criadoEm, criadoEm);
    return Number(r.lastInsertRowid);
  }

  buscarDetalhado(barbeariaId, id) {
    return mapear(this.db.prepare(`${SELECT_DETALHADO} WHERE a.barbearia_id = ? AND a.id = ?`).get(barbeariaId, id));
  }

  /** RN-01: existe outro agendamento ativo do barbeiro que se sobrepõe a [inicio, fim)? */
  existeConflito(barbeiroId, inicio, fim) {
    return !!this.db.prepare(`
      SELECT 1 FROM agendamento
       WHERE barbeiro_id = ? AND status IN (${LISTA_OCUPAM}) AND inicio < ? AND fim > ?
       LIMIT 1`).get(barbeiroId, fim, inicio);
  }

  listarOcupadosNoDia(barbeiroId, data) {
    const [inicioDia, fimDia] = limitesDoDia(data);
    return this.db.prepare(`
      SELECT inicio, fim FROM agendamento
       WHERE barbeiro_id = ? AND status IN (${LISTA_OCUPAM}) AND inicio < ? AND fim > ?`)
      .all(barbeiroId, fimDia, inicioDia);
  }

  /** RF-09: agenda do dia; barbeiroId = null traz todos os barbeiros. */
  listarDoDia(barbeariaId, data, barbeiroId = null) {
    const [inicioDia, fimDia] = limitesDoDia(data);
    return this.db.prepare(`${SELECT_DETALHADO}
       WHERE a.barbearia_id = ? AND a.inicio >= ? AND a.inicio < ? AND (? IS NULL OR a.barbeiro_id = ?)
       ORDER BY a.inicio, f.nome`).all(barbeariaId, inicioDia, fimDia, barbeiroId, barbeiroId).map(mapear);
  }

  listarDoCliente(barbeariaId, clienteId, limite = 20) {
    return this.db.prepare(`${SELECT_DETALHADO}
       WHERE a.barbearia_id = ? AND a.cliente_id = ? ORDER BY a.inicio DESC LIMIT ?`)
      .all(barbeariaId, clienteId, limite).map(mapear);
  }

  /** Muda o status só se ele ainda for o esperado (evita sobrescrever mudança concorrente). */
  atualizarStatus(id, novoStatus, agora, statusEsperado) {
    return this.db.prepare(
      'UPDATE agendamento SET status = ?, atualizado_em = ? WHERE id = ? AND status = ?')
      .run(novoStatus, agora, id, statusEsperado).changes;
  }

  /** RF-03: agendamentos de todas as barbearias que entram na janela do lembrete. */
  listarParaLembrete(depoisDe, ateInclusive) {
    return this.db.prepare(`${SELECT_DETALHADO}
       WHERE a.status = '${STATUS.AGENDADO}' AND a.inicio > ? AND a.inicio <= ? ORDER BY a.inicio`)
      .all(depoisDe, ateInclusive).map(mapear);
  }

  /** RF-04: agendamentos aguardando confirmação que passaram do limite. */
  listarParaLiberacao(ateInclusive) {
    return this.db.prepare(`${SELECT_DETALHADO}
       WHERE a.status = '${STATUS.AGUARDANDO_CONFIRMACAO}' AND a.inicio <= ? ORDER BY a.inicio`)
      .all(ateInclusive).map(mapear);
  }

  proximoAguardandoDoCliente(barbeariaId, clienteId, agora) {
    return mapear(this.db.prepare(`${SELECT_DETALHADO}
       WHERE a.barbearia_id = ? AND a.cliente_id = ? AND a.status = '${STATUS.AGUARDANDO_CONFIRMACAO}' AND a.inicio > ?
       ORDER BY a.inicio LIMIT 1`).get(barbeariaId, clienteId, agora));
  }

  /** RF-10: histórico de faltas por cliente. */
  resumoFaltasPorCliente(barbeariaId) {
    return this.db.prepare(`
      SELECT c.id, c.nome, c.telefone,
             COUNT(a.id)                                           AS total,
             SUM(a.status = '${STATUS.FALTOU}')                    AS faltas,
             SUM(a.status = '${STATUS.CONCLUIDO}')                 AS concluidos,
             MAX(CASE WHEN a.status = '${STATUS.FALTOU}' THEN a.inicio END) AS ultima_falta
        FROM cliente c
        JOIN agendamento a ON a.cliente_id = c.id
       WHERE c.barbearia_id = ?
       GROUP BY c.id
       ORDER BY faltas DESC, c.nome`).all(barbeariaId).map((l) => ({
      clienteId: l.id,
      nome: l.nome,
      telefone: l.telefone,
      totalAgendamentos: l.total,
      faltas: l.faltas,
      atendimentosConcluidos: l.concluidos,
      ultimaFalta: l.ultima_falta,
    }));
  }

  /**
   * Indicador da meta de negócio: faltas / (faltas + comparecimentos) no período.
   * Com `apenasHorarioNobre`, usa a hipótese P-02: sexta 17h–20h e sábado inteiro.
   */
  contarFaltasEComparecimentos(barbeariaId, desde, ate, apenasHorarioNobre = false) {
    const filtroNobre = apenasHorarioNobre
      ? `AND ((strftime('%w', inicio) = '5' AND time(inicio) >= '17:00' AND time(inicio) < '20:00')
              OR strftime('%w', inicio) = '6')`
      : '';
    const l = this.db.prepare(`
      SELECT COALESCE(SUM(status = '${STATUS.FALTOU}'), 0)    AS faltas,
             COALESCE(SUM(status = '${STATUS.CONCLUIDO}'), 0) AS comparecimentos
        FROM agendamento
       WHERE barbearia_id = ? AND inicio >= ? AND inicio < ? ${filtroNobre}`).get(barbeariaId, desde, ate);
    return { faltas: l.faltas, comparecimentos: l.comparecimentos };
  }
}

module.exports = { AgendamentoRepositorio };
