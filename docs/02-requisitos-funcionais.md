# 2. Requisitos funcionais

> Versão 2.0. RF-01 a RF-10 vêm da [1ª entrega](requisitos-v1-entrega1.docx). RF-11 a RF-13 foram identificados na modelagem (2ª entrega) e incluídos nesta versão.
> **Prioridade** segue MoSCoW (Must, Should, Could, Won't). **Status**: todos estão implementados e cobertos por testes automatizados. Os resultados estão em [testes/evidencias](../testes/evidencias/relatorio-testes.md).

## Resumo

| ID | O sistema deve… | Prioridade | História | Status |
| --- | --- | --- | --- | --- |
| [RF-01](#rf-01) | Permitir que o cliente marque horário pelo celular, escolhendo serviço, barbeiro e horário livre | Must | US-01 | ✅ Implementado e testado |
| [RF-02](#rf-02) | Impedir que dois clientes sejam marcados no mesmo horário com o mesmo barbeiro | Must | US-02 | ✅ Implementado e testado |
| [RF-03](#rf-03) | Enviar ao cliente um lembrete 24h antes e registrar a confirmação | Must | US-03a | ✅ Implementado e testado |
| [RF-04](#rf-04) | Liberar automaticamente o horário não confirmado até 2h antes | Must | US-03b | ✅ Implementado e testado |
| [RF-05](#rf-05) | Registrar cada atendimento concluído pelo barbeiro | Could | US-04 | ✅ Implementado e testado |
| [RF-06](#rf-06) | Exibir o fechamento do dia por barbeiro, com o valor da comissão | Should | US-05 | ✅ Implementado e testado |
| [RF-07](#rf-07) | Permitir que o dono configure logo e cores da barbearia nas telas do cliente | Could | US-06 | ✅ Implementado e testado |
| [RF-08](#rf-08) | Autenticar o cliente por telefone e código de uso único, sem exigir CPF | Must | US-07 | ✅ Implementado e testado |
| [RF-09](#rf-09) | Exibir a cada barbeiro apenas a própria agenda (o dono vê todas) | Could | US-08 | ✅ Implementado e testado |
| [RF-10](#rf-10) | Exibir ao dono o histórico de faltas de cada cliente, sem bloqueio automático | Should | US-09 | ✅ Implementado e testado |
| [RF-11](#rf-11) | Permitir que o atendente (ou o dono) faça encaixe de clientes na agenda | Should | US-10 | ✅ Implementado e testado |
| [RF-12](#rf-12) | Permitir que o cliente cancele o próprio agendamento antes do horário | Should | US-11 | ✅ Implementado e testado |
| [RF-13](#rf-13) | Permitir que a equipe registre a falta do cliente depois do horário | Should | US-12 | ✅ Implementado e testado |

---

<a id="rf-01"></a>
## RF-01 — Agendar horário pelo celular

| Campo | Conteúdo |
| --- | --- |
| **Descrição** | O sistema deve permitir que o cliente marque horário pelo celular, escolhendo serviço, barbeiro, dia e um horário livre. |
| **Prioridade** | Must Have |
| **Origem** | Entrevista (pergunta 3) · SH-03, SH-01 |
| **História / caso de uso** | US-01 · [UC-02 Agendar horário](../modelagem/02-descricao-caso-de-uso.md) |
| **Regras** | [RN-01](04-regras-de-negocio.md#rn-01), [RN-03](04-regras-de-negocio.md#rn-03), [RN-06](04-regras-de-negocio.md#rn-06) |
| **Implementação** | `AgendaServico.horariosLivres()` e `AgendaServico.agendar()` em [src/servicos/agendaServico.js](../src/servicos/agendaServico.js) · app: aba **Agendar** ([agendar_aba.dart](../app_flutter/lib/telas/cliente/agendar_aba.dart)) |
| **Testes** | CT-01.1 a CT-01.9, APP-E2E.3 a APP-E2E.5 |

**Critérios de aceitação**

```gherkin
Funcionalidade: Agendamento de horário

  Cenário: Cliente agenda um horário disponível
    Dado que o cliente Marcos está autenticado no sistema
    E existe um horário livre às 15h00 do dia 02/12/2026 para o barbeiro Cauã
    Quando o cliente selecionar o serviço "Corte + barba"
    E selecionar o barbeiro Cauã
    E selecionar o horário das 15h00 do dia 02/12/2026
    E confirmar o agendamento
    Então o sistema deve registrar o agendamento para o cliente Marcos
    E o horário das 15h00 do dia 02/12/2026 com Cauã deve deixar de estar disponível

  Cenário: Cliente tenta escolher horário já ocupado
    Dado que o horário das 15h00 do dia 02/12/2026 com o barbeiro Cauã já está ocupado
    Quando o cliente tentar confirmar o agendamento nesse mesmo horário
    Então o sistema deve impedir o agendamento
    E deve informar que o horário não está disponível

  Cenário: Cliente tenta marcar fora do expediente ou no passado
    Dado que a barbearia atende das 09h00 às 19h00
    Quando o cliente tentar marcar "Corte + barba" (60 min) às 18h30
    Então o sistema deve recusar informando o horário de funcionamento
```

---

<a id="rf-02"></a>
## RF-02 — Impedir conflito de horário

| Campo | Conteúdo |
| --- | --- |
| **Descrição** | O sistema deve impedir que dois clientes sejam marcados no mesmo horário, ou em horários que se sobreponham, com o mesmo barbeiro. Isso vale mesmo que os pedidos cheguem ao mesmo tempo. |
| **Prioridade** | Must Have (antecipado por risco: já causou perda real de cliente) |
| **Origem** | Entrevista (pergunta 2) · SH-01, SH-02 |
| **História / caso de uso** | US-02 · UC-03 Verificar conflito de horário (incluído por UC-02 e UC-07) |
| **Regras** | [RN-01](04-regras-de-negocio.md#rn-01) |
| **Implementação** | `AgendamentoRepositorio.existeConflito()` + transação em `AgendaServico.agendar()` + índice único `ux_agendamento_barbeiro_inicio_ativo` em [src/db/schema.sql](../src/db/schema.sql) |
| **Testes** | CT-02.1 a CT-02.6, CT-11.3, APP-E2E.4 |

**Critérios de aceitação**

```gherkin
Funcionalidade: Controle de conflito de agenda

  Cenário: Agendamento para horário disponível
    Dado que o barbeiro Cauã possui o horário das 10h00 do dia 02/12/2026 livre
    Quando o cliente Marcos realizar um agendamento nesse horário
    Então o sistema deve registrar o agendamento
    E o horário das 10h00 do dia 02/12/2026 com Cauã deve deixar de estar disponível

  Cenário: Dois clientes tentam marcar o mesmo horário
    Dado que já existe um agendamento de Marcos às 10h00 do dia 02/12/2026 com o barbeiro Cauã
    Quando o cliente Paulo tentar agendar o mesmo horário com o mesmo barbeiro
    Então o sistema deve impedir o segundo agendamento
    E deve informar que o horário está ocupado

  Cenário: Sobreposição parcial
    Dado que Marcos marcou "Corte + barba" das 10h30 às 11h30 com Cauã
    Quando Paulo tentar marcar "Corte" às 11h00 com Cauã
    Então o sistema deve impedir o agendamento

  Cenário: Pedidos simultâneos
    Dado que 10 clientes pedem o horário das 14h00 com Cauã ao mesmo tempo
    Então exatamente 1 pedido deve ser aceito e os outros 9 recusados
```

---

<a id="rf-03"></a>
## RF-03 — Lembrete de 24h com confirmação

| Campo | Conteúdo |
| --- | --- |
| **Descrição** | O sistema deve enviar ao cliente, pelo WhatsApp, um lembrete quando faltarem 24h para o horário e registrar a resposta. Responder SIM confirma; responder NÃO cancela. |
| **Prioridade** | Must Have |
| **Origem** | Entrevista (pergunta 7) + Observação · SH-01, SH-03 |
| **História / caso de uso** | US-03a · UC-05 Enviar lembrete 24h, UC-04 Confirmar presença · [Diagrama de sequência 04](../modelagem/04-sequencia-lembrete-whatsapp.puml) |
| **Regras** | [RN-04](04-regras-de-negocio.md#rn-04), [RN-07](04-regras-de-negocio.md#rn-07) |
| **Implementação** | `LembreteServico.enviarLembretes()` e `processarResposta()` em [src/servicos/lembreteServico.js](../src/servicos/lembreteServico.js) · tarefa programada [src/jobs/agendador.js](../src/jobs/agendador.js) · webhook `POST /api/webhooks/whatsapp` |
| **Testes** | CT-03.1 a CT-03.9, APP-E2E.7, CT-SIS.1 |

**Critérios de aceitação**

```gherkin
Funcionalidade: Lembrete de atendimento

  Cenário: Envio e confirmação do lembrete
    Dado que o cliente Marcos tem um agendamento para as 15h00 do dia 02/12/2026
    E faltam exatamente 24 horas para o horário
    Quando chegar o momento do lembrete
    Então o sistema deve enviar um aviso por WhatsApp ao número cadastrado de Marcos
    E o agendamento deve ficar "aguardando confirmação"
    Quando Marcos responder "SIM"
    Então o sistema deve registrar a confirmação e a hora da resposta

  Cenário: Cliente responde NÃO
    Dado que Marcos recebeu o lembrete
    Quando Marcos responder "NÃO"
    Então o agendamento deve ser cancelado e o horário volta a ficar livre

  Cenário: Lembrete não é repetido
    Dado que o lembrete de Marcos já foi enviado
    Quando a rotina de lembretes rodar novamente
    Então nenhuma nova mensagem deve ser enviada a Marcos
```

---

<a id="rf-04"></a>
## RF-04 — Liberar horário não confirmado

| Campo | Conteúdo |
| --- | --- |
| **Descrição** | O sistema deve liberar automaticamente para outro cliente o horário que continua sem confirmação quando faltarem 2h, e avisar o barbeiro. |
| **Prioridade** | Must Have (substitui o CPF/sinal da negociação) |
| **Origem** | Entrevista (pergunta 7) + negociação (seção 1.4) · SH-01, SH-03 |
| **História / caso de uso** | US-03b · UC-06 Liberar horário não confirmado |
| **Regras** | [RN-05](04-regras-de-negocio.md#rn-05) |
| **Implementação** | `LembreteServico.liberarNaoConfirmados()` em [src/servicos/lembreteServico.js](../src/servicos/lembreteServico.js) |
| **Testes** | CT-04.1 a CT-04.3, CT-RNF08.2, CT-RNF08.3, CT-SIS.1 |

**Critérios de aceitação**

```gherkin
Funcionalidade: Liberação de horário

  Cenário: Cliente não confirma o horário
    Dado que Marcos recebeu o lembrete das 15h00 do dia 02/12/2026 e não confirmou
    Quando faltarem 2 horas para o horário (13h00 do dia 02/12/2026)
    Então o sistema deve liberar o horário das 15h00 para outro cliente
    E deve notificar o barbeiro Cauã sobre a liberação

  Cenário: Horário confirmado não é liberado
    Dado que Marcos respondeu SIM ao lembrete
    Quando faltarem 2 horas para o horário
    Então o agendamento deve continuar confirmado
```

---

<a id="rf-05"></a>
## RF-05 — Registrar atendimento concluído

| Campo | Conteúdo |
| --- | --- |
| **Descrição** | O sistema deve permitir que o barbeiro (ou o dono) registre o atendimento concluído, com o valor cobrado, e calcule a comissão. |
| **Prioridade** | Could Have |
| **Origem** | Entrevista (perguntas 4 e 6) · SH-01, SH-02 |
| **História / caso de uso** | US-04 · UC-09 Registrar atendimento |
| **Regras** | [RN-09](04-regras-de-negocio.md#rn-09), [RN-11](04-regras-de-negocio.md#rn-11), [RN-14](04-regras-de-negocio.md#rn-14) |
| **Implementação** | `EquipeServico.registrarAtendimento()` em [src/servicos/equipeServico.js](../src/servicos/equipeServico.js) · botão **Atendido** na aba Agenda |
| **Testes** | CT-05.1 a CT-05.5, APP-N08 |

**Critérios de aceitação**

```gherkin
Funcionalidade: Registro de atendimento

  Cenário: Barbeiro registra o atendimento
    Dado que Marcos tinha "Corte" (R$ 35,00) às 11h00 com Cauã, que recebe 40% de comissão
    E já passou das 11h00
    Quando Cauã registrar o atendimento
    Então o agendamento deve ficar "concluído"
    E a comissão registrada deve ser R$ 14,00

  Cenário: Barbeiro tenta registrar atendimento de colega
    Quando Cauã tentar registrar um atendimento da agenda de Rafael
    Então o sistema deve recusar por falta de permissão
```

---

<a id="rf-06"></a>
## RF-06 — Fechamento do dia por barbeiro

| Campo | Conteúdo |
| --- | --- |
| **Descrição** | O sistema deve exibir o fechamento de um dia com quantidade de atendimentos, total cobrado e comissão de cada barbeiro, e o valor que fica para a barbearia. |
| **Prioridade** | Should Have |
| **Origem** | Entrevista (perguntas 4 e 6) · SH-01, SH-02 |
| **História / caso de uso** | US-05 · UC-10 Ver fechamento do dia |
| **Regras** | [RN-09](04-regras-de-negocio.md#rn-09), [RN-10](04-regras-de-negocio.md#rn-10), [RN-14](04-regras-de-negocio.md#rn-14) |
| **Implementação** | `EquipeServico.fechamentoDoDia()` · aba **Fechamento** do painel |
| **Testes** | CT-06.1 a CT-06.3, APP-E2E.11, CT-SIS.1 |

**Critérios de aceitação**

```gherkin
Funcionalidade: Fechamento do dia

  Cenário: Dono consulta o fechamento
    Dado que em 01/12/2026 Cauã atendeu "Corte" (R$ 35,00) e "Corte + barba" (R$ 55,00) com 40%
    E Rafael atendeu "Corte" (R$ 35,00) com 50%
    Quando o dono abrir o fechamento de 01/12/2026
    Então deve ver Cauã com 2 atendimentos, R$ 90,00 cobrados e R$ 36,00 de comissão
    E Rafael com 1 atendimento, R$ 35,00 cobrados e R$ 17,50 de comissão
    E o total da barbearia de R$ 71,50

  Cenário: Barbeiro consulta o próprio fechamento
    Quando Rafael abrir o fechamento do dia
    Então deve ver apenas os próprios atendimentos e a própria comissão
```

---

<a id="rf-07"></a>
## RF-07 — Logo e cores da barbearia

| Campo | Conteúdo |
| --- | --- |
| **Descrição** | O sistema deve permitir que o dono configure o logo e as cores da barbearia, que passam a aparecer nas telas vistas pelos clientes. |
| **Prioridade** | Could Have |
| **Origem** | Entrevista (pergunta 1) · SH-01, SH-05 |
| **História / caso de uso** | US-06 · UC-12 Configurar logo e cores |
| **Regras** | [RN-16](04-regras-de-negocio.md#rn-16) |
| **Implementação** | `BarbeariaServico.configurarVisual()` em [src/servicos/barbeariaServico.js](../src/servicos/barbeariaServico.js) · app: aba **Aparência** e tema em [tema.dart](../app_flutter/lib/tema.dart) |
| **Testes** | CT-07.1 a CT-07.4, CT-RNF03.7, APP-E2E.12 |

**Critérios de aceitação**

```gherkin
Funcionalidade: Identidade visual

  Cenário: Dono troca as cores
    Quando o dono salvar a cor principal "#14532d" e o logo "https://exemplo.com/logo.png"
    Então a tela de agendamento do cliente deve usar a nova cor e o novo logo

  Cenário: Cor sem contraste
    Quando o dono escolher a cor principal amarela "#ffff00"
    Então o sistema deve recusar porque o texto branco ficaria ilegível
```

---

<a id="rf-08"></a>
## RF-08 — Login por telefone e código, sem CPF

| Campo | Conteúdo |
| --- | --- |
| **Descrição** | O sistema deve autenticar o cliente pelo celular e por um código de 6 dígitos enviado pelo WhatsApp, de uso único e válido por 5 minutos, sem pedir CPF. No primeiro acesso pede só o nome. A equipe entra do mesmo jeito. |
| **Prioridade** | Must Have (exigência legal e base para associar o agendamento ao cliente) |
| **Origem** | Observação + negociação (seção 1.4) · SH-05, SH-06 |
| **História / caso de uso** | US-07 · UC-01 Autenticar com telefone e código único |
| **Regras** | [RN-02](04-regras-de-negocio.md#rn-02), [RN-13](04-regras-de-negocio.md#rn-13) |
| **Implementação** | `AutenticacaoServico` em [src/servicos/autenticacaoServico.js](../src/servicos/autenticacaoServico.js) |
| **Testes** | CT-08.1 a CT-08.11, CT-RD01.1, CT-RD01.2, CT-RNF05.1, APP-E2E.3 |

**Critérios de aceitação**

```gherkin
Funcionalidade: Login sem CPF

  Cenário: Primeiro acesso
    Dado que o celular (81) 98888-7777 nunca usou o sistema
    Quando o cliente pedir o código
    Então deve receber pelo WhatsApp um código de 6 dígitos válido por 5 minutos
    Quando informar o código e o nome "Marcos Oliveira"
    Então deve entrar no sistema sem que nenhum outro dado seja pedido

  Cenário: Código expirado
    Dado que o código foi enviado às 10h00
    Quando o cliente informar o código às 10h05
    Então o sistema deve recusar e pedir um novo código

  Cenário: Tentativas erradas
    Quando o cliente errar o código 5 vezes
    Então o código deve ser bloqueado, mesmo que a 6ª tentativa esteja certa
```

---

<a id="rf-09"></a>
## RF-09 — Agenda por perfil

| Campo | Conteúdo |
| --- | --- |
| **Descrição** | O sistema deve exibir a cada barbeiro apenas a própria agenda. O dono e o atendente veem a agenda de todos e podem filtrar por barbeiro. |
| **Prioridade** | Could Have |
| **Origem** | Observação (ambiguidade esclarecida) · SH-02, SH-01 |
| **História / caso de uso** | US-08 · UC-08 Ver agenda |
| **Regras** | [RN-14](04-regras-de-negocio.md#rn-14) |
| **Implementação** | `EquipeServico.agendaDoDia()` · aba **Agenda** do painel |
| **Testes** | CT-09.1 a CT-09.4, APP-E2E.13, APP-E2E.10 |

**Critérios de aceitação**

```gherkin
Funcionalidade: Agenda por perfil

  Cenário: Barbeiro vê só a própria agenda
    Dado que Cauã e Rafael têm agendamentos em 01/12/2026
    Quando Cauã abrir a agenda do dia
    Então deve ver apenas os agendamentos dele
    E se tentar filtrar pela agenda de Rafael, o sistema deve recusar

  Cenário: Dono vê todos
    Quando o dono abrir a agenda do dia
    Então deve ver os agendamentos de Cauã e de Rafael em ordem de horário
```

---

<a id="rf-10"></a>
## RF-10 — Histórico de faltas

| Campo | Conteúdo |
| --- | --- |
| **Descrição** | O sistema deve exibir ao dono, por cliente, o total de agendamentos, as faltas, os atendimentos concluídos e a data da última falta. Deve exibir também a taxa de faltas geral e no horário nobre dos últimos 60 dias, comparada com a meta de 10%. Nenhum cliente é bloqueado automaticamente. |
| **Prioridade** | Should Have |
| **Origem** | Negociação (seção 1.4) · SH-01 |
| **História / caso de uso** | US-09 · UC-11 Ver histórico de faltas |
| **Regras** | [RN-12](04-regras-de-negocio.md#rn-12), [RN-14](04-regras-de-negocio.md#rn-14) |
| **Implementação** | `EquipeServico.historicoDeFaltas()` · aba **Faltas** do painel |
| **Testes** | CT-10.1 a CT-10.4, APP-E2E.11 |

**Critérios de aceitação**

```gherkin
Funcionalidade: Histórico de faltas

  Cenário: Dono consulta as faltas
    Dado que Marcos faltou ao horário das 11h00 de 01/12/2026
    E Paulo compareceu ao horário das 11h00 de 01/12/2026
    Quando o dono abrir o histórico de faltas
    Então deve ver Marcos com 1 falta e a taxa de faltas de 50%

  Cenário: Sem bloqueio automático
    Dado que Marcos tem faltas no histórico
    Quando Marcos tentar marcar um novo horário
    Então o sistema deve permitir o agendamento
```

---

<a id="rf-11"></a>
## RF-11 — Encaixe pelo atendente

| Campo | Conteúdo |
| --- | --- |
| **Descrição** | O sistema deve permitir que o atendente ou o dono marque um horário para um cliente que ligou ou chegou na porta. Informa o celular, o nome (se for o primeiro acesso), o barbeiro, o serviço, o dia e a hora. Aceita qualquer minuto dentro do expediente e respeita os conflitos. O horário já nasce confirmado. |
| **Prioridade** | Should Have |
| **Origem** | Modelagem (UC-07 "Fazer encaixe", 2ª entrega) · SH-04 |
| **História / caso de uso** | US-10 · UC-07 Fazer encaixe (inclui UC-03) |
| **Regras** | [RN-01](04-regras-de-negocio.md#rn-01), [RN-06](04-regras-de-negocio.md#rn-06), [RN-15](04-regras-de-negocio.md#rn-15) |
| **Implementação** | `AgendaServico.encaixar()` · aba **Encaixe** do painel |
| **Testes** | CT-11.1 a CT-11.4, CT-RNF03.6 |

**Critérios de aceitação**

```gherkin
Funcionalidade: Encaixe

  Cenário: Cliente chega sem marcar
    Dado que o barbeiro Rafael está livre às 14h10
    Quando a atendente encaixar "Cliente da Porta", celular (81) 97777-0000, às 14h10 com Rafael
    Então o agendamento deve ser criado já confirmado, com origem "encaixe"

  Cenário: Encaixe em horário ocupado
    Dado que Rafael já tem cliente das 14h00 às 14h30
    Quando a atendente tentar encaixar outro cliente às 14h15 com Rafael
    Então o sistema deve recusar informando que o horário está ocupado
```

---

<a id="rf-12"></a>
## RF-12 — Cancelamento pelo cliente

| Campo | Conteúdo |
| --- | --- |
| **Descrição** | O sistema deve permitir que o cliente cancele um agendamento seu, antes do horário de início, pela tela "Meus horários" (aba **Horários**) ou respondendo NÃO ao lembrete. O horário volta a ficar livre. |
| **Prioridade** | Should Have |
| **Origem** | Modelagem (diagrama de estados, transição "cliente cancela") · SH-03, SH-01 |
| **História / caso de uso** | US-11 · UC-13 Cancelar agendamento |
| **Regras** | [RN-07](04-regras-de-negocio.md#rn-07), [RN-08](04-regras-de-negocio.md#rn-08) |
| **Implementação** | `AgendaServico.cancelarPeloCliente()` · `LembreteServico.processarResposta()` |
| **Testes** | CT-12.1 a CT-12.4, CT-02.6, CT-03.5, APP-E2E.6 |

**Critérios de aceitação**

```gherkin
Funcionalidade: Cancelamento

  Cenário: Cliente cancela antes do horário
    Dado que Marcos tem um horário às 14h00 de hoje e agora são 10h00
    Quando Marcos cancelar o agendamento
    Então o agendamento deve ficar "cancelado" e o horário volta a ficar livre

  Cenário: Cancelamento tardio ou de outra pessoa
    Quando Marcos tentar cancelar depois das 14h00, ou cancelar um horário de Paulo
    Então o sistema deve recusar
```

---

<a id="rf-13"></a>
## RF-13 — Registrar falta do cliente

| Campo | Conteúdo |
| --- | --- |
| **Descrição** | O sistema deve permitir que o barbeiro (só nos próprios agendamentos), o atendente ou o dono registre que o cliente não compareceu, depois do horário marcado. Esse registro alimenta o histórico de faltas (RF-10). |
| **Prioridade** | Should Have (sem ele o RF-10 não tem dados) |
| **Origem** | Modelagem (diagrama de estados, transição "Confirmado → Faltou") · SH-01 |
| **História / caso de uso** | US-12 · UC-14 Registrar falta |
| **Regras** | [RN-11](04-regras-de-negocio.md#rn-11), [RN-14](04-regras-de-negocio.md#rn-14) |
| **Implementação** | `EquipeServico.registrarFalta()` · botão **Faltou** na aba Agenda |
| **Testes** | CT-13.1 a CT-13.3, CT-SIS.1 |

**Critérios de aceitação**

```gherkin
Funcionalidade: Registro de falta

  Cenário: Cliente não aparece
    Dado que Paulo tinha horário às 11h00 e agora são 13h05
    Quando a atendente registrar a falta de Paulo
    Então o agendamento deve ficar "faltou" e aparecer no histórico de faltas

  Cenário: Falta registrada cedo demais
    Quando alguém tentar registrar a falta antes do horário marcado
    Então o sistema deve recusar
```
