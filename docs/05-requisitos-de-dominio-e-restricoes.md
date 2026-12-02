# 5. Requisitos de domínio, restrições, premissas e pendências

## 5.1 Requisitos de domínio

Requisitos que vêm do mundo das barbearias, da legislação ou das plataformas usadas, e não de um pedido direto de um stakeholder.

| ID | Requisito de domínio | Fonte | Impacto no sistema | Testes |
| --- | --- | --- | --- | --- |
| <a id="rd-01"></a>**RD-01** | Coletar apenas nome e telefone do cliente para o agendamento. A coleta de CPF fica proibida nesta versão. | LGPD (Lei nº 13.709/2018), princípio da necessidade · SH-06 | Tabela `cliente` só com `nome` e `telefone`; campos extras enviados são ignorados | CT-RD01.1, CT-RD01.2 |
| <a id="rd-02"></a>**RD-02** | O telefone segue o padrão internacional usado pelo WhatsApp: 55 + DDD + número. Celular tem 9 dígitos começando com 9. | Plano de numeração brasileiro (Anatel) e formato E.164 do WhatsApp | `normalizarTelefone()` aceita "(81) 99999-0001", "+55 81 99999-0001" etc. e grava `5581999990001` | CT-U02 |
| <a id="rd-03"></a>**RD-03** | Valores em reais (BRL), guardados em **centavos inteiros**, para não haver erro de arredondamento de número decimal. | Prática contábil | Colunas `*_centavos INTEGER`; formatação `R$ 55,00` só na tela | CT-U03 |
| <a id="rd-04"></a>**RD-04** | Datas e horas no fuso da barbearia (padrão `America/Recife`, UTC−3). O Brasil não tem horário de verão desde 2019. | Decreto nº 9.772/2019 | Horários gravados como texto local `AAAA-MM-DD HH:MM`; conta de minutos segura sem ajuste de horário de verão | CT-U01 |
| <a id="rd-05"></a>**RD-05** | A comissão do barbeiro é um percentual (0 a 100%) sobre o valor do serviço. | Prática do setor (modelo salão-parceiro, Lei nº 13.352/2016) | `percentual_comissao` por barbeiro; cálculo em RN-09 | CT-U03, CT-05.* |
| <a id="rd-06"></a>**RD-06** | Mensagens iniciadas pela empresa no WhatsApp Business exigem que o cliente tenha fornecido o número para esse fim (opt-in) e que a mensagem siga um modelo aprovado. | Política do WhatsApp Business | O cliente informa o celular justamente para receber código e lembrete; os textos das mensagens são fixos (prontos para virar modelos) | — (verificação na integração real) |
| <a id="rd-07"></a>**RD-07** | O agendamento passa por um ciclo de vida fixo (agendado → aguardando confirmação → confirmado → concluído/faltou, ou liberado/cancelado). | Funcionamento da barbearia (entrevista) | Máquina de estados em [statusAgendamento.js](../src/dominio/statusAgendamento.js) | CT-U06 |

## 5.2 Restrições

| ID | Restrição | Tipo | Consequência |
| --- | --- | --- | --- |
| <a id="res-01"></a>**RES-01** | Entrega até o fim do semestre 2026.2, exclusivamente via GitHub, com histórico de commits de todos os integrantes. | Prazo / processo | Escopo priorizado por MoSCoW ([histórias](06-historias-de-usuario.md#63-backlog-priorizado-moscow)) |
| <a id="res-02"></a>**RES-02** | Equipe de 3 pessoas. | Recursos | Tecnologias simples e conhecidas; sem microsserviços |
| <a id="res-03"></a>**RES-03** | Custo zero: nenhum serviço pago. A API oficial do WhatsApp exige conta Meta Business verificada e é cobrada por conversa, por isso fica **simulada** nesta versão. | Orçamento | Adaptador [whatsappSimulado.js](../src/integracoes/whatsappSimulado.js) + simulador de WhatsApp no app (rotas `/api/demo`) |
| <a id="res-04"></a>**RES-04** | Tecnologia: Node.js 22.13+ (JavaScript), Express e SQLite embutido no Node no servidor; a interface é o app Flutter (RES-05). | Técnica | Sem servidor de banco para instalar ([RNF-11](03-requisitos-nao-funcionais.md#rnf-11)) |
| <a id="res-05"></a>**RES-05** | Interface em aplicativo Flutter (Android, iOS e navegador), sem publicação nas lojas nesta versão (contas de desenvolvedor são pagas). | Técnica / custo | App Flutter ([RNF-12](03-requisitos-nao-funcionais.md#rnf-12)) |
| <a id="res-06"></a>**RES-06** | Sem pagamento ou sinal dentro do sistema nesta versão. A BTD Solutions não pode receber dinheiro em nome da barbearia. | Legal / negociação | Revisão após 60 dias de uso (seção 1.4) |
| <a id="res-07"></a>**RES-07** | Sem coleta de CPF. | Legal (RD-01) | Login por telefone + código ([RF-08](02-requisitos-funcionais.md#rf-08)) |

## 5.3 Premissas

- O cliente tem celular com WhatsApp e acesso à internet.
- A barbearia funciona todos os dias no mesmo horário (padrão: 09h às 19h). Folgas e feriados ficam para a próxima versão (P-04).
- Barbearias, barbeiros e serviços são cadastrados pela BTD Solutions direto no banco nesta versão (há dados de demonstração em [src/db/seed.js](../src/db/seed.js)).

## 5.4 Pendências

Respostas que ainda dependem do dono da barbearia. Nenhuma regra ligada a elas vira requisito definitivo antes da resposta.

| ID | Pendência | Hipótese usada até a resposta |
| --- | --- | --- |
| P-01 | O que é "cliente antigo"? | Nenhuma regra automática de prioridade; só o histórico (RF-10) |
| P-02 | Qual é exatamente o "horário nobre"? | Sexta das 17h às 20h e sábado inteiro (usado no indicador do RF-10) |
| P-03 | Volume típico de agendamentos por mês, para validar o RNF-01 | 500 agendamentos/mês (usado no teste de desempenho) |
| P-04 | Dias de folga e feriados | Barbearia aberta todos os dias |
