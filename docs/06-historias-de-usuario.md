# 6. Histórias de usuário

> Versão 2.0. US-01 a US-09 vêm da [1ª entrega](requisitos-v1-entrega1.docx). US-10 a US-12 foram incluídas para cobrir os RF-11 a RF-13, que surgiram na modelagem.
> Os critérios de aceitação de todas as histórias, em Gherkin, estão em [02-requisitos-funcionais.md](02-requisitos-funcionais.md).

## 6.1 Histórias

| ID | História | Requisitos |
| --- | --- | --- |
| US-01 | Como **cliente da barbearia**, quero marcar meu horário pelo celular escolhendo o serviço, o barbeiro e um horário livre, para agendar meu atendimento de forma rápida. | RF-01, RNF-04 |
| US-02 | Como **dono ou barbeiro**, quero que o sistema impeça dois agendamentos para o mesmo barbeiro no mesmo horário, para evitar conflitos na agenda. | RF-02, RNF-07 |
| US-03a | Como **cliente da barbearia**, quero receber um lembrete 24 horas antes do meu horário e poder confirmá-lo, para não esquecer o atendimento. | RF-03 |
| US-03b | Como **dono da barbearia**, quero que o horário não confirmado seja liberado 2 horas antes, para poder oferecê-lo a outro cliente. | RF-04 |
| US-04 | Como **barbeiro**, quero registrar cada atendimento concluído, para que o fechamento do dia reflita o que realmente foi feito. | RF-05 |
| US-05 | Como **dono da barbearia**, quero visualizar o fechamento do dia por barbeiro com o valor da comissão, para acompanhar o dinheiro e as comissões sem depender do caderno. | RF-06 |
| US-06 | Como **dono da barbearia**, quero configurar o logo e as cores da minha barbearia, para que apareçam nas telas vistas pelos clientes. | RF-07 |
| US-07 | Como **cliente da barbearia**, quero entrar usando meu telefone e um código de uso único, para acessar o sistema sem precisar informar CPF. | RF-08, RD-01, RNF-03 |
| US-08 | Como **barbeiro**, quero ver apenas a minha própria agenda, para não me confundir com a agenda dos colegas. | RF-09 |
| US-09 | Como **dono da barbearia**, quero ver o histórico de faltas de cada cliente, para decidir caso a caso se quero atendê-lo. | RF-10 |
| US-10 | Como **atendente da recepção**, quero encaixar na agenda um cliente que ligou ou chegou na porta, para que ele também fique registrado e não haja conflito. | RF-11 |
| US-11 | Como **cliente da barbearia**, quero cancelar meu horário pelo sistema ou respondendo NÃO ao lembrete, para liberar a vaga quando eu não puder ir. | RF-12 |
| US-12 | Como **barbeiro, atendente ou dono**, quero registrar quando o cliente não aparece, para que o histórico de faltas seja confiável. | RF-13 |

## 6.2 Avaliação INVEST

| História | I | N | V | E | S | T | Observação / ajuste feito |
| --- | :-: | :-: | :-: | :-: | :-: | :-: | --- |
| US-01 | ✔ | ✔ | ✔ | ✔ | ✔ | ✔ | Sem ajustes |
| US-02 | ✔ | ✔ | ✔ | ✔ | ✔ | ✔ | Sem ajustes |
| US-03 (original) | ✔ | ✘ | ✔ | ✘ | ✘ | ✔ | Grande demais e com duas responsabilidades (avisar e liberar); dividida em US-03a e US-03b |
| US-03a | ✔ | ✔ | ✔ | ✔ | ✔ | ✔ | Resultado da divisão |
| US-03b | ✔ | ✔ | ✔ | ✔ | ✔ | ✔ | Resultado da divisão |
| US-04 | ✔ | ✔ | ✔ | ✔ | ✔ | ✔ | Sem ajustes |
| US-05 | ✔ | ✔ | ✔ | ✔ | ✔ | ✔ | Sem ajustes |
| US-06 | ✔ | ✔ | ✔ | ✔ | ✔ | ✔ | Sem ajustes |
| US-07 | ✔ | ✔ | ✔ | ✔ | ✔ | ✔ | Sem ajustes |
| US-08 | ✔ | ✔ | ✘ | ✔ | ✔ | ✔ | Pouco valiosa isoladamente para o cliente (é regra de visibilidade); mantida por afetar diretamente o barbeiro |
| US-09 | ✔ | ✔ | ✔ | ✔ | ✔ | ✔ | Só existe porque a negociação trocou o bloqueio automático pela decisão do dono |
| US-10 | ✔ | ✔ | ✔ | ✔ | ✔ | ✔ | Reaproveita a verificação de conflito da US-02 |
| US-11 | ✔ | ✔ | ✔ | ✔ | ✔ | ✔ | Sem ajustes |
| US-12 | ✘ | ✔ | ✔ | ✔ | ✔ | ✔ | Depende do agendamento existir (US-01/US-10); aceito porque é pequena e entrega o dado da US-09 |

## 6.3 Backlog priorizado (MoSCoW)

| Prioridade | Item | Justificativa |
| --- | --- | --- |
| Must Have | US-01 (RF-01) | Necessidade central do fluxo de agendamento |
| Must Have | US-02 (RF-02) | Antecipada por risco: já causou perda real de cliente (entrevista, pergunta 2) |
| Must Have | US-03a (RF-03) | Ataca diretamente o problema de faltas, foco da meta de negócio |
| Must Have | US-03b (RF-04) | Substitui o bloqueio por CPF/sinal negociado no conflito |
| Must Have | US-07 (RF-08, RD-01) | Exigência legal (LGPD); sem login não há como ligar o agendamento ao cliente |
| Should Have | US-05 (RF-06) | Resolve o controle de receita e comissão, mas não bloqueia o agendamento |
| Should Have | US-09 (RF-10) | Compensação acordada na negociação; depende de dados acumulados |
| Should Have | US-10 (RF-11) | A recepção continua recebendo clientes por telefone e na porta |
| Should Have | US-11 (RF-12) | Libera vagas que seriam perdidas |
| Should Have | US-12 (RF-13) | Sem o registro de falta, o histórico da US-09 fica vazio |
| Should Have | RNF-02 | Importante, mas o sistema pode operar com monitoramento manual no início |
| Could Have | US-04 (RF-05) | Insumo do fechamento (US-05); pode ser simplificado na v1 |
| Could Have | US-06 (RF-07) | Agrega valor de marca, não bloqueia o uso |
| Could Have | US-08 (RF-09) | Conveniência de visualização; o dono já vê tudo |
| Could Have | RNF-01, RNF-04 | Metas técnicas contínuas, não entregas isoladas |
| Won't Have (agora) | Sinal via Pix, cadastro de barbeiros pela tela, folgas e feriados | Dependem da medição de 60 dias ou de respostas pendentes (P-01 a P-04) |

**Resultado:** todas as histórias Must, Should e Could foram implementadas nesta entrega.

## 6.4 Definição de Preparado (DoR)

Um item entra em uma sprint quando:

1. está escrito no formato "Como / Quero / Para" e foi aprovado pelo dono da barbearia (PO);
2. tem pelo menos um cenário feliz e um de exceção em Gherkin, com dados concretos;
3. os requisitos atendidos (RF/RNF/RD) estão identificados e sem pendência crítica em aberto;
4. a equipe estimou o esforço e não há dependência técnica bloqueante sem solução conhecida (ex.: integração com WhatsApp → resolvida com o adaptador simulado);
5. não depende de nenhuma pendência (P-01 a P-04) sem uma hipótese documentada.

## 6.5 Definição de Pronto (DoD)

Um item está pronto quando:

1. o código está no repositório, organizado nas camadas do projeto ([arquitetura](08-arquitetura.md));
2. cada cenário Gherkin tem pelo menos um caso de teste automatizado passando;
3. `npm test` passa sem erros e com a cobertura mínima (85% de linhas, 75% de desvios);
4. a [matriz de rastreabilidade](07-matriz-de-rastreabilidade.md) foi atualizada com o código e os testes do item;
5. as telas afetadas foram conferidas no celular (390 px) e no computador.
