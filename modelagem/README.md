# Modelagem do sistema

Diagramas UML e modelo de dados do Sistema de Agendamento para Barbearias.

- Os diagramas **01 a 05** foram feitos em PlantUML: o arquivo `.puml` é a fonte e o `.png` é a imagem.
- Os diagramas **06 a 10** foram feitos em Mermaid: o GitHub desenha direto na página do arquivo `.md`.

| # | Diagrama | Tipo UML | Requisitos | Arquivo |
| --- | --- | --- | --- | --- |
| 01 | Casos de uso | Casos de uso | RF-01 a RF-13 | [01-casos-de-uso.puml](01-casos-de-uso.puml) · [imagem](01-casos-de-uso.png) |
| 02 | Descrição de casos de uso (UC-02, UC-07, UC-09) | Especificação textual | RF-01, RF-02, RF-05, RF-08, RF-11 | [02-descricao-caso-de-uso.md](02-descricao-caso-de-uso.md) |
| 03 | Modelo de domínio | Classes (conceitual) | todos | [03-modelo-dominio.puml](03-modelo-dominio.puml) · [imagem](03-modelo-dominio.png) |
| 04 | Lembrete e confirmação pelo WhatsApp | Sequência | RF-03, RF-04, RF-12 | [04-sequencia-lembrete-whatsapp.puml](04-sequencia-lembrete-whatsapp.puml) · [imagem](04-sequencia-lembrete-whatsapp.png) |
| 05 | Estados do agendamento | Máquina de estados | RF-03, RF-04, RF-05, RF-12, RF-13 | [05-estados-agendamento.puml](05-estados-agendamento.puml) · [imagem](05-estados-agendamento.png) |
| 06 | Agendar horário, rotina de lembretes e fechamento | Atividades | RF-01, RF-03, RF-04, RF-06 | [06-diagrama-de-atividades.md](06-diagrama-de-atividades.md) |
| 07 | DER e modelo lógico | Entidade-relacionamento | todos | [07-modelo-de-dados.md](07-modelo-de-dados.md) |
| 08 | Classes da implementação | Classes (projeto) | todos | [08-diagrama-de-classes.md](08-diagrama-de-classes.md) |
| 09 | Agendar horário com controle de conflito | Sequência | RF-01, RF-02 | [09-sequencia-agendar-horario.md](09-sequencia-agendar-horario.md) |
| 10 | Componentes e implantação | Componentes / implantação | RNF-11, RNF-13 | [10-arquitetura.md](10-arquitetura.md) |

## Evolução

| Versão | Entrega | O que mudou |
| --- | --- | --- |
| v1 | 2ª entrega (02/10/2026) | Diagramas 01 a 05 |
| v2 | Entrega final de Engenharia e Qualidade de Software | **01:** inclui "Cancelar agendamento" e "Registrar falta", e o atendente passa a ver a agenda. **03:** Barbeiro vira Funcionário com perfil (dono, barbeiro, atendente); entram origem do agendamento e campos de resposta e comissão. **04:** inclui resposta NÃO e falha no WhatsApp. **05:** inclui "nasce confirmado" (RN-06) e os caminhos sem lembrete. **Novos:** 06 a 10. |

## Imagens

### 01 — Casos de uso
![Casos de uso](01-casos-de-uso.png)

### 03 — Modelo de domínio
![Modelo de domínio](03-modelo-dominio.png)

### 04 — Sequência: lembrete e confirmação
![Sequência do lembrete](04-sequencia-lembrete-whatsapp.png)

### 05 — Estados do agendamento
![Estados do agendamento](05-estados-agendamento.png)
