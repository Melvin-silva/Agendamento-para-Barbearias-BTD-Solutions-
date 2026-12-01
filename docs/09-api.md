# 9. API REST

Todas as rotas começam com `/api` e trocam JSON. Rotas autenticadas exigem o cabeçalho `Authorization: Bearer <token>`. O token é obtido em `/auth/verificar`.

Erros sempre vêm no formato `{ "erro": "CODIGO", "mensagem": "texto para o usuário" }`:

| HTTP | Quando |
| --- | --- |
| 400 | Dado inválido (`DADOS_INVALIDOS`, `JSON_INVALIDO`) |
| 401 | Sem login, token vencido ou código errado (`NAO_AUTENTICADO`, `CODIGO_INVALIDO`, `CODIGO_EXPIRADO`) |
| 403 | Perfil sem permissão (`SEM_PERMISSAO`) |
| 404 | Não encontrado, ou pertence a outra barbearia (`NAO_ENCONTRADO`) |
| 409 | Conflito de horário (`HORARIO_OCUPADO`) ou alteração concorrente |
| 422 | Regra de negócio (`HORARIO_PASSADO`, `FORA_DO_EXPEDIENTE`, `TRANSICAO_INVALIDA`, `CONTRASTE_INSUFICIENTE`…) |
| 429 | Limite de tentativas ou de códigos |
| 503 | WhatsApp indisponível ao enviar o código |

## Rotas públicas

| Método | Rota | Descrição | Requisito |
| --- | --- | --- | --- |
| GET | `/api/saude` | Situação do sistema e hora atual (monitoramento) | RNF-02 |
| GET | `/api/barbearias` | Lista de barbearias (nome e endereço curto) | — |
| GET | `/api/barbearias/:slug` | Nome, logo, cores e expediente | RF-07 |
| GET | `/api/barbearias/:slug/servicos` | Serviços com preço e duração | RF-01 |
| GET | `/api/barbearias/:slug/barbeiros` | Barbeiros (só id e nome) | RF-01 |
| GET | `/api/barbearias/:slug/horarios?barbeiroId&servicoId&data` | Horários livres do dia | RF-01, RF-02 |
| POST | `/api/barbearias/:slug/auth/codigo` | `{ telefone, tipo: "CLIENTE" \| "FUNCIONARIO" }` → envia código pelo WhatsApp | RF-08 |
| POST | `/api/barbearias/:slug/auth/verificar` | `{ telefone, codigo, tipo, nome? }` → `{ token, usuario }` | RF-08 |

## Rotas autenticadas — cliente

| Método | Rota | Descrição | Requisito |
| --- | --- | --- | --- |
| GET | `/api/eu` | Usuário logado e barbearia | — |
| POST | `/api/auth/sair` | Encerra a sessão | RNF-06 |
| POST | `/api/agendamentos` | `{ barbeiroId, servicoId, inicio: "AAAA-MM-DD HH:MM" }` → 201 | RF-01, RF-02 |
| GET | `/api/agendamentos/meus` | Agendamentos do cliente | RF-01 |
| POST | `/api/agendamentos/:id/cancelar` | Cancela antes do horário | RF-12 |

## Rotas autenticadas — equipe

| Método | Rota | Perfis | Descrição | Requisito |
| --- | --- | --- | --- | --- |
| GET | `/api/painel/barbeiros` | todos da equipe | Barbeiros para filtros | RF-09 |
| GET | `/api/painel/agenda?data&barbeiroId?` | todos da equipe | Agenda do dia (barbeiro vê só a própria) | RF-09 |
| POST | `/api/painel/encaixes` | Dono, Atendente | `{ telefone, nome?, barbeiroId, servicoId, inicio }` | RF-11 |
| POST | `/api/painel/agendamentos/:id/atendimento` | Dono, Barbeiro | `{ valorCobradoCentavos? }` | RF-05 |
| POST | `/api/painel/agendamentos/:id/falta` | todos da equipe | Registra falta | RF-13 |
| GET | `/api/painel/fechamento?data` | Dono, Barbeiro | Fechamento do dia | RF-06 |
| GET | `/api/painel/faltas` | Dono | Histórico e taxa de faltas | RF-10 |
| PUT | `/api/painel/aparencia` | Dono | `{ logoUrl, corPrimaria, corSecundaria }` | RF-07 |

## Integração com o WhatsApp

| Método | Rota | Descrição | Requisito |
| --- | --- | --- | --- |
| POST | `/api/webhooks/whatsapp` | Cabeçalho `x-webhook-token`; corpo `{ barbearia, telefone, texto }`. Recebe a resposta do cliente ao lembrete. | RF-03, RF-12, RNF-13 |

## Somente em modo demonstração (`MODO_DEMONSTRACAO=true`)

| Método | Rota | Descrição |
| --- | --- | --- |
| GET | `/api/demo/contatos?b=slug` | Clientes e equipe da barbearia (para o simulador de WhatsApp do app) |
| GET | `/api/demo/whatsapp?b=slug&telefone=` | Conversa de um número |
| POST | `/api/demo/whatsapp/responder` | Responde como o cliente (igual ao webhook, sem token) |
| POST | `/api/demo/rotinas/executar` | Roda lembretes e liberação na hora |
| GET | `/api/demo/relogio` | Hora do sistema |
| POST | `/api/demo/relogio/avancar` | `{ minutos }` adianta o relógio (para demonstrar as regras de 24h e 2h) |
| POST | `/api/demo/relogio/reiniciar` | Volta ao horário real |
