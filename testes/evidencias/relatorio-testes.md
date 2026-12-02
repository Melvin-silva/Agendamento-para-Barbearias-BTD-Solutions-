# Relatório de execução dos testes automatizados

- **Execução:** 01/12/2026, 01:42:52 (horário de Recife)
- **Ambiente:** Node v24.19.0 · Windows_NT 10.0.19045 (x64)
- **Comando:** `npm run evidencias`

| Indicador | Resultado |
| --- | --- |
| Arquivos de teste | 10 de 10 passaram |
| Casos de teste | **180 de 180 passaram** (0 falharam) |
| Tempo somado dos arquivos (rodam em paralelo) | 32.0 s |
| Cobertura de linhas | 98.19% |
| Cobertura de desvios (branches) | 92.62% |
| Cobertura de funções | 99.58% |

## `testes/automatizados/desempenho/desempenho.test.js`

2 de 2 passaram.

| Resultado | Caso de teste | Tempo |
| --- | --- | --- |
| ✅ | RNF-01 desempenho da agenda do dia › CT-RNF01.1 agenda do dia (dono, todos os barbeiros) com 500 agendamentos no mês: p95 < 200 ms | 797 ms |
| ✅ | RNF-01 desempenho da agenda do dia › CT-RNF01.3 consulta de horários livres com 500 agendamentos no mês: p95 < 200 ms | 446 ms |

## `testes/automatizados/integracao/agendamento.test.js`

19 de 19 passaram.

| Resultado | Caso de teste | Tempo |
| --- | --- | --- |
| ✅ | RF-01 agendamento pelo celular › CT-01.1 lista serviços e barbeiros sem expor telefone nem comissão | 198 ms |
| ✅ | RF-01 agendamento pelo celular › CT-01.2 mostra só horários futuros e dentro do expediente | 50 ms |
| ✅ | RF-01 agendamento pelo celular › CT-01.3 (US-01 cenário 1) cliente agenda horário livre e ele deixa de aparecer | 32 ms |
| ✅ | RF-01 agendamento pelo celular › CT-01.4 aparece em "meus agendamentos" só do próprio cliente | 44 ms |
| ✅ | RF-01 agendamento pelo celular › CT-01.5 RN-03: recusa horário passado, fora do expediente, fora da grade ou distante demais | 54 ms |
| ✅ | RF-01 agendamento pelo celular › CT-01.6 RN-06: marcação com 2h ou menos de antecedência já nasce confirmada | 29 ms |
| ✅ | RF-01 agendamento pelo celular › CT-01.7 não é possível agendar com barbeiro que não é barbeiro (dono, atendente) | 16 ms |
| ✅ | RF-01 agendamento pelo celular › CT-01.8 sem login não agenda; equipe não usa a rota do cliente | 32 ms |
| ✅ | RF-01 agendamento pelo celular › CT-01.9 consulta de horários valida os parâmetros | 21 ms |
| ✅ | RF-02 / RN-01 sem dois clientes no mesmo horário › CT-02.1 (US-02 cenário 2) segundo cliente no mesmo horário e barbeiro é impedido | 26 ms |
| ✅ | RF-02 / RN-01 sem dois clientes no mesmo horário › CT-02.2 sobreposição parcial também é conflito | 40 ms |
| ✅ | RF-02 / RN-01 sem dois clientes no mesmo horário › CT-02.3 o mesmo horário com outro barbeiro é permitido | 29 ms |
| ✅ | RF-02 / RN-01 sem dois clientes no mesmo horário › CT-02.4 (RNF-07) 10 pedidos simultâneos para o mesmo horário: só 1 é aceito | 120 ms |
| ✅ | RF-02 / RN-01 sem dois clientes no mesmo horário › CT-02.5 o índice único do banco barra duplicidade mesmo fora do serviço | 27 ms |
| ✅ | RF-02 / RN-01 sem dois clientes no mesmo horário › CT-02.6 horário cancelado volta a ficar livre | 27 ms |
| ✅ | RF-12 cancelamento pelo cliente › CT-12.1 cliente cancela antes do horário | 17 ms |
| ✅ | RF-12 cancelamento pelo cliente › CT-12.2 não cancela depois que o horário começou | 16 ms |
| ✅ | RF-12 cancelamento pelo cliente › CT-12.3 não cancela agendamento de outro cliente nem um que não existe | 29 ms |
| ✅ | RF-12 cancelamento pelo cliente › CT-12.4 cancelar duas vezes é recusado pela máquina de estados | 19 ms |

## `testes/automatizados/integracao/autenticacao.test.js`

19 de 19 passaram.

| Resultado | Caso de teste | Tempo |
| --- | --- | --- |
| ✅ | RF-08 login do cliente por telefone e código › CT-08.1 cliente novo recebe o código no WhatsApp e entra informando o nome | 192 ms |
| ✅ | RF-08 login do cliente por telefone e código › CT-08.2 cliente que já existe entra sem informar o nome de novo | 31 ms |
| ✅ | RF-08 login do cliente por telefone e código › CT-08.3 primeiro acesso sem nome é recusado e o código continua valendo | 27 ms |
| ✅ | RF-08 login do cliente por telefone e código › CT-08.4 código errado é recusado e, após 5 erros, o código é bloqueado | 45 ms |
| ✅ | RF-08 login do cliente por telefone e código › CT-08.5 código vale por 5 minutos (RNF-03) | 25 ms |
| ✅ | RF-08 login do cliente por telefone e código › CT-08.6 código é de uso único e um código novo invalida o anterior (RN-13) | 30 ms |
| ✅ | RF-08 login do cliente por telefone e código › CT-08.7 no máximo 5 códigos por hora para o mesmo telefone (RNF-05) | 34 ms |
| ✅ | RF-08 login do cliente por telefone e código › CT-08.8 telefone, tipo e código mal formatados são recusados | 23 ms |
| ✅ | RF-08 login do cliente por telefone e código › CT-08.9 falha no WhatsApp ao enviar o código devolve 503 | 12 ms |
| ✅ | RD-01 / RNF-05 dados pessoais e guarda do código › CT-RD01.1 a tabela de clientes só tem nome e telefone como dados pessoais (sem CPF) | 7 ms |
| ✅ | RD-01 / RNF-05 dados pessoais e guarda do código › CT-RD01.2 um CPF enviado no cadastro é ignorado | 14 ms |
| ✅ | RD-01 / RNF-05 dados pessoais e guarda do código › CT-RNF05.1 o código não fica gravado em texto puro | 9 ms |
| ✅ | RD-01 / RNF-05 dados pessoais e guarda do código › CT-RNF05.2 o token de sessão também só é guardado como hash | 14 ms |
| ✅ | Login da equipe e sessão (RNF-06) › CT-08.10 telefone fora da equipe recebe resposta genérica e nenhum código | 9 ms |
| ✅ | Login da equipe e sessão (RNF-06) › CT-08.11 dono entra pelo próprio celular e recebe o perfil DONO | 19 ms |
| ✅ | Login da equipe e sessão (RNF-06) › CT-RNF06.1 sessão da equipe expira em 12 horas; a do cliente dura 30 dias | 32 ms |
| ✅ | Login da equipe e sessão (RNF-06) › CT-RNF06.2 sair invalida o token | 19 ms |
| ✅ | Login da equipe e sessão (RNF-06) › CT-RNF06.3 token ausente, malformado ou inventado é recusado | 15 ms |
| ✅ | Login da equipe e sessão (RNF-06) › CT-RNF06.4 funcionário desativado perde o acesso na hora | 16 ms |

## `testes/automatizados/integracao/demonstracao.test.js`

3 de 3 passaram.

| Resultado | Caso de teste | Tempo |
| --- | --- | --- |
| ✅ | CT-DEMO.2 dados de demonstração são coerentes quando criados às 2026-12-01 08:00 | 150 ms |
| ✅ | CT-DEMO.2 dados de demonstração são coerentes quando criados às 2026-12-01 12:20 | 19 ms |
| ✅ | CT-DEMO.2 dados de demonstração são coerentes quando criados às 2026-12-01 23:00 | 16 ms |

## `testes/automatizados/integracao/equipe.test.js`

27 de 27 passaram.

| Resultado | Caso de teste | Tempo |
| --- | --- | --- |
| ✅ | RF-09 / RN-14 agenda do dia por perfil › CT-09.1 dono vê a agenda de todos os barbeiros, em ordem de horário | 268 ms |
| ✅ | RF-09 / RN-14 agenda do dia por perfil › CT-09.2 (US-08) barbeiro vê só a própria agenda | 96 ms |
| ✅ | RF-09 / RN-14 agenda do dia por perfil › CT-09.3 atendente e dono podem filtrar por barbeiro | 85 ms |
| ✅ | RF-09 / RN-14 agenda do dia por perfil › CT-09.4 data e filtro inválidos são recusados; cliente não acessa o painel | 80 ms |
| ✅ | RF-05 / RN-09 registro do atendimento › CT-05.1 (US-04) barbeiro registra o atendimento e a comissão é calculada | 85 ms |
| ✅ | RF-05 / RN-09 registro do atendimento › CT-05.2 valor cobrado diferente do preço de tabela | 66 ms |
| ✅ | RF-05 / RN-09 registro do atendimento › CT-05.3 barbeiro não registra atendimento de colega; atendente não registra atendimento | 72 ms |
| ✅ | RF-05 / RN-09 registro do atendimento › CT-05.4 não registra antes do horário, duas vezes ou com valor inválido | 80 ms |
| ✅ | RF-05 / RN-09 registro do atendimento › CT-05.5 a comissão gravada não muda se o percentual do barbeiro mudar depois (RN-09) | 53 ms |
| ✅ | RF-13 registro de falta › CT-13.1 atendente registra falta depois do horário | 49 ms |
| ✅ | RF-13 registro de falta › CT-13.2 não registra falta antes do horário nem em atendimento concluído | 62 ms |
| ✅ | RF-13 registro de falta › CT-13.3 barbeiro não registra falta em agendamento de colega | 49 ms |
| ✅ | RF-06 fechamento do dia › CT-06.1 (US-05) dono vê o total por barbeiro, com comissão | 57 ms |
| ✅ | RF-06 fechamento do dia › CT-06.2 barbeiro vê só o próprio fechamento; atendente não vê | 58 ms |
| ✅ | RF-06 fechamento do dia › CT-06.3 dia sem atendimentos e data inválida | 53 ms |
| ✅ | RF-10 / RN-12 histórico de faltas › CT-10.1 (US-09) dono vê faltas por cliente e a taxa de faltas | 47 ms |
| ✅ | RF-10 / RN-12 histórico de faltas › CT-10.2 somente o dono acessa o histórico | 49 ms |
| ✅ | RF-10 / RN-12 histórico de faltas › CT-10.3 cliente com falta continua podendo agendar (sem bloqueio automático) | 51 ms |
| ✅ | RF-10 / RN-12 histórico de faltas › CT-10.4 horário nobre (hipótese P-02) conta sexta 17h–20h e sábado | 70 ms |
| ✅ | RF-11 encaixe pelo atendente › CT-11.1 atendente encaixa cliente novo fora da grade de 30 min; já nasce confirmado | 47 ms |
| ✅ | RF-11 encaixe pelo atendente › CT-11.2 encaixe de cliente que já existe não precisa de nome | 41 ms |
| ✅ | RF-11 encaixe pelo atendente › CT-11.3 encaixe respeita o conflito de horário (UC-07 inclui UC-03) | 39 ms |
| ✅ | RF-11 encaixe pelo atendente › CT-11.4 validações e permissões do encaixe | 42 ms |
| ✅ | RF-07 / RN-16 logo e cores da barbearia › CT-07.1 (US-06) dono troca logo e cores e o cliente passa a ver | 37 ms |
| ✅ | RF-07 / RN-16 logo e cores da barbearia › CT-07.2 logo pode ser removido ou apontar para arquivo local | 34 ms |
| ✅ | RF-07 / RN-16 logo e cores da barbearia › CT-07.3 recusa cor inválida, cor sem contraste e endereço de logo perigoso | 49 ms |
| ✅ | RF-07 / RN-16 logo e cores da barbearia › CT-07.4 só o dono altera a aparência | 35 ms |

## `testes/automatizados/integracao/lembretes.test.js`

15 de 15 passaram.

| Resultado | Caso de teste | Tempo |
| --- | --- | --- |
| ✅ | RF-03 / RF-04 lembrete, confirmação e liberação › CT-03.1 nada é enviado antes de faltarem 24h | 200 ms |
| ✅ | RF-03 / RF-04 lembrete, confirmação e liberação › CT-03.2 (US-03a cenário 1) faltando 24h o lembrete sai pelo WhatsApp e o status muda | 31 ms |
| ✅ | RF-03 / RF-04 lembrete, confirmação e liberação › CT-03.3 o lembrete não é enviado duas vezes | 23 ms |
| ✅ | RF-03 / RF-04 lembrete, confirmação e liberação › CT-03.4 resposta SIM confirma e registra a confirmação | 34 ms |
| ✅ | RF-03 / RF-04 lembrete, confirmação e liberação › CT-03.5 resposta NÃO cancela e libera o horário | 44 ms |
| ✅ | RF-03 / RF-04 lembrete, confirmação e liberação › CT-03.6 resposta que o sistema não entende não muda nada | 22 ms |
| ✅ | RF-03 / RF-04 lembrete, confirmação e liberação › CT-03.7 número sem horário aguardando confirmação recebe aviso | 23 ms |
| ✅ | RF-03 / RF-04 lembrete, confirmação e liberação › CT-03.8 webhook sem token válido é recusado | 40 ms |
| ✅ | RF-03 / RF-04 lembrete, confirmação e liberação › CT-04.1 (US-03a cenário 2) sem confirmação até 2h antes o horário é liberado e o barbeiro avisado | 30 ms |
| ✅ | RF-03 / RF-04 lembrete, confirmação e liberação › CT-04.2 agendamento confirmado não é liberado | 22 ms |
| ✅ | RF-03 / RF-04 lembrete, confirmação e liberação › CT-04.3 depois de liberado, a resposta SIM chega tarde e não reativa o horário | 19 ms |
| ✅ | RF-03 / RF-04 lembrete, confirmação e liberação › CT-RNF08.1 falha no WhatsApp não derruba a rotina; o lembrete é reenviado na próxima execução | 16 ms |
| ✅ | RF-03 / RF-04 lembrete, confirmação e liberação › CT-RNF08.2 sem lembrete enviado (WhatsApp fora do ar) o horário não é liberado | 16 ms |
| ✅ | RF-03 / RF-04 lembrete, confirmação e liberação › CT-RNF08.3 falha ao avisar o barbeiro não impede a liberação | 15 ms |
| ✅ | RF-03 / RF-04 lembrete, confirmação e liberação › CT-03.9 a resposta só vale na barbearia do agendamento (RNF-03) | 21 ms |

## `testes/automatizados/seguranca/seguranca.test.js`

19 de 19 passaram.

| Resultado | Caso de teste | Tempo |
| --- | --- | --- |
| ✅ | RNF-03 dados de uma barbearia nunca aparecem em outra › CT-RNF03.1 o mesmo telefone é um cliente diferente em cada barbearia | 260 ms |
| ✅ | RNF-03 dados de uma barbearia nunca aparecem em outra › CT-RNF03.2 cliente da Alfa não cancela agendamento da Beta | 70 ms |
| ✅ | RNF-03 dados de uma barbearia nunca aparecem em outra › CT-RNF03.3 cliente da Alfa não agenda com barbeiro ou serviço da Beta | 57 ms |
| ✅ | RNF-03 dados de uma barbearia nunca aparecem em outra › CT-RNF03.4 equipe da Alfa não lê nem altera agenda da Beta | 72 ms |
| ✅ | RNF-03 dados de uma barbearia nunca aparecem em outra › CT-RNF03.5 fechamento e faltas da Alfa não incluem a Beta | 70 ms |
| ✅ | RNF-03 dados de uma barbearia nunca aparecem em outra › CT-RNF03.6 encaixe na Alfa com barbeiro da Beta é recusado | 48 ms |
| ✅ | RNF-03 dados de uma barbearia nunca aparecem em outra › CT-RNF03.7 a aparência alterada pela Alfa não muda a Beta | 58 ms |
| ✅ | RNF-03 dados de uma barbearia nunca aparecem em outra › CT-RNF03.8 login com telefone da equipe da Beta na Alfa não dá acesso | 45 ms |
| ✅ | RNF-05 proteções da aplicação web › CT-RNF05.3 respostas trazem cabeçalhos de segurança e escondem a tecnologia | 10 ms |
| ✅ | RNF-05 proteções da aplicação web › CT-RNF05.4 nome com HTML é recusado no cadastro (evita XSS) | 12 ms |
| ✅ | RNF-05 proteções da aplicação web › CT-RNF05.5 tentativa de SQL injection no endereço não acha nada | 7 ms |
| ✅ | RNF-05 proteções da aplicação web › CT-RNF05.6 JSON inválido e corpo grande demais são recusados sem erro interno | 13 ms |
| ✅ | RNF-05 proteções da aplicação web › CT-RNF05.7 endereço inexistente da API devolve 404 em JSON | 8 ms |
| ✅ | RNF-05 proteções da aplicação web › CT-RNF05.8 erro inesperado vira 500 sem expor detalhes internos | 8 ms |
| ✅ | RNF-05 proteções da aplicação web › CT-RNF05.9 em produção (modo demonstração desligado) o código não aparece e o simulador some | 15 ms |
| ✅ | RNF-13 acesso do app Flutter à API (CORS) › CT-RNF13.1 a API aceita chamadas de outra origem e responde ao pré-voo (OPTIONS) | 10 ms |
| ✅ | RNF-13 acesso do app Flutter à API (CORS) › CT-RNF13.2 com lista de origens, só as permitidas recebem liberação | 7 ms |
| ✅ | RNF-02 monitoramento de disponibilidade › CT-RNF02.1 endpoint de saúde responde sem login, para o monitor externo | 6 ms |
| ✅ | Simulador (somente modo demonstração) › CT-DEMO.1 rotas do simulador funcionam e validam entrada | 40 ms |

## `testes/automatizados/sistema/fluxoCompleto.test.js`

1 de 1 passaram.

| Resultado | Caso de teste | Tempo |
| --- | --- | --- |
| ✅ | CT-SIS.1 dia completo: agenda, conflito, lembrete, confirmação, liberação, atendimento, falta e fechamento | 296 ms |

## `testes/automatizados/unidade/dominio.test.js`

39 de 39 passaram.

| Resultado | Caso de teste | Tempo |
| --- | --- | --- |
| ✅ | CT-U06 máquina de estados do agendamento (diagrama 05) › permite AGENDADO -> AGUARDANDO_CONFIRMACAO | 8 ms |
| ✅ | CT-U06 máquina de estados do agendamento (diagrama 05) › permite AGENDADO -> CANCELADO | 1 ms |
| ✅ | CT-U06 máquina de estados do agendamento (diagrama 05) › permite AGUARDANDO_CONFIRMACAO -> CONFIRMADO | 0 ms |
| ✅ | CT-U06 máquina de estados do agendamento (diagrama 05) › permite AGUARDANDO_CONFIRMACAO -> LIBERADO | 0 ms |
| ✅ | CT-U06 máquina de estados do agendamento (diagrama 05) › permite AGUARDANDO_CONFIRMACAO -> CANCELADO | 0 ms |
| ✅ | CT-U06 máquina de estados do agendamento (diagrama 05) › permite CONFIRMADO -> CONCLUIDO | 0 ms |
| ✅ | CT-U06 máquina de estados do agendamento (diagrama 05) › permite CONFIRMADO -> FALTOU | 0 ms |
| ✅ | CT-U06 máquina de estados do agendamento (diagrama 05) › permite CONFIRMADO -> CANCELADO | 0 ms |
| ✅ | CT-U06 máquina de estados do agendamento (diagrama 05) › bloqueia AGENDADO -> LIBERADO | 0 ms |
| ✅ | CT-U06 máquina de estados do agendamento (diagrama 05) › bloqueia CONFIRMADO -> LIBERADO | 1 ms |
| ✅ | CT-U06 máquina de estados do agendamento (diagrama 05) › bloqueia AGUARDANDO_CONFIRMACAO -> CONCLUIDO | 1 ms |
| ✅ | CT-U06 máquina de estados do agendamento (diagrama 05) › bloqueia CANCELADO -> CONFIRMADO | 0 ms |
| ✅ | CT-U06 máquina de estados do agendamento (diagrama 05) › bloqueia INEXISTENTE -> CONFIRMADO | 0 ms |
| ✅ | CT-U06 máquina de estados do agendamento (diagrama 05) › estados finais não têm saída | 2 ms |
| ✅ | CT-U06 máquina de estados do agendamento (diagrama 05) › liberado e cancelado não ocupam o horário (RN-01) | 1 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "SIM" confirma | 0 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "sim" confirma | 1 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "Sim!" confirma | 0 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "s" confirma | 0 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "1" confirma | 0 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "confirmo" confirma | 1 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "Confirmado" confirma | 1 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "ok" confirma | 0 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "Sim, estarei lá" confirma | 0 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "NÃO" cancela | 0 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "nao" cancela | 0 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "Não!" cancela | 0 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "n" cancela | 1 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "2" cancela | 0 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "cancelar" cancela | 0 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "Cancela por favor" cancela | 0 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "talvez" não é entendido | 1 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "" não é entendido | 0 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "   " não é entendido | 0 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "null" não é entendido | 0 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "undefined" não é entendido | 0 ms |
| ✅ | CT-U07 interpretação da resposta ao lembrete (RN-07) › "Simone" não é entendido | 1 ms |
| ✅ | CT-U08 agendador (tarefa programada do diagrama 04) › executa logo ao iniciar e depois a cada intervalo | 9 ms |
| ✅ | CT-U08 agendador (tarefa programada do diagrama 04) › um erro numa execução não derruba o agendador (RNF-08) | 1 ms |

## `testes/automatizados/unidade/utilitarios.test.js`

36 de 36 passaram.

| Resultado | Caso de teste | Tempo |
| --- | --- | --- |
| ✅ | CT-U01 tempo (RD-04) › soma minutos atravessando dia, mês e ano | 10 ms |
| ✅ | CT-U01 tempo (RD-04) › calcula diferença em minutos | 1 ms |
| ✅ | CT-U01 tempo (RD-04) › rejeita datas e horas impossíveis ou mal formatadas | 8 ms |
| ✅ | CT-U01 tempo (RD-04) › converte o instante para o horário de Recife (UTC-3) | 32 ms |
| ✅ | CT-U01 tempo (RD-04) › formata para exibição | 1 ms |
| ✅ | CT-U01 tempo (RD-04) › relógio fixo avança e reinicia; relógio real aceita adiantamento | 3 ms |
| ✅ | CT-U02 telefone (RD-02) › normaliza "(81) 99999-0001" | 1 ms |
| ✅ | CT-U02 telefone (RD-02) › normaliza "+55 81 99999-0001" | 0 ms |
| ✅ | CT-U02 telefone (RD-02) › normaliza "81999990001" | 1 ms |
| ✅ | CT-U02 telefone (RD-02) › normaliza "(81) 3333-4444" | 0 ms |
| ✅ | CT-U02 telefone (RD-02) › normaliza 81999990001 | 1 ms |
| ✅ | CT-U02 telefone (RD-02) › rejeita "123" | 1 ms |
| ✅ | CT-U02 telefone (RD-02) › rejeita "(81) 89999-0001" | 1 ms |
| ✅ | CT-U02 telefone (RD-02) › rejeita "(01) 99999-0001" | 0 ms |
| ✅ | CT-U02 telefone (RD-02) › rejeita "" | 0 ms |
| ✅ | CT-U02 telefone (RD-02) › rejeita null | 0 ms |
| ✅ | CT-U02 telefone (RD-02) › rejeita {} | 0 ms |
| ✅ | CT-U02 telefone (RD-02) › rejeita "5581" | 1 ms |
| ✅ | CT-U02 telefone (RD-02) › formata e mascara sem expor o número inteiro | 0 ms |
| ✅ | CT-U03 comissão (RN-09, RD-03) › 5500 centavos com 40% = 2200 | 0 ms |
| ✅ | CT-U03 comissão (RN-09, RD-03) › 3500 centavos com 45% = 1575 | 1 ms |
| ✅ | CT-U03 comissão (RN-09, RD-03) › 999 centavos com 33.3% = 333 | 0 ms |
| ✅ | CT-U03 comissão (RN-09, RD-03) › 0 centavos com 50% = 0 | 0 ms |
| ✅ | CT-U03 comissão (RN-09, RD-03) › 3500 centavos com 0% = 0 | 0 ms |
| ✅ | CT-U03 comissão (RN-09, RD-03) › 3500 centavos com 100% = 3500 | 1 ms |
| ✅ | CT-U03 comissão (RN-09, RD-03) › recusa entrada inválida (-1, 40) | 6 ms |
| ✅ | CT-U03 comissão (RN-09, RD-03) › recusa entrada inválida (10.5, 40) | 1 ms |
| ✅ | CT-U03 comissão (RN-09, RD-03) › recusa entrada inválida (1000, -1) | 1 ms |
| ✅ | CT-U03 comissão (RN-09, RD-03) › recusa entrada inválida (1000, 101) | 1 ms |
| ✅ | CT-U03 comissão (RN-09, RD-03) › recusa entrada inválida (1000, NaN) | 1 ms |
| ✅ | CT-U03 comissão (RN-09, RD-03) › recusa entrada inválida (1000, "40") | 1 ms |
| ✅ | CT-U03 comissão (RN-09, RD-03) › formata em reais | 6 ms |
| ✅ | CT-U04 cores e contraste (RN-16) › valida formato #RRGGBB | 1 ms |
| ✅ | CT-U04 cores e contraste (RN-16) › calcula contraste WCAG | 1 ms |
| ✅ | CT-U05 validações de entrada › paraId aceita só inteiros positivos | 2 ms |
| ✅ | CT-U05 validações de entrada › validarNome limpa espaços e recusa conteúdo perigoso (RD-01) | 19 ms |

