-- Modelo físico do Sistema de Agendamento para Barbearias (SQLite)
-- Documentação do modelo: modelagem/07-modelo-de-dados.md
-- Datas e horas são gravadas no horário local da barbearia, no formato 'AAAA-MM-DD HH:MM' (RD-04).
-- Valores monetários são gravados em centavos inteiros (RD-03).

CREATE TABLE IF NOT EXISTS barbearia (
  id                INTEGER PRIMARY KEY,
  nome              TEXT    NOT NULL,
  slug              TEXT    NOT NULL UNIQUE,
  logo_url          TEXT,
  cor_primaria      TEXT    NOT NULL DEFAULT '#1f2937',
  cor_secundaria    TEXT    NOT NULL DEFAULT '#d97706',
  abre_as           TEXT    NOT NULL DEFAULT '09:00',
  fecha_as          TEXT    NOT NULL DEFAULT '19:00',
  intervalo_minutos INTEGER NOT NULL DEFAULT 30 CHECK (intervalo_minutos > 0)
);

-- Equipe da barbearia. O perfil define o que cada pessoa pode fazer (RN-14).
CREATE TABLE IF NOT EXISTS funcionario (
  id                  INTEGER PRIMARY KEY,
  barbearia_id        INTEGER NOT NULL REFERENCES barbearia(id),
  nome                TEXT    NOT NULL,
  telefone            TEXT    NOT NULL,
  perfil              TEXT    NOT NULL CHECK (perfil IN ('DONO', 'BARBEIRO', 'ATENDENTE')),
  percentual_comissao REAL    CHECK (percentual_comissao BETWEEN 0 AND 100),
  ativo               INTEGER NOT NULL DEFAULT 1,
  UNIQUE (barbearia_id, telefone)
);

-- Somente nome e telefone do cliente (RD-01 / LGPD).
CREATE TABLE IF NOT EXISTS cliente (
  id           INTEGER PRIMARY KEY,
  barbearia_id INTEGER NOT NULL REFERENCES barbearia(id),
  nome         TEXT    NOT NULL,
  telefone     TEXT    NOT NULL,
  criado_em    TEXT    NOT NULL,
  UNIQUE (barbearia_id, telefone)
);

CREATE TABLE IF NOT EXISTS servico (
  id               INTEGER PRIMARY KEY,
  barbearia_id     INTEGER NOT NULL REFERENCES barbearia(id),
  nome             TEXT    NOT NULL,
  preco_centavos   INTEGER NOT NULL CHECK (preco_centavos >= 0),
  duracao_minutos  INTEGER NOT NULL CHECK (duracao_minutos > 0),
  ativo            INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE IF NOT EXISTS agendamento (
  id            INTEGER PRIMARY KEY,
  barbearia_id  INTEGER NOT NULL REFERENCES barbearia(id),
  cliente_id    INTEGER NOT NULL REFERENCES cliente(id),
  barbeiro_id   INTEGER NOT NULL REFERENCES funcionario(id),
  servico_id    INTEGER NOT NULL REFERENCES servico(id),
  inicio        TEXT    NOT NULL,
  fim           TEXT    NOT NULL,
  status        TEXT    NOT NULL CHECK (status IN ('AGENDADO', 'AGUARDANDO_CONFIRMACAO', 'CONFIRMADO',
                                                   'CONCLUIDO', 'FALTOU', 'LIBERADO', 'CANCELADO')),
  origem        TEXT    NOT NULL CHECK (origem IN ('APP', 'ENCAIXE')),
  criado_em     TEXT    NOT NULL,
  atualizado_em TEXT    NOT NULL,
  CHECK (fim > inicio)
);

-- Última barreira contra agendamento duplicado (RF-02 / RN-01): o mesmo barbeiro
-- não pode ter dois agendamentos ativos começando no mesmo horário.
-- A sobreposição parcial de intervalos é verificada na camada de serviço, dentro de transação.
CREATE UNIQUE INDEX IF NOT EXISTS ux_agendamento_barbeiro_inicio_ativo
  ON agendamento (barbeiro_id, inicio)
  WHERE status IN ('AGENDADO', 'AGUARDANDO_CONFIRMACAO', 'CONFIRMADO', 'CONCLUIDO');

CREATE INDEX IF NOT EXISTS ix_agendamento_barbearia_inicio ON agendamento (barbearia_id, inicio);
CREATE INDEX IF NOT EXISTS ix_agendamento_status_inicio    ON agendamento (status, inicio);
CREATE INDEX IF NOT EXISTS ix_agendamento_cliente          ON agendamento (cliente_id);

CREATE TABLE IF NOT EXISTS lembrete (
  id             INTEGER PRIMARY KEY,
  agendamento_id INTEGER NOT NULL UNIQUE REFERENCES agendamento(id),
  enviado_em     TEXT    NOT NULL,
  respondido_em  TEXT,
  resposta       TEXT
);

CREATE TABLE IF NOT EXISTS atendimento (
  id                      INTEGER PRIMARY KEY,
  agendamento_id          INTEGER NOT NULL UNIQUE REFERENCES agendamento(id),
  concluido_em            TEXT    NOT NULL,
  valor_cobrado_centavos  INTEGER NOT NULL CHECK (valor_cobrado_centavos >= 0),
  percentual_comissao     REAL    NOT NULL,
  valor_comissao_centavos INTEGER NOT NULL CHECK (valor_comissao_centavos >= 0)
);

-- Código de uso único para login (RF-08). Só o hash do código é guardado.
CREATE TABLE IF NOT EXISTS codigo_acesso (
  id           INTEGER PRIMARY KEY,
  barbearia_id INTEGER NOT NULL REFERENCES barbearia(id),
  telefone     TEXT    NOT NULL,
  tipo         TEXT    NOT NULL CHECK (tipo IN ('CLIENTE', 'FUNCIONARIO')),
  codigo_hash  TEXT    NOT NULL,
  expira_em    TEXT    NOT NULL,
  usado_em     TEXT,
  tentativas   INTEGER NOT NULL DEFAULT 0,
  criado_em    TEXT    NOT NULL
);
CREATE INDEX IF NOT EXISTS ix_codigo_telefone ON codigo_acesso (barbearia_id, telefone, criado_em);

-- Sessões de login. Só o hash do token é guardado.
CREATE TABLE IF NOT EXISTS sessao (
  token_hash   TEXT    PRIMARY KEY,
  barbearia_id INTEGER NOT NULL REFERENCES barbearia(id),
  tipo         TEXT    NOT NULL CHECK (tipo IN ('CLIENTE', 'FUNCIONARIO')),
  usuario_id   INTEGER NOT NULL,
  expira_em    TEXT    NOT NULL
);

-- Caixa de mensagens do WhatsApp simulado (registro de tudo o que foi enviado e recebido).
CREATE TABLE IF NOT EXISTS mensagem_whatsapp (
  id           INTEGER PRIMARY KEY,
  barbearia_id INTEGER NOT NULL REFERENCES barbearia(id),
  telefone     TEXT    NOT NULL,
  direcao      TEXT    NOT NULL CHECK (direcao IN ('ENVIADA', 'RECEBIDA')),
  texto        TEXT    NOT NULL,
  criado_em    TEXT    NOT NULL
);
CREATE INDEX IF NOT EXISTS ix_mensagem_telefone ON mensagem_whatsapp (barbearia_id, telefone);
