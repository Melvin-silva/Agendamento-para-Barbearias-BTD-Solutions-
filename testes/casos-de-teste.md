# Casos de teste

Cada caso tem um ID (CT-…) que aparece no nome do teste automatizado, então dá para achar o código com uma busca. O resultado da última execução de cada caso está em [evidencias/relatorio-testes.md](evidencias/relatorio-testes.md).

**Dados de teste padrão:** relógio em 01/12/2026 10:00 (terça). Barbearia **Alfa** (09h–19h, grade de 30 min) com:

- dono Ricardo;
- barbeiros Cauã (40%) e Rafael (50%);
- atendente Júlia;
- serviços Corte (R$ 35, 30 min) e Corte + barba (R$ 55, 60 min).

Barbearia **Beta** com dono Fernanda e barbeiro Bruno (45%). Clientes: Marcos, Paulo e Lucas.

## 1. Casos de teste automatizados

### 1.1 Unidade — `automatizados/unidade`

| ID | Requisito | Objetivo | Entradas principais | Resultado esperado | Resultado |
| --- | --- | --- | --- | --- | --- |
| CT-U01 | RD-04 | Aritmética de datas e fuso | `2026-12-31 23:30` + 60 min; `2026-02-30`; instante UTC 13:00 | `2027-01-01 00:30`; data inválida recusada; 10:00 em Recife | ✅ Passou |
| CT-U02 | RD-02 | Normalizar telefone | `(81) 99999-0001`, `+55…`, fixo, `(81) 89999-0001`, `123` | `5581999990001` etc.; inválidos → `null` | ✅ Passou |
| CT-U03 | RN-09, RD-03 | Cálculo da comissão (valor limite) | 5500 × 40%; 999 × 33,3%; 0%; 100%; −1; 101% | 2200; 333; 0; valor total; erro | ✅ Passou |
| CT-U04 | RN-16 | Contraste WCAG | preto × branco; amarelo × branco | ≈ 21; < 4,5 | ✅ Passou |
| CT-U05 | RD-01, RNF-05 | Validação de id e nome | `'1 OR 1=1'`; `<script>`; 81 letras | Recusados | ✅ Passou |
| CT-U06 | RD-07 | Máquina de estados | 8 transições válidas e 5 inválidas | Permite/bloqueia conforme o diagrama 05 | ✅ Passou |
| CT-U07 | RN-07 | Interpretar resposta ao lembrete | "Sim!", "s", "confirmo", "Não", "cancela por favor", "talvez", "Simone" | CONFIRMAR / CANCELAR / nada | ✅ Passou |
| CT-U08 | RNF-08 | Agendador | Relógio simulado de 2 min; serviço que lança erro | Roda a cada intervalo; erro registrado sem parar | ✅ Passou |

### 1.2 Integração — autenticação (`integracao/autenticacao.test.js`)

| ID | Requisito | Cenário | Resultado esperado | Resultado |
| --- | --- | --- | --- | --- |
| CT-08.1 | RF-08 | Cliente novo pede código e entra com nome | Código de 6 dígitos no WhatsApp; token de 64 caracteres; perfil CLIENTE | ✅ Passou |
| CT-08.2 | RF-08 | Cliente existente entra sem nome | `clienteNovo: false`; login ok | ✅ Passou |
| CT-08.3 | RF-08 | Primeiro acesso sem nome | 400; o mesmo código funciona ao reenviar com nome | ✅ Passou |
| CT-08.4 | RN-13 | 5 códigos errados e depois o certo | 401 × 5; 6ª tentativa → 429 `CODIGO_BLOQUEADO` | ✅ Passou |
| CT-08.5 | RNF-03 | Código usado após 5 min / após 4 min | 401 `CODIGO_EXPIRADO` / login ok | ✅ Passou |
| CT-08.6 | RN-13 | Código antigo após pedir novo; reuso | Antigo recusado; reuso recusado | ✅ Passou |
| CT-08.7 | RNF-05 | 6 pedidos de código em 1 hora | 6º → 429; após 61 min volta a aceitar | ✅ Passou |
| CT-08.8 | RF-08 | Telefone, tipo, código e barbearia inválidos | 400 / 404 | ✅ Passou |
| CT-08.9 | RNF-08 | WhatsApp fora do ar ao enviar código | 503 `WHATSAPP_INDISPONIVEL` | ✅ Passou |
| CT-08.10 | RNF-05 | Telefone fora da equipe pede código de funcionário | Resposta genérica; nenhuma mensagem enviada | ✅ Passou |
| CT-08.11 | RF-08 | Dono entra pelo celular | Perfil DONO | ✅ Passou |
| CT-RD01.1 | RD-01 | Colunas da tabela `cliente` | Só `id, barbearia_id, nome, telefone, criado_em` | ✅ Passou |
| CT-RD01.2 | RD-01 | Cadastro enviando CPF | CPF não é gravado | ✅ Passou |
| CT-RNF05.1 | RNF-05 | Código no banco | Só hash `sal:sha256` | ✅ Passou |
| CT-RNF05.2 | RNF-05 | Token no banco | Só hash | ✅ Passou |
| CT-RNF06.1 | RNF-06 | Sessão da equipe após 12h; do cliente após 30 dias | 401 nos dois casos | ✅ Passou |
| CT-RNF06.2 | RNF-06 | Sair | Token deixa de valer | ✅ Passou |
| CT-RNF06.3 | RNF-06 | Token ausente, curto, inventado, tipo Basic | 401 | ✅ Passou |
| CT-RNF06.4 | RNF-06 | Funcionário desativado | 401 na hora | ✅ Passou |

### 1.3 Integração — agendamento (`integracao/agendamento.test.js`)

| ID | Requisito | Cenário | Resultado esperado | Resultado |
| --- | --- | --- | --- | --- |
| CT-01.1 | RF-01, RNF-03 | Listar serviços e barbeiros | Sem telefone e sem comissão | ✅ Passou |
| CT-01.2 | RF-01, RN-03 | Horários de hoje (10:00) / amanhã com 60 min / ontem / daqui a 3 meses | 10:30–18:30 (17) / 09:00–18:00 / vazio / vazio | ✅ Passou |
| CT-01.3 | RF-01 (US-01 c.1) | Marcos agenda Corte + barba 02/12 15:00 com Cauã | 201, AGENDADO; 15:00 e 15:30 somem da lista | ✅ Passou |
| CT-01.4 | RF-01 | Meus agendamentos | Só os do próprio cliente | ✅ Passou |
| CT-01.5 | RN-03 | Passado, 08:30, 18:30 (60 min), 10:15, +76 dias, formato BR, serviço inexistente | 422/400/404 com código certo | ✅ Passou |
| CT-01.6 | RN-06 | Marcar às 12:00 (2h) e às 12:30 (2h30) | CONFIRMADO / AGENDADO | ✅ Passou |
| CT-01.7 | RF-01 | Agendar com o dono como barbeiro | 404 | ✅ Passou |
| CT-01.8 | RF-01, RN-14 | Sem login; equipe na rota do cliente | 401 / 403 | ✅ Passou |
| CT-01.9 | RF-01 | Parâmetros inválidos nos horários | 400 | ✅ Passou |
| CT-02.1 | RF-02 (US-02 c.2) | Paulo no mesmo horário de Marcos | 409 `HORARIO_OCUPADO` | ✅ Passou |
| CT-02.2 | RN-01 | Sobreposição parcial (10:30–11:30 × 11:00 e 10:00–11:00) | 409; encostado (11:30 e 10:00–10:30) aceito | ✅ Passou |
| CT-02.3 | RF-02 | Mesmo horário, outro barbeiro | 201 | ✅ Passou |
| CT-02.4 | RNF-07 | 10 pedidos simultâneos | 1 × 201, 9 × 409, 1 registro no banco | ✅ Passou |
| CT-02.5 | RNF-07 | Inserção duplicada direto no repositório | Banco recusa (`UNIQUE constraint failed`) | ✅ Passou |
| CT-02.6 | RF-02, RF-12 | Cancelado → outro cliente marca | 201 | ✅ Passou |
| CT-12.1 | RF-12 | Cancelar antes do horário | CANCELADO | ✅ Passou |
| CT-12.2 | RN-08 | Cancelar no horário de início | 422 `JA_INICIADO` | ✅ Passou |
| CT-12.3 | RN-08, RNF-03 | Cancelar agendamento de outro / inexistente / id inválido | 404; status inalterado | ✅ Passou |
| CT-12.4 | RD-07 | Cancelar duas vezes | 422 `TRANSICAO_INVALIDA` | ✅ Passou |

### 1.4 Integração — lembretes (`integracao/lembretes.test.js`)

Agendamento de Marcos com Cauã em 02/12/2026 15:00.

| ID | Requisito | Cenário | Resultado esperado | Resultado |
| --- | --- | --- | --- | --- |
| CT-03.1 | RN-04 | Rotina às 01/12 14:59 (24h01 antes) | Nada enviado | ✅ Passou |
| CT-03.2 | RF-03 (US-03a c.1) | Rotina às 01/12 15:00 (24h antes) | 1 enviado; texto com data, barbeiro, "SIM" e limite 13:00; AGUARDANDO_CONFIRMACAO | ✅ Passou |
| CT-03.3 | RN-04 | Rotina de novo 30 min depois | 0 enviados | ✅ Passou |
| CT-03.4 | RF-03 | Resposta "Sim" pelo webhook | CONFIRMADO; `respondidoEm` gravado; resposta "Horário confirmado" | ✅ Passou |
| CT-03.5 | RF-12 | Resposta "Não" | CANCELADO; Paulo consegue marcar o horário | ✅ Passou |
| CT-03.6 | RN-07 | Resposta "talvez" | Nada muda; pede SIM ou NÃO | ✅ Passou |
| CT-03.7 | RN-07 | Número sem lembrete pendente | `SEM_AGENDAMENTO` | ✅ Passou |
| CT-03.8 | RNF-13 | Webhook sem token / token errado / texto vazio / barbearia inexistente | 401 / 401 / 400 / 404 | ✅ Passou |
| CT-03.9 | RNF-03 | Resposta enviada para a barbearia Beta | Não afeta o agendamento da Alfa | ✅ Passou |
| CT-04.1 | RF-04 (US-03a c.2) | Liberação às 12:59 e às 13:00 de 02/12 | 12:59 nada; 13:00 LIBERADO + aviso ao Cauã; Paulo marca o horário (CONFIRMADO) | ✅ Passou |
| CT-04.2 | RF-04 | Agendamento confirmado às 14:00 | Não é liberado | ✅ Passou |
| CT-04.3 | RF-04 | SIM depois da liberação | `SEM_AGENDAMENTO`; continua LIBERADO | ✅ Passou |
| CT-RNF08.1 | RNF-08 | WhatsApp falha e depois volta | 1ª rotina: falhas 1, continua AGENDADO; 2ª: enviado | ✅ Passou |
| CT-RNF08.2 | RN-05 | Lembrete nunca enviado, rotina às 14:00 de 02/12 | Não libera | ✅ Passou |
| CT-RNF08.3 | RNF-08 | Falha ao avisar o barbeiro | Liberação acontece mesmo assim | ✅ Passou |

### 1.5 Integração — área da equipe (`integracao/equipe.test.js`)

Cenário: em 01/12 Marcos (Cauã, 11:00, Corte), Paulo (Rafael, 11:00, Corte) e Lucas (Cauã, 12:00, Corte + barba). Relógio em 13:05.

| ID | Requisito | Cenário | Resultado esperado | Resultado |
| --- | --- | --- | --- | --- |
| CT-09.1 | RF-09 | Dono abre a agenda | 3 itens em ordem de horário, com telefone formatado | ✅ Passou |
| CT-09.2 | RF-09 (US-08) | Cauã abre a agenda; tenta filtrar por Rafael | Só os 2 dele; filtro → 403 | ✅ Passou |
| CT-09.3 | RF-09 | Atendente filtra por Rafael | Só o de Paulo | ✅ Passou |
| CT-09.4 | RF-09 | Data inválida, filtro inválido, cliente no painel | 400 / 400 / 403 | ✅ Passou |
| CT-05.1 | RF-05 (US-04) | Cauã registra o atendimento de Marcos | CONCLUIDO; R$ 35,00; comissão R$ 14,00 | ✅ Passou |
| CT-05.2 | RF-05 | Valor cobrado R$ 50,00 | Comissão R$ 20,00 | ✅ Passou |
| CT-05.3 | RN-14 | Cauã no de Rafael; atendente; dono | 403 / 403 / 200 | ✅ Passou |
| CT-05.4 | RN-11 | Antes do horário; valor −10, 12,5 e "3500"; duas vezes; inexistente | 422 / 400 / 422 / 404 | ✅ Passou |
| CT-05.5 | RN-09 | Percentual muda para 60% depois | Fechamento continua com R$ 14,00 | ✅ Passou |
| CT-13.1 | RF-13 | Atendente registra falta de Paulo | FALTOU | ✅ Passou |
| CT-13.2 | RN-11 | Falta antes do horário; falta em concluído | 422 | ✅ Passou |
| CT-13.3 | RN-14 | Cauã registra falta no de Rafael | 403 | ✅ Passou |
| CT-06.1 | RF-06 (US-05) | Fechamento do dono | Cauã 2 / R$ 90,00 / R$ 36,00; Rafael 1 / R$ 35,00 / R$ 17,50; barbearia R$ 71,50 | ✅ Passou |
| CT-06.2 | RF-06, RN-14 | Rafael e atendente | Rafael só o dele (R$ 17,50); atendente 403 | ✅ Passou |
| CT-06.3 | RF-06 | Dia sem atendimento; data inválida | Zeros; 400 | ✅ Passou |
| CT-10.1 | RF-10 (US-09) | Histórico após falta de Marcos e atendimento de Paulo | Marcos 1 falta; taxa 50%; meta 10% | ✅ Passou |
| CT-10.2 | RN-14 | Barbeiro e atendente no histórico | 403 | ✅ Passou |
| CT-10.3 | RN-12 | Marcos (com falta) agenda de novo | 201 (sem bloqueio) | ✅ Passou |
| CT-10.4 | RN-12, P-02 | Faltas sexta 18h e sexta 10h; sábado concluído | Horário nobre: 1 falta, 1 comparecimento | ✅ Passou |
| CT-11.1 | RF-11 | Encaixe de cliente novo às 14:10 | 201; CONFIRMADO; origem ENCAIXE | ✅ Passou |
| CT-11.2 | RF-11 | Encaixe de cliente existente sem nome | 201 | ✅ Passou |
| CT-11.3 | RF-11, RN-01 | Encaixe às 14:15 sobre outro de 14:00–14:30 | 409 | ✅ Passou |
| CT-11.4 | RN-15 | Cliente novo sem nome; telefone inválido; barbeiro; cliente | 400 / 400 / 403 / 403 | ✅ Passou |
| CT-07.1 | RF-07 (US-06) | Dono salva cor e logo | Tela pública devolve as novas | ✅ Passou |
| CT-07.2 | RN-16 | Logo vazio; logo `/img/logo.png` | `null`; aceito | ✅ Passou |
| CT-07.3 | RN-16, RNF-05 | Cor "verde"; `#ffff00`; `javascript:`; `http://`; `/../`; texto; 500+ caracteres | 400 / 422 `CONTRASTE_INSUFICIENTE` / 400… | ✅ Passou |
| CT-07.4 | RN-14 | Barbeiro e atendente alteram aparência | 403 | ✅ Passou |
| CT-DEMO.2 | — | Dados de demonstração criados às 08:00, 12:20 e 23:00 | Nenhum status incoerente; todo concluído tem atendimento | ✅ Passou |

### 1.6 Segurança (`seguranca/seguranca.test.js`)

| ID | Requisito | Cenário | Resultado esperado | Resultado |
| --- | --- | --- | --- | --- |
| CT-RNF03.1 | RNF-03 | Mesmo celular cliente da Alfa e da Beta | Cadastros e listas separados | ✅ Passou |
| CT-RNF03.2 | RNF-03 | Cliente Alfa cancela agendamento da Beta | 404; status inalterado | ✅ Passou |
| CT-RNF03.3 | RNF-03 | Cliente Alfa usa barbeiro/serviço da Beta | 404 | ✅ Passou |
| CT-RNF03.4 | RNF-03 | Dono/atendente Alfa lê e altera agenda da Beta | Lista vazia; 404 | ✅ Passou |
| CT-RNF03.5 | RNF-03 | Fechamento e faltas da Alfa | Não incluem a Beta | ✅ Passou |
| CT-RNF03.6 | RNF-03 | Encaixe na Alfa com barbeiro da Beta | 404 | ✅ Passou |
| CT-RNF03.7 | RNF-03 | Alfa muda a cor | Beta continua com a cor dela | ✅ Passou |
| CT-RNF03.8 | RNF-03 | Telefone do dono da Beta pede acesso na Alfa | Nenhum código | ✅ Passou |
| CT-RNF05.3 | RNF-05 | Cabeçalhos de segurança | CSP, `nosniff`, `DENY`, sem `X-Powered-By` | ✅ Passou |
| CT-RNF05.4 | RNF-05 | Nome com `<img onerror>` | 400 | ✅ Passou |
| CT-RNF05.5 | RNF-05 | `alfa' OR '1'='1` no endereço | 404; banco intacto | ✅ Passou |
| CT-RNF05.6 | RNF-05 | JSON quebrado; corpo de 30 KB | 400 `JSON_INVALIDO`; 413 | ✅ Passou |
| CT-RNF05.7 | RNF-05 | Rota inexistente | 404 JSON | ✅ Passou |
| CT-RNF05.8 | RNF-05 | Erro interno com detalhe do banco | 500 sem o detalhe | ✅ Passou |
| CT-RNF05.9 | RNF-05 | Modo demonstração desligado | Sem código na resposta; rotas `/demo` → 404 | ✅ Passou |
| CT-RNF13.1 | RNF-13 | App Flutter (origem `http://localhost:5000`) faz o pré-voo `OPTIONS /api/agendamentos` pedindo `POST` com `authorization, content-type`; depois `GET /api/barbearias` | Pré-voo 204 com `Access-Control-Allow-Origin: *` e `Authorization` nos cabeçalhos permitidos; o `GET` também volta liberado | ✅ Passou |
| CT-RNF13.2 | RNF-13 | CORS configurado só para `https://app.btd.com.br`; chamadas dessa origem e de `https://site-qualquer.com` | Origem da lista recebe `Access-Control-Allow-Origin` com ela mesma; a outra não recebe o cabeçalho | ✅ Passou |
| CT-RNF02.1 | RNF-02 | `GET /api/saude` sem login | 200 `{status: "ok"}` | ✅ Passou |
| CT-DEMO.1 | — | Rotas do simulador | Funcionam e validam entrada | ✅ Passou |

### 1.7 Desempenho e sistema

| ID | Requisito | Cenário | Resultado esperado | Resultado |
| --- | --- | --- | --- | --- |
| CT-RNF01.1 | RNF-01 | 500 agendamentos no mês; 200 aberturas da agenda do dia | p95 < 200 ms | ✅ Passou (p95 ≈ 8 ms) |
| CT-RNF01.3 | RNF-01 | 200 consultas de horários livres | p95 < 200 ms | ✅ Passou (p95 ≈ 5 ms) |
| CT-SIS.1 | RF-01 a RF-13 | Dia completo: agenda → conflito → lembretes → SIM → liberação → nova marcação → atendimento → falta → fechamento → faltas | Fechamento R$ 55,00 / comissão R$ 22,00; taxa de faltas 50%; conversa de WhatsApp na ordem certa | ✅ Passou |

## 2. Casos de teste pela interface: app com o servidor real (`e2e/app.e2e.js`)

O app Flutter (versão web) roda no Microsoft Edge em tamanho de celular (390 px), ligado ao servidor Node de verdade com um banco novo. O teste confere pela API o que foi gravado no banco. Cada passo salva uma captura em [app_flutter/capturas](../app_flutter/capturas). Resultado: [e2e-app.json](../app_flutter/capturas/e2e-app.json).

| ID | Verificação | Resultado |
| --- | --- | --- |
| APP-E2E.1 a .2 | Lista as barbearias do banco e abre o login com as cores do servidor | ✅ Passou |
| APP-E2E.3 a .6 | Login por código, agendamento em 2 passos **gravado no banco**, "Meus horários" com cancelar | ✅ Passou |
| APP-E2E.7 | Simulador de WhatsApp: relógio +22 h, lembrete 24h antes chega, resposta SIM → **CONFIRMADO no banco** | ✅ Passou |
| APP-E2E.8 | Login salvo ao reabrir o app; próximo horário no início | ✅ Passou |
| APP-E2E.9 | Servidor e conexão: "Testar conexão" mede o tempo de resposta do servidor real | ✅ Passou |
| APP-E2E.10 a .13 | Dono: agenda, encaixe, fechamento, faltas, aparência gravada no servidor; barbeiro: só a própria agenda | ✅ Passou |
| APP-E2E.14 | Servidor desligado → modo demonstração | ✅ Passou |
| APP-E2E.15 | Nenhum erro de JavaScript | ✅ Passou |

## 3. Casos de teste manuais

Partes dos RNF que dependem de pessoas, de rede real ou de celulares que não estão com a equipe. Roteiro pronto; executar antes da apresentação e registrar o resultado na coluna final.

| ID | Requisito | Pré-condição | Passos | Resultado esperado | Resultado |
| --- | --- | --- | --- | --- | --- |
| CT-RNF01.2 | RNF-01 | Sistema publicado; celular de entrada (2 GB de RAM) em rede 4G | Abrir a agenda do dia 20 vezes como dono, cronometrando do toque até a lista aparecer | ≥ 19 de 20 aberturas em até 2 s | ⏳ Pendente |
| CT-RNF04.1 | RNF-04 | 10 pessoas que nunca usaram o sistema; celular próprio | Pedir: "marque um corte com o Cauã amanhã à tarde". Cronometrar do primeiro toque até "Horário marcado" e contar as telas | 10 de 10 concluem em ≤ 3 telas; ≥ 9 de 10 em ≤ 60 s | ⏳ Pendente |
| CT-RNF12.1 | RNF-12 | App instalado num celular Android e aberto num iPhone (Safari) | Repetir APP-E2E.2 a APP-E2E.13 manualmente | Mesmo resultado do teste automático; nada cortado ou sobreposto | ⏳ Pendente |

## 4. Testes do aplicativo Flutter

Testes em [`app_flutter/test`](../app_flutter/test), rodados com `flutter test` (relógio fixo em 01/12/2026 10:00). Saída: [app_flutter/capturas/execucao-testes.txt](../app_flutter/capturas/execucao-testes.txt).

### 4.1 Regras (`regras_test.dart`)

| ID | Requisito | Verificação | Resultado |
| --- | --- | --- | --- |
| APP-U01 | RN-09 | Comissão ao centavo; valores inválidos recusados | ✅ Passou |
| APP-U02 | RD-02 | Telefone com DDD; celular começa com 9 | ✅ Passou |
| APP-U03 | RN-06 | 2h antes → confirmado; 2h30 → agendado | ✅ Passou |
| APP-U04 | RF-01, RN-01 | Horários livres pulam passado e ocupados; conflito parcial | ✅ Passou |
| APP-U05 | RN-16 | Contraste WCAG da cor principal | ✅ Passou |
| APP-U06 | — | Datas, horas e reais em português | ✅ Passou |
| APP-U07 | — | Endereço do servidor normalizado | ✅ Passou |

### 4.2 Acesso à API com servidor simulado (`api_repositorio_test.dart`)

| ID | Requisito | Verificação | Resultado |
| --- | --- | --- | --- |
| APP-A01 | RF-01 | URL e leitura da lista de serviços | ✅ Passou |
| APP-A02 | RF-01 | Agendar envia `Authorization: Bearer` e o JSON esperado | ✅ Passou |
| APP-A03 | RF-02 | Resposta 409 vira erro com a mensagem do servidor | ✅ Passou |
| APP-A04 | RNF-08 | Sem conexão vira erro "sem conexão" | ✅ Passou |
| APP-A05 | RF-05, RF-09 | Agenda com filtro; atendimento envia o valor | ✅ Passou |
| APP-A06 | RF-06, RF-10 | Fechamento e faltas no formato da API | ✅ Passou |
| APP-A07 | RF-08 | Pedir código e verificar | ✅ Passou |
| APP-A08 | RF-03, RF-04 | Simulador de WhatsApp: contatos, conversa, resposta SIM, relógio e rotina de lembretes; offline não tem simulador | ✅ Passou |

### 4.3 Modo offline segue as regras do servidor (`demo_repositorio_test.dart`)

| ID | Requisito | Verificação | Resultado |
| --- | --- | --- | --- |
| APP-D01 | RF-08 | Login por código; cliente novo precisa de nome; código errado recusado | ✅ Passou |
| APP-D02 | RNF-05 | Telefone fora da equipe não recebe código | ✅ Passou |
| APP-D03 | RF-01, RF-02, RN-06 | Agenda, conflito 409, nasce confirmado com 2h ou menos | ✅ Passou |
| APP-D04 | RN-03 | Passado, fora do expediente, fora da grade, dono como barbeiro | ✅ Passou |
| APP-D05 | RF-12 | Cancela só o próprio e só uma vez | ✅ Passou |
| APP-D06 | RF-09, RN-14 | Barbeiro só a própria agenda; atendente sem atendimento/fechamento | ✅ Passou |
| APP-D07 | RF-05, RF-06 | Comissão 50% = R$ 27,50; fechamento R$ 90,00 / R$ 41,50 / R$ 48,50 | ✅ Passou |
| APP-D08 | RF-11 | Encaixe confirmado, com conflito e nome obrigatório | ✅ Passou |
| APP-D09 | RF-10, RF-07, RN-16 | Faltas 28,6%; cor sem contraste e logo inválido recusados | ✅ Passou |

### 4.4 Telas e navegação (`telas_test.dart`)

| ID | Requisito | Roteiro | Resultado |
| --- | --- | --- | --- |
| APP-N01 | RF-08 | Conecta ao servidor e abre o login da barbearia | ✅ Passou |
| APP-N02 | RNF-08 | Servidor fora do ar → erro → modo demonstração | ✅ Passou |
| APP-N03 | RF-01, RNF-04 | Cliente entra, agenda em 2 passos e o agendamento fica gravado no servidor; aparece como próximo horário | ✅ Passou |
| APP-N04 | RNF-06 | Login continua valendo ao reabrir o app (pula o login) | ✅ Passou |
| APP-N05 | RF-12 | Cancelar pela aba Horários; vai para o histórico | ✅ Passou |
| APP-N06 | RF-02 | Outra pessoa ocupa o horário antes da confirmação → volta com lista atualizada | ✅ Passou |
| APP-N07 | RF-09 | Barbeiro: só a própria agenda e as próprias abas | ✅ Passou |
| APP-N08 | RF-05, RF-06, RF-10 | Dono: atendido, fechamento e faltas | ✅ Passou |
| APP-N09 | RF-11 | Atendente: encaixe aparece na agenda | ✅ Passou |
| APP-N10 | RF-07 | Dono troca as cores e o tema do app muda | ✅ Passou |
| APP-N11 | RNF-06 | Sessão vencida no servidor leva ao login | ✅ Passou |
| APP-N12 | RNF-06 | Perfil: servidor e conexão, sobre o app e sair | ✅ Passou |
| APP-N13 | Conteúdo interdisciplinar | Servidor e conexão: "Testar conexão" mostra o tempo de resposta (média de 5 pedidos) e o protocolo | ✅ Passou |
| APP-N14 | RF-08, RF-09 | Login da equipe: troca de cliente para equipe, celulares de teste, menu e sair | ✅ Passou |

### 4.5 Análise estática

| ID | Verificação | Resultado |
| --- | --- | --- |
| APP-S01 | `flutter analyze` (regras `flutter_lints`) | ✅ Nenhum problema |
