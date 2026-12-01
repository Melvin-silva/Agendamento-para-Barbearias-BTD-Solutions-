# 1. Visão do problema e stakeholders

> Versão 2.0 · Origem: [Especificação de Requisitos v1.0 (1ª entrega)](requisitos-v1-entrega1.docx)

## 1.1 Visão do problema

Hoje a barbearia controla os agendamentos em caderno e por WhatsApp. Ela mistura quem chega sem marcar com quem já reservou horário. Isso causa três problemas:

- **Marcações duplicadas** para o mesmo barbeiro.
- **Faltas sem aviso**, principalmente nos horários mais cheios (sexta à tarde e sábado).
- **Fechamento de caixa e de comissão feito de cabeça**, sem um número confiável.

O problema de negócio não é "falta um aplicativo". É a **falta de um controle confiável de horários e de receita/comissão**, que faz a barbearia perder clientes e dinheiro.

O sistema atende três públicos: donos de pequenas barbearias, barbeiros e os clientes que marcam horário. Ele é fornecido pela **BTD Solutions** para várias barbearias, sobre a mesma base técnica.

### Critérios de sucesso

| Indicador | Hoje | Meta | Como medir no sistema |
| --- | --- | --- | --- |
| Taxa de faltas nos horários mais cheios | ~20% | **10% em até 60 dias de uso** | Aba **Faltas** do painel do dono: indicador "Horário nobre" ([RF-10](02-requisitos-funcionais.md#rf-10)) |
| Fechamento diário por barbeiro | Caderno, sem conferência | Gerado pelo sistema | Aba **Fechamento** do painel ([RF-06](02-requisitos-funcionais.md#rf-06)) |

## 1.2 Stakeholders

| ID | Stakeholder | Tipo | Principal necessidade | Influência |
| --- | --- | --- | --- | --- |
| SH-01 | Dono da barbearia | Patrocinador | Reduzir faltas e ver o dinheiro que entra por dia e por barbeiro | Alta |
| SH-02 | Barbeiro | Usuário final | Ver a própria agenda e o valor da própria comissão sem perguntar ao dono | Média |
| SH-03 | Cliente da barbearia | Usuário final | Marcar horário rápido, sem cadastro longo | Média |
| SH-04 | Atendente da recepção | Operação/suporte | Fazer encaixes e confirmar presença por telefone/WhatsApp quando o cliente não usa o sistema | Baixa |
| SH-05 | BTD Solutions (empresa desenvolvedora) | Patrocinador técnico | Manter um único sistema reutilizável por várias barbearias, dentro de limites técnicos e legais | Alta |
| SH-06 | Responsável pelos dados (LGPD) | Conformidade | Garantir que só sejam coletados os dados pessoais estritamente necessários | Média |

## 1.3 Técnicas de elicitação

1. **Entrevista semiestruturada com o dono da barbearia.** Foram 8 perguntas abertas, sem citar tela, aplicativo ou cadastro. A entrevista revelou:
   - o fluxo atual do atendimento;
   - o episódio de conflito de horário que fez um cliente não voltar;
   - os canais informais de marcação (WhatsApp, ligação, porta);
   - a forma manual de fechar caixa e comissão.
2. **Observação da própria entrevista.** Um observador anotou à parte as frases ambíguas do entrevistado: "tem que ser rápido", "avisar o cliente antes", "cliente antigo tem prioridade" e "horário nobre". Cada uma virou um critério mensurável ou uma pendência registrada (ver [seção 5.4](05-requisitos-de-dominio-e-restricoes.md#54-pendências)).

## 1.4 Conflito e negociação

**Conflito.** O dono (SH-01) queria duas coisas para reduzir faltas:

- exigir CPF no cadastro;
- cobrar um sinal adiantado dentro do sistema.

Os outros stakeholders tinham restrições:

- o cliente (SH-03) não quer preencher um cadastro longo para marcar um corte;
- a BTD Solutions (SH-05) não pode receber o sinal em nome da barbearia na própria conta;
- o responsável pela LGPD (SH-06) aponta que o CPF não é necessário para marcar um horário.

**Negociação aceita.**

- O cliente se identifica só com **telefone e código de uso único**, sem CPF ([RF-08](02-requisitos-funcionais.md#rf-08), [RD-01](05-requisitos-de-dominio-e-restricoes.md#rd-01)).
- No lugar do sinal, o **lembrete de 24h exige confirmação**. O horário que não for confirmado até 2h antes é **liberado** ([RF-03](02-requisitos-funcionais.md#rf-03), [RF-04](02-requisitos-funcionais.md#rf-04)).
- Em troca, o dono passa a ver o **histórico de faltas** de cada cliente e decide caso a caso se atende, sem bloqueio automático ([RF-10](02-requisitos-funcionais.md#rf-10), [RN-12](04-regras-de-negocio.md#rn-12)).
- Depois de 60 dias, a taxa de faltas é medida de novo. Se continuar acima de 15%, entra um sinal via Pix, cobrado direto na conta da barbearia, sem passar pela BTD e sem pedir CPF ([RES-06](05-requisitos-de-dominio-e-restricoes.md#res-06)).

Requisitos afetados: RF-03, RF-04, RF-08, RF-10, RNF-03, RD-01.

## 1.5 Escopo desta versão

| Dentro do escopo | Fora do escopo (versões futuras) |
| --- | --- |
| Agendamento pelo celular, com controle de conflito | Pagamento/sinal (só após a medição de 60 dias) |
| Lembrete de 24h com confirmação e liberação automática | Integração real com a API oficial do WhatsApp (simulada nesta versão — [RES-03](05-requisitos-de-dominio-e-restricoes.md#res-03)) |
| Agenda por perfil, encaixe, atendimento, falta | Telas de cadastro de barbeiros, serviços e barbearias (feitos direto no banco/seed) |
| Fechamento do dia com comissão | Dias de folga e feriados ([P-04](05-requisitos-de-dominio-e-restricoes.md#54-pendências)) |
| Histórico e taxa de faltas | Regra de prioridade para "cliente antigo" ([P-01](05-requisitos-de-dominio-e-restricoes.md#54-pendências)) |
| Logo e cores por barbearia, várias barbearias isoladas | Aplicativo nativo nas lojas |
