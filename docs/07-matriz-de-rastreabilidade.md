# 7. Matriz de rastreabilidade

Liga cada requisito à sua origem, à modelagem, à implementação e aos testes.

- **Para frente:** requisito → código → teste.
- **Para trás:** teste → código → requisito → stakeholder.

Os IDs de teste (CT-…) estão nos nomes dos testes automatizados e no [catálogo de casos de teste](../testes/casos-de-teste.md). O resultado de cada um está em [testes/evidencias/relatorio-testes.md](../testes/evidencias/relatorio-testes.md).

## 7.1 Requisitos funcionais

| Req. | Origem | História | Modelagem | Implementação (código) | Interface | Testes | Status |
| --- | --- | --- | --- | --- | --- | --- | --- |
| RF-01 | SH-03, SH-01 · Entrevista | US-01 | UC-02 · [Atividades 6.1](../modelagem/06-diagrama-de-atividades.md) · [Seq. 09](../modelagem/09-sequencia-agendar-horario.md) | `AgendaServico.horariosLivres()`, `agendar()` | app: **Agendar** → **Confirmar** · `POST /api/agendamentos` | CT-01.1–01.9, APP-E2E.4, APP-E2E.5 | ✅ |
| RF-02 | SH-01, SH-02 · Entrevista | US-02 | UC-03 · [Seq. 09](../modelagem/09-sequencia-agendar-horario.md) · [DER: índice único](../modelagem/07-modelo-de-dados.md) | `AgendamentoRepositorio.existeConflito()`, transação em `banco.js`, índice `ux_agendamento_barbeiro_inicio_ativo` | Mensagem "horário não está mais disponível" | CT-02.1–02.6, CT-11.3, APP-E2E.4 | ✅ |
| RF-03 | SH-01, SH-03 · Entrevista + Observação | US-03a | UC-04, UC-05 · [Seq. 04](../modelagem/04-sequencia-lembrete-whatsapp.puml) · [Estados 05](../modelagem/05-estados-agendamento.puml) · [Atividades 6.2](../modelagem/06-diagrama-de-atividades.md) | `LembreteServico.enviarLembretes()`, `processarResposta()`, `jobs/agendador.js` | WhatsApp (simulador) · `POST /api/webhooks/whatsapp` | CT-03.1–03.9, APP-E2E.7, CT-SIS.1 | ✅ |
| RF-04 | SH-01, SH-03 · Negociação | US-03b | UC-06 · [Seq. 04](../modelagem/04-sequencia-lembrete-whatsapp.puml) · [Estados 05](../modelagem/05-estados-agendamento.puml) | `LembreteServico.liberarNaoConfirmados()` | Aviso ao barbeiro pelo WhatsApp | CT-04.1–04.3, CT-SIS.1 | ✅ |
| RF-05 | SH-01, SH-02 · Entrevista | US-04 | UC-09 · [Estados 05](../modelagem/05-estados-agendamento.puml) | `EquipeServico.registrarAtendimento()`, `calcularComissao()` | app (equipe): Agenda → **Atendido** | CT-05.1–05.5, CT-U03, APP-N08 | ✅ |
| RF-06 | SH-01, SH-02 · Entrevista | US-05 | UC-10 · [Atividades 6.3](../modelagem/06-diagrama-de-atividades.md) | `EquipeServico.fechamentoDoDia()`, `AtendimentoRepositorio.listarDoDia()` | app (equipe): **Fechamento** | CT-06.1–06.3, APP-E2E.11, CT-SIS.1 | ✅ |
| RF-07 | SH-01, SH-05 · Entrevista | US-06 | UC-12 | `BarbeariaServico.configurarVisual()`, `criarTema()` (app) | app (equipe): **Aparência** | CT-07.1–07.4, CT-RNF03.7, APP-E2E.12 | ✅ |
| RF-08 | SH-05, SH-06 · Observação + Negociação | US-07 | UC-01 · [Atividades 6.1](../modelagem/06-diagrama-de-atividades.md) | `AutenticacaoServico.solicitarCodigo()`, `verificarCodigo()` | app: tela de **login** | CT-08.1–08.11, APP-E2E.3 | ✅ |
| RF-09 | SH-02, SH-01 · Observação | US-08 | UC-08 | `EquipeServico.agendaDoDia()` | app (equipe): **Agenda** | CT-09.1–09.4, APP-E2E.13, APP-E2E.10 | ✅ |
| RF-10 | SH-01 · Negociação | US-09 | UC-11 | `EquipeServico.historicoDeFaltas()`, `AgendamentoRepositorio.resumoFaltasPorCliente()` | app (equipe): **Faltas** | CT-10.1–10.4, APP-E2E.11 | ✅ |
| RF-11 | SH-04 · Modelagem (UC-07) | US-10 | UC-07 · [Descrição](../modelagem/02-descricao-caso-de-uso.md#uc-07--fazer-encaixe) | `AgendaServico.encaixar()` | app (equipe): **Encaixe** | CT-11.1–11.4, CT-RNF03.6 | ✅ |
| RF-12 | SH-03 · Modelagem (estados) | US-11 | UC-13 · [Estados 05](../modelagem/05-estados-agendamento.puml) | `AgendaServico.cancelarPeloCliente()`, `processarResposta()` | app: **Horários** → **Cancelar** | CT-12.1–12.4, CT-03.5, APP-E2E.6 | ✅ |
| RF-13 | SH-01 · Modelagem (estados) | US-12 | UC-14 · [Estados 05](../modelagem/05-estados-agendamento.puml) | `EquipeServico.registrarFalta()` | app (equipe): Agenda → **Faltou** | CT-13.1–13.3, CT-SIS.1 | ✅ |

## 7.2 Requisitos não funcionais, de domínio e regras de negócio

| Req. | Modelagem | Implementação | Testes | Status |
| --- | --- | --- | --- | --- |
| RNF-01 | [DER: índices](../modelagem/07-modelo-de-dados.md#índices-para-desempenho-rnf-01) | Índices em `schema.sql`; consultas por intervalo | CT-RNF01.1, CT-RNF01.3 (auto) · CT-RNF01.2 (manual) | ✅ servidor · ⏳ 4G |
| RNF-02 | [Implantação](../modelagem/10-arquitetura.md) | `GET /api/saude` | CT-RNF02.1 | ✅ endpoint · ⏳ medição mensal |
| RNF-03 | [DER: `barbearia_id` em tudo](../modelagem/07-modelo-de-dados.md) | Middleware `autenticar()`; filtros por `barbeariaId` | CT-RNF03.1–03.8, CT-08.5, CT-03.9 | ✅ |
| RNF-04 | UC-02 (3 telas) | app: login + **Agendar** + **Confirmar** | APP-E2E.5 (auto) · CT-RNF04.1 (10 usuários) | ✅ 3 telas · ⏳ usuários |
| RNF-05 | — | `autenticacaoServico.js`, `middlewares.js`; o app exibe tudo como texto | CT-RNF05.1–05.9, CT-08.4, CT-08.7 | ✅ |
| RNF-06 | [DER: SESSAO](../modelagem/07-modelo-de-dados.md) | `AutenticacaoServico.obterSessao()` | CT-RNF06.1–06.4 | ✅ |
| RNF-07 | [Seq. 09](../modelagem/09-sequencia-agendar-horario.md) | `criarTransacao()` + índice único | CT-02.4, CT-02.5 | ✅ |
| RNF-08 | [Seq. 04 (alt falha)](../modelagem/04-sequencia-lembrete-whatsapp.puml) · [Atividades 6.2](../modelagem/06-diagrama-de-atividades.md) | `try/catch` em `lembreteServico.js` e `agendador.js` | CT-RNF08.1–08.3, CT-U08 | ✅ |
| RNF-09 | [Classes 08](../modelagem/08-diagrama-de-classes.md) | Camadas; `regras.js`; injeção em `app.js` | Limite de cobertura no `package.json` | ✅ |
| RNF-10 | [DER](../modelagem/07-modelo-de-dados.md) | Multi-inquilino por `barbearia_id` | Testes com 2 barbearias; CT-DEMO.2 | ✅ |
| RNF-11 | [Implantação](../modelagem/10-arquitetura.md#102-diagrama-de-implantação) | `node:sqlite`; `package.json` (`engines`) | GitHub Actions (Ubuntu/Windows × Node 22/24) | ✅ (CI verde no GitHub Actions) |
| RNF-12 | — | `app_flutter` (um código para Android, iOS e web) | APP-N01–N14 (480 px) · APP-E2E (390 px) · CT-RNF12.1 (manual) | ✅ web · ⏳ Android/iPhone |
| RNF-13 | [Classes: CanalWhatsApp](../modelagem/08-diagrama-de-classes.md) · [Componentes](../modelagem/10-arquitetura.md) | `whatsappSimulado.js`; webhook com token | CT-03.8, CT-RNF08.* | ✅ |
| RNF-14 | — | `cores.js`; rótulos nos formulários | CT-U04, CT-07.3 | ✅ |
| RD-01 | [Modelo de domínio (nota)](../modelagem/03-modelo-dominio.puml) · [DER: CLIENTE](../modelagem/07-modelo-de-dados.md) | Tabela `cliente` | CT-RD01.1, CT-RD01.2 | ✅ |
| RD-02 | — | `normalizarTelefone()` | CT-U02 | ✅ |
| RD-03 | DER (`*_centavos`) | `dinheiro.js` | CT-U03 | ✅ |
| RD-04 | — | `tempo.js`, `relogio.js` | CT-U01 | ✅ |
| RD-05 | DER (`percentual_comissao`) | `calcularComissao()` | CT-U03, CT-05.* | ✅ |
| RD-07 | [Estados 05](../modelagem/05-estados-agendamento.puml) | `statusAgendamento.js` | CT-U06 | ✅ |
| RN-01 a RN-16 | Ver coluna "Onde está no código" em [04-regras-de-negocio.md](04-regras-de-negocio.md) | idem | idem | ✅ |

## 7.3 Aplicativo (Flutter): a interface do sistema

O app em [`app_flutter/`](../app_flutter/README.md) é a interface do sistema para clientes e equipe e usa a API do servidor (decisão D-08 da [arquitetura](08-arquitetura.md#83-decisões-de-arquitetura)), então implementa os requisitos com as regras do servidor. Os testes APP-* estão no [catálogo de casos de teste](../testes/casos-de-teste.md#4-testes-do-aplicativo-flutter).

| Req. | Tela do app | Código (Dart) | API usada | Testes |
| --- | --- | --- | --- | --- |
| RF-08 / RD-01 | **Login** (cliente ou equipe): celular e código, sem CPF e sem senha | `telas/login_tela.dart`, `login_widget.dart` | `POST …/auth/codigo`, `…/auth/verificar` | APP-N01, APP-N14, APP-A07, APP-D01, APP-E2E.2, APP-E2E.3 |
| RF-01, RNF-04 | Aba **Agendar** → Confirmar (login + 2 telas) | `telas/cliente/agendar_aba.dart`, `confirmar_tela.dart` | `GET …/horarios`, `POST /agendamentos` | APP-N03, APP-A02, APP-E2E.4, APP-E2E.5 |
| RF-02 / RN-01 | Horário ocupado não aparece; conflito volta à escolha | `confirmar_tela.dart` | resposta 409 `HORARIO_OCUPADO` | APP-N06, APP-A03, APP-D03 |
| RF-05 | Agenda → **Atendido** (valor) | `telas/equipe/abas.dart` | `POST …/atendimento` | APP-N08, APP-A05, APP-D07 |
| RF-06 | Aba **Fechamento** | `abas.dart` | `GET /painel/fechamento` | APP-N08, APP-A06, APP-E2E.11 |
| RF-07 | Aba **Aparência**; tema do app inteiro | `abas.dart`, `tema.dart` | `PUT /painel/aparencia` | APP-N10, APP-E2E.12 |
| RF-09 / RN-14 | Abas do painel por perfil | `painel_tela.dart` | `GET /painel/agenda` | APP-N07, APP-D06, APP-E2E.10, APP-E2E.13 |
| RF-10 / RN-12 | Aba **Faltas** | `abas.dart` | `GET /painel/faltas` | APP-N08, APP-A06, APP-E2E.11 |
| RF-11 | Aba **Encaixe** | `abas.dart` | `POST /painel/encaixes` | APP-N09, APP-D08 |
| RF-12 | Aba **Horários** → **Cancelar** | `telas/cliente/horarios_aba.dart` | `POST /agendamentos/:id/cancelar` | APP-N05, APP-D05, APP-E2E.6 |
| RF-13 | Agenda → **Faltou** | `abas.dart` | `POST …/falta` | APP-D07 |
| RNF-06 | Login salvo; sessão vencida volta ao login; sair | `estado.dart`, `perfil_aba.dart` | `GET /eu` | APP-N04, APP-N11, APP-N12, APP-E2E.8 |
| RNF-08 | Servidor fora do ar → modo demonstração | `abertura_tela.dart`, `demo_repositorio.dart` | — | APP-N02, APP-A04, APP-E2E.14 |
| RF-03 / RF-04 | **Simulador de WhatsApp**: lembrete 24h antes, resposta SIM/NÃO, relógio adiantado | `telas/whatsapp_tela.dart`, `dados/simulador_whatsapp.dart` | `/api/demo/whatsapp`, `/api/demo/rotinas/executar` | APP-A08, APP-E2E.7 |
| RNF-10 | Escolha entre as barbearias do servidor | `escolher_barbearia_tela.dart` | `GET /barbearias` | APP-E2E.1 |
| RNF-13 | Acesso à API de outra origem | `api_repositorio.dart` | CORS | CT-RNF13.1, CT-RNF13.2 |
| Conteúdo interdisciplinar | Assuntos das disciplinas como funcionalidades: várias barbearias no mesmo servidor (SaaS), **Testar conexão** (tempo de resposta e protocolo), modo demonstração quando o servidor cai | `telas/escolher_barbearia_tela.dart`, `telas/configuracoes_tela.dart`, `estado.dart` | `GET /saude` (tempo de resposta) | APP-N13, APP-E2E.9 |

## 7.4 Cobertura da rastreabilidade

| Indicador | Resultado |
| --- | --- |
| Requisitos funcionais com teste automatizado | **13 de 13 (100%)** |
| RNF com verificação automatizada | 14 de 14 (100%), sendo 4 com parte manual ainda pendente (RNF-01 em 4G, RNF-02 em produção, RNF-04 com usuários, RNF-12 em celular Android e iPhone) |
| Histórias de usuário implementadas | 13 de 13 (US-01 a US-12, com US-03 dividida em a/b) |
| Casos de uso do diagrama implementados | 14 de 14 |
