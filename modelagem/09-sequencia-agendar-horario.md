# 9. Diagrama de sequência — Agendar horário (RF-01 e RF-02)

> Mostra o caminho real de um pedido de agendamento pelo código, incluindo a proteção contra dois clientes no mesmo horário.
> Em Mermaid: o GitHub desenha direto nesta página.

```mermaid
sequenceDiagram
    autonumber
    actor C as Cliente
    participant T as App Flutter (Agendar)
    participant R as Rotas (web/rotas.js)
    participant M as autenticar (middleware)
    participant A as AgendaServico
    participant DB as AgendamentoRepositorio / SQLite

    C->>T: escolhe serviço, barbeiro e dia
    T->>R: GET /api/barbearias/:slug/horarios
    R->>A: horariosLivres(barbearia, barbeiroId, servicoId, data)
    A->>DB: listarOcupadosNoDia(barbeiroId, data)
    DB-->>A: intervalos ocupados
    A-->>R: horários livres (RN-01, RN-03)
    R-->>T: 200 ["10:30", "11:00", ...]
    C->>T: escolhe 11:00 e confirma
    T->>R: POST /api/agendamentos {barbeiroId, servicoId, inicio}
    R->>M: Authorization: Bearer token
    M-->>R: sessão do cliente + barbearia da sessão (RNF-03)
    R->>A: agendar(barbearia, clienteId, barbeiroId, servicoId, inicio)
    A->>A: valida horário futuro, expediente e grade (RN-03)
    A->>A: status = AGENDADO ou CONFIRMADO (RN-06)
    A->>DB: BEGIN IMMEDIATE
    A->>DB: existeConflito(barbeiroId, inicio, fim)
    alt horário livre
        DB-->>A: false
        A->>DB: inserir(agendamento)
        A->>DB: COMMIT
        A-->>R: agendamento criado
        R-->>T: 201 Created
        T-->>C: "Horário marcado!"
    else outro cliente reservou antes
        DB-->>A: true
        A->>DB: ROLLBACK
        A-->>R: ErroNegocio 409 HORARIO_OCUPADO
        R-->>T: 409 {erro, mensagem}
        T->>R: GET horários de novo (fluxo E2 do UC-02)
        T-->>C: "Esse horário não está mais disponível"
    end
```

**Por que a transação?** Se dois pedidos para o mesmo horário chegarem juntos, o `BEGIN IMMEDIATE` faz o segundo esperar o primeiro terminar. Então o segundo já encontra o conflito. Como última barreira, o índice único `ux_agendamento_barbeiro_inicio_ativo` recusa a gravação. Testado em CT-02.4 (10 pedidos simultâneos → 1 aceito) e CT-02.5.
