# Descrição dos casos de uso

> UC-02 veio da 2ª entrega e foi atualizado para o comportamento implementado (v2). UC-07 e UC-09 foram descritos nesta entrega.
> Regras de negócio (RN) citadas: [docs/04-regras-de-negocio.md](../docs/04-regras-de-negocio.md).

## UC-02 — Agendar horário

| Campo | Conteúdo |
| --- | --- |
| **Requisitos** | RF-01, RF-02, RF-08, RNF-04, RD-01 |
| **Ator principal** | Cliente |
| **Atores secundários** | — (o atendente executa um fluxo parecido em "UC-07 Fazer encaixe") |
| **Prioridade** | Must Have (US-01 e US-02) |
| **Implementação** | App: aba **Agendar** ([agendar_aba.dart](../app_flutter/lib/telas/cliente/agendar_aba.dart)) · `AgendaServico.agendar()` |
| **Diagramas** | [Atividades](06-diagrama-de-atividades.md#61-uc-02--agendar-horário) · [Sequência](09-sequencia-agendar-horario.md) |

### Pré-condições
1. O cliente tem acesso ao sistema pelo celular.
2. A barbearia tem ao menos um barbeiro e um serviço cadastrados.

### Pós-condições
- **Sucesso:** o agendamento é registrado como AGENDADO, ou como CONFIRMADO se faltarem 2h ou menos (RN-06). O horário deixa de estar disponível para aquele barbeiro.
- **Falha:** nenhum agendamento é criado e a agenda continua igual.

### Fluxo principal
1. O cliente informa o telefone. **(Tela 1 de 3)**
2. O sistema envia pelo WhatsApp um código de uso único, válido por 5 minutos.
3. O cliente informa o código (e o nome, se for o primeiro acesso) e o sistema o autentica, sem CPF.
4. O sistema exibe os serviços; o cliente escolhe um (ex.: "Corte + barba"). **(Tela 2 de 3)**
5. O sistema exibe os barbeiros; o cliente escolhe um (ex.: Cauã).
6. O sistema exibe os horários livres do barbeiro no dia escolhido; o cliente escolhe um (ex.: 02/12/2026 às 15h00).
7. O cliente revisa o resumo e confirma. **(Tela 3 de 3)**
8. O sistema verifica de novo, dentro de uma transação, que o horário continua livre (UC-03).
9. O sistema registra o agendamento, bloqueia o horário e exibe a confirmação.

### Fluxos alternativos
- **A1 — Cliente já autenticado (passo 1):** o sistema pula os passos 1 a 3.
- **A2 — Cliente volta uma tela (passos 4 a 7):** o sistema mantém as escolhas já feitas.
- **A3 — Cliente desiste (passo 7):** nenhum agendamento é criado.

### Fluxos de exceção
- **E1 — Código inválido ou expirado (passo 3):** o sistema informa o erro e oferece pedir outro código. Após 5 erros, o código é bloqueado (RN-13).
- **E2 — Horário ocupado (passo 8):** outro cliente reservou antes. O sistema informa que o horário não está disponível e volta ao passo 6 com a lista atualizada (RF-02).
- **E3 — Nenhum horário livre (passo 6):** o sistema informa e sugere outro barbeiro ou outro dia.
- **E4 — Falha de comunicação (passo 9):** o sistema não cria o agendamento e pede para tentar de novo.
- **E5 — Horário fora da janela (passo 8):** horário passado, fora do expediente ou a mais de 60 dias. O sistema recusa e explica o motivo (RN-03).

### Regras de negócio
- RN-01: um barbeiro não pode ter dois agendamentos que se sobreponham.
- RN-02: só são coletados nome e telefone do cliente (RD-01).
- RN-03: só horários futuros, dentro do expediente, na grade de 30 min e até 60 dias à frente.
- RN-06: com 2h ou menos de antecedência, o agendamento já nasce confirmado.
- RNF-04: o fluxo deve caber em no máximo 3 telas e 60 segundos.

---

## UC-07 — Fazer encaixe

| Campo | Conteúdo |
| --- | --- |
| **Requisitos** | RF-11, RF-02 |
| **Ator principal** | Atendente (o dono também pode) |
| **Implementação** | App (equipe): aba **Encaixe** ([abas.dart](../app_flutter/lib/telas/equipe/abas.dart)) · `AgendaServico.encaixar()` |

**Pré-condição:** o atendente está autenticado na área da equipe.
**Pós-condição de sucesso:** agendamento CONFIRMADO com origem ENCAIXE; cliente cadastrado se ainda não existia.

### Fluxo principal
1. O atendente informa o celular do cliente e, se for a primeira vez, o nome.
2. Escolhe barbeiro, serviço, dia e hora (qualquer minuto dentro do expediente).
3. O sistema verifica o conflito de horário (UC-03).
4. O sistema cria o agendamento já confirmado e mostra a confirmação.

### Fluxos de exceção
- **E1 — Horário ocupado:** o sistema recusa e informa o conflito.
- **E2 — Cliente novo sem nome:** o sistema pede o nome.
- **E3 — Perfil sem permissão (barbeiro):** o sistema recusa.

---

## UC-09 — Registrar atendimento

| Campo | Conteúdo |
| --- | --- |
| **Requisitos** | RF-05, RF-06 |
| **Ator principal** | Barbeiro (o dono também pode) |
| **Implementação** | Botão **Atendido** na aba Agenda · `EquipeServico.registrarAtendimento()` |

**Pré-condição:** o horário do agendamento já começou e ele está AGENDADO ou CONFIRMADO.
**Pós-condição de sucesso:** agendamento CONCLUIDO, atendimento gravado com valor, percentual e comissão.

### Fluxo principal
1. O barbeiro abre a agenda do dia (vê só a própria — RF-09).
2. Clica em **Atendido** no horário do cliente.
3. O sistema sugere o preço do serviço; o barbeiro confirma ou informa outro valor.
4. O sistema calcula a comissão com o percentual atual do barbeiro (RN-09), grava o atendimento e marca o agendamento como concluído.

### Fluxos de exceção
- **E1 — Horário ainda não começou:** o sistema recusa (RN-11).
- **E2 — Agendamento de outro barbeiro:** o sistema recusa (RN-14).
- **E3 — Já concluído, cancelado ou liberado:** o sistema recusa (máquina de estados).
