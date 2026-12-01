# 7. Modelo de dados

> DER em Mermaid (o GitHub desenha direto nesta página) e modelo lógico em tabela.
> O modelo físico (SQL) está em [src/db/schema.sql](../src/db/schema.sql). Banco: SQLite.

## 7.1 Diagrama entidade-relacionamento (DER)

```mermaid
erDiagram
    BARBEARIA ||--|{ FUNCIONARIO : emprega
    BARBEARIA ||--|{ SERVICO : oferece
    BARBEARIA ||--o{ CLIENTE : atende
    BARBEARIA ||--o{ AGENDAMENTO : possui
    BARBEARIA ||--o{ CODIGO_ACESSO : emite
    BARBEARIA ||--o{ SESSAO : mantem
    BARBEARIA ||--o{ MENSAGEM_WHATSAPP : registra
    CLIENTE ||--o{ AGENDAMENTO : marca
    FUNCIONARIO ||--o{ AGENDAMENTO : "atende (barbeiro)"
    SERVICO ||--o{ AGENDAMENTO : "e do tipo"
    AGENDAMENTO ||--o| LEMBRETE : tem
    AGENDAMENTO ||--o| ATENDIMENTO : gera

    BARBEARIA {
        INTEGER id PK
        TEXT nome
        TEXT slug UK
        TEXT logo_url
        TEXT cor_primaria
        TEXT cor_secundaria
        TEXT abre_as
        TEXT fecha_as
        INTEGER intervalo_minutos
    }
    FUNCIONARIO {
        INTEGER id PK
        INTEGER barbearia_id FK
        TEXT nome
        TEXT telefone
        TEXT perfil "DONO, BARBEIRO, ATENDENTE"
        REAL percentual_comissao
        INTEGER ativo
    }
    CLIENTE {
        INTEGER id PK
        INTEGER barbearia_id FK
        TEXT nome
        TEXT telefone
        TEXT criado_em
    }
    SERVICO {
        INTEGER id PK
        INTEGER barbearia_id FK
        TEXT nome
        INTEGER preco_centavos
        INTEGER duracao_minutos
        INTEGER ativo
    }
    AGENDAMENTO {
        INTEGER id PK
        INTEGER barbearia_id FK
        INTEGER cliente_id FK
        INTEGER barbeiro_id FK
        INTEGER servico_id FK
        TEXT inicio
        TEXT fim
        TEXT status
        TEXT origem "APP, ENCAIXE"
        TEXT criado_em
        TEXT atualizado_em
    }
    LEMBRETE {
        INTEGER id PK
        INTEGER agendamento_id FK, UK
        TEXT enviado_em
        TEXT respondido_em
        TEXT resposta
    }
    ATENDIMENTO {
        INTEGER id PK
        INTEGER agendamento_id FK, UK
        TEXT concluido_em
        INTEGER valor_cobrado_centavos
        REAL percentual_comissao
        INTEGER valor_comissao_centavos
    }
    CODIGO_ACESSO {
        INTEGER id PK
        INTEGER barbearia_id FK
        TEXT telefone
        TEXT tipo "CLIENTE, FUNCIONARIO"
        TEXT codigo_hash
        TEXT expira_em
        TEXT usado_em
        INTEGER tentativas
        TEXT criado_em
    }
    SESSAO {
        TEXT token_hash PK
        INTEGER barbearia_id FK
        TEXT tipo
        INTEGER usuario_id
        TEXT expira_em
    }
    MENSAGEM_WHATSAPP {
        INTEGER id PK
        INTEGER barbearia_id FK
        TEXT telefone
        TEXT direcao "ENVIADA, RECEBIDA"
        TEXT texto
        TEXT criado_em
    }
```

## 7.2 Modelo lógico

Convenções: datas e horas em texto `AAAA-MM-DD HH:MM` no fuso da barbearia (RD-04); dinheiro em centavos inteiros (RD-03).

| Tabela | Chave primária | Chaves estrangeiras | Únicos e restrições | Requisitos |
| --- | --- | --- | --- | --- |
| `barbearia` | `id` | — | `slug` único; `intervalo_minutos > 0` | RF-07, RNF-10 |
| `funcionario` | `id` | `barbearia_id → barbearia` | (`barbearia_id`, `telefone`) único; `perfil ∈ {DONO, BARBEIRO, ATENDENTE}`; `percentual_comissao` entre 0 e 100 | RF-09, RN-14, RD-05 |
| `cliente` | `id` | `barbearia_id → barbearia` | (`barbearia_id`, `telefone`) único; **só nome e telefone** | RF-08, RD-01 |
| `servico` | `id` | `barbearia_id → barbearia` | `preco_centavos ≥ 0`; `duracao_minutos > 0` | RF-01 |
| `agendamento` | `id` | `barbearia_id`, `cliente_id`, `barbeiro_id → funcionario`, `servico_id` | `status` em 7 valores; `origem ∈ {APP, ENCAIXE}`; `fim > inicio`; **índice único parcial** (`barbeiro_id`, `inicio`) para status ativos | RF-01, RF-02, RN-01 |
| `lembrete` | `id` | `agendamento_id → agendamento` | `agendamento_id` único (no máximo 1 lembrete por agendamento) | RF-03, RN-04 |
| `atendimento` | `id` | `agendamento_id → agendamento` | `agendamento_id` único; valores ≥ 0 | RF-05, RF-06, RN-09 |
| `codigo_acesso` | `id` | `barbearia_id → barbearia` | só o **hash** do código; `tipo ∈ {CLIENTE, FUNCIONARIO}` | RF-08, RN-13, RNF-05 |
| `sessao` | `token_hash` | `barbearia_id → barbearia` | só o **hash** do token | RNF-06 |
| `mensagem_whatsapp` | `id` | `barbearia_id → barbearia` | `direcao ∈ {ENVIADA, RECEBIDA}` | RF-03 (simulador) |

### Índices para desempenho (RNF-01)

| Índice | Colunas | Usado por |
| --- | --- | --- |
| `ux_agendamento_barbeiro_inicio_ativo` | `agendamento(barbeiro_id, inicio)` onde status ativo | Barreira contra duplicidade (RNF-07) e busca de conflito |
| `ix_agendamento_barbearia_inicio` | `agendamento(barbearia_id, inicio)` | Agenda do dia, fechamento |
| `ix_agendamento_status_inicio` | `agendamento(status, inicio)` | Rotina de lembretes e liberação |
| `ix_agendamento_cliente` | `agendamento(cliente_id)` | Meus agendamentos, histórico de faltas |
| `ix_codigo_telefone` | `codigo_acesso(barbearia_id, telefone, criado_em)` | Login e limite de códigos por hora |
| `ix_mensagem_telefone` | `mensagem_whatsapp(barbearia_id, telefone)` | Simulador de WhatsApp (app) |

## 7.3 Do modelo de domínio para o modelo de dados

| Domínio ([03-modelo-dominio](03-modelo-dominio.puml)) | Tabela | Observação |
| --- | --- | --- |
| Barbearia | `barbearia` | — |
| Funcionario (perfil) | `funcionario` | Barbeiro, dono e atendente na mesma tabela, diferenciados por `perfil` |
| Cliente | `cliente` | — |
| Servico | `servico` | — |
| Agendamento | `agendamento` | Os métodos `confirmar()`, `liberar()` etc. viraram transições da máquina de estados em `src/dominio/statusAgendamento.js` |
| Lembrete (composição) | `lembrete` | 1 por agendamento |
| Atendimento | `atendimento` | Guarda o percentual do momento (RN-09) |
| CodigoAcesso | `codigo_acesso` | — |
| — | `sessao`, `mensagem_whatsapp` | Tabelas técnicas (login e simulador) |
