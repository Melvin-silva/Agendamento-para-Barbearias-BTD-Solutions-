# Agendamento para Barbearias — BTD Solutions

[![Testes](https://github.com/Melvin-silva/Agendamento-para-Barbearias-BTD-Solutions-/actions/workflows/testes.yml/badge.svg)](https://github.com/Melvin-silva/Agendamento-para-Barbearias-BTD-Solutions-/actions/workflows/testes.yml)

Sistema de agendamento para pequenas barbearias: um **aplicativo em Flutter** para clientes e equipe, ligado a um **servidor com API REST e banco de dados**.

- O cliente marca horário pelo celular em 3 telas, sem cadastro longo e sem CPF.
- O sistema impede marcações duplicadas.
- O sistema manda um lembrete pelo WhatsApp 24h antes, pedindo confirmação, e libera o horário que não for confirmado até 2h antes.
- A equipe tem agenda por perfil, encaixe, registro de atendimento e de falta, fechamento do dia com comissão e histórico de faltas.
- Várias barbearias usam o mesmo sistema, cada uma com seus dados isolados e com o próprio logo e cores.
- O cliente e a equipe usam o **aplicativo em Flutter** ([`app_flutter/`](app_flutter/README.md)): login, área do cliente com abas (início, agendar, horários, perfil), painel da equipe, servidor e conexão (com teste de conexão) e simulador de WhatsApp. Sem servidor, o app funciona em modo demonstração.

**Projeto Integrador — Engenharia e Qualidade de Software (ADSM04A)**
FICR · 2026.2 · Prof. Ronierison Maciel

## Equipe

| Integrante | GitHub |
| --- | --- |
| Diego Henrique | [@DiegoHOMoraes](https://github.com/DiegoHOMoraes) |
| Melvin Silva | [@Melvin-silva](https://github.com/Melvin-silva) |
| Adriano Augusto | [@augustoadriano021](https://github.com/augustoadriano021) |

## Índice dos artefatos

| Item do enunciado | Onde está |
| --- | --- |
| **1. Modelagem do sistema** | [`/modelagem`](modelagem/README.md) |
| — Casos de uso | [Diagrama](modelagem/01-casos-de-uso.puml) · [descrições UC-02, UC-07, UC-09](modelagem/02-descricao-caso-de-uso.md) |
| — Classes | [Modelo de domínio](modelagem/03-modelo-dominio.puml) · [classes da implementação](modelagem/08-diagrama-de-classes.md) |
| — Sequência | [Lembrete pelo WhatsApp](modelagem/04-sequencia-lembrete-whatsapp.puml) · [Agendar horário](modelagem/09-sequencia-agendar-horario.md) |
| — Atividades | [Agendar, rotina de lembretes, fechamento](modelagem/06-diagrama-de-atividades.md) |
| — Estados | [Ciclo de vida do agendamento](modelagem/05-estados-agendamento.puml) |
| — Modelo de dados (DER + modelo lógico) | [07-modelo-de-dados.md](modelagem/07-modelo-de-dados.md) · SQL em [src/db/schema.sql](src/db/schema.sql) |
| — Componentes e implantação | [10-arquitetura.md](modelagem/10-arquitetura.md) |
| **2. Requisitos funcionais** (RF-01 a RF-13, com prioridade e critérios de aceitação) | [docs/02-requisitos-funcionais.md](docs/02-requisitos-funcionais.md) |
| **3. Requisitos não funcionais** (RNF-01 a RNF-14, ligados à ISO/IEC 25010) | [docs/03-requisitos-nao-funcionais.md](docs/03-requisitos-nao-funcionais.md) |
| **4. Demais requisitos** | |
| — Regras de negócio (RN-01 a RN-16) | [docs/04-regras-de-negocio.md](docs/04-regras-de-negocio.md) |
| — Requisitos de domínio, restrições, premissas e pendências | [docs/05-requisitos-de-dominio-e-restricoes.md](docs/05-requisitos-de-dominio-e-restricoes.md) |
| — Histórias de usuário (INVEST, MoSCoW, DoR, DoD) | [docs/06-historias-de-usuario.md](docs/06-historias-de-usuario.md) |
| — Matriz de rastreabilidade (requisitos ↔ modelagem ↔ código ↔ testes) | [docs/07-matriz-de-rastreabilidade.md](docs/07-matriz-de-rastreabilidade.md) |
| — Visão do problema e stakeholders | [docs/01-visao-e-stakeholders.md](docs/01-visao-e-stakeholders.md) |
| **5. Artefatos de qualidade** | [`/testes`](testes) |
| — Plano de testes | [testes/plano-de-testes.md](testes/plano-de-testes.md) |
| — Casos de teste | [testes/casos-de-teste.md](testes/casos-de-teste.md) |
| — Evidências de execução (relatório, cobertura, desempenho, capturas de tela) | [testes/evidencias](testes/evidencias/README.md) |
| — Métricas de qualidade | [testes/metricas-de-qualidade.md](testes/metricas-de-qualidade.md) |
| **6. Código-fonte** | Servidor (API REST, regras e banco): [`/src`](src) · arquitetura em [docs/08-arquitetura.md](docs/08-arquitetura.md) · API em [docs/09-api.md](docs/09-api.md) |
| — Aplicativo (interface do sistema, Flutter/Dart) | [`/app_flutter`](app_flutter/README.md): telas do cliente e da equipe, testes e capturas de tela |

## Resultado da qualidade (resumo)

| Indicador | Resultado |
| --- | --- |
| Testes automatizados | **180 de 180 passando** |
| Teste ponta a ponta pelo app (com o servidor real) | **15 de 15 passando** |
| Cobertura de código | **98,2% das linhas**, 92,6% dos desvios |
| Requisitos funcionais com teste | **13 de 13** |
| Escore de mutação | **100%** (6 de 6 defeitos introduzidos foram detectados) |
| Agenda do dia com 500 agendamentos/mês | **p95 ≈ 8 ms** no servidor (meta: 2 s no celular) |
| Testes do app Flutter | **38 de 38 passando** · análise estática sem problemas |

Detalhes em [testes/metricas-de-qualidade.md](testes/metricas-de-qualidade.md).

## Como executar

**Pré-requisitos:** [Node.js](https://nodejs.org) **22.13 ou mais novo** (servidor) e [Flutter](https://docs.flutter.dev/get-started/install) **3.50 ou mais novo** (app). Não precisa instalar banco de dados: o SQLite já vem no Node.

**1. Ligar o servidor**

```bash
git clone https://github.com/Melvin-silva/Agendamento-para-Barbearias-BTD-Solutions-.git
cd Agendamento-para-Barbearias-BTD-Solutions-
npm install
npm start          # API em http://localhost:3000/api
```

**2. Abrir o app** (em outro terminal)

```bash
cd app_flutter
flutter pub get
flutter run -d edge          # ou -d chrome, ou um emulador/celular Android
```

No emulador Android o app procura o servidor em `http://10.0.2.2:3000`; num celular de verdade, troque o endereço na tela de login (**Servidor**). Detalhes em [app_flutter/README.md](app_flutter/README.md).

Na primeira execução o servidor cria o banco `dados/barbearia.db` com **dados de demonstração** (fictícios): duas barbearias, **Barbearia do Cauã** e **Navalha de Ouro**, escolhidas na primeira tela do app. Para recriar os dados: `npm run seed`.

### Acessos de demonstração

Em **modo demonstração** (padrão fora de produção), o código de acesso aparece na própria tela do app e também no simulador de WhatsApp.

| Perfil | Celular (Barbearia do Cauã) |
| --- | --- |
| Dono — Ricardo Lima | (81) 90000-0001 |
| Barbeiro — Cauã Silva | (81) 90000-0002 |
| Barbeiro — Rafael Costa | (81) 90000-0003 |
| Atendente — Júlia Santos | (81) 90000-0004 |
| Cliente — Marcos Oliveira | (81) 91111-0001 |
| Cliente novo | qualquer celular válido, ex.: (81) 98888-7777 |

**Para demonstrar o lembrete e a liberação sem esperar 24h**, no app abra **Perfil → Simulador de WhatsApp** (ou o menu da equipe):

1. Toque em **+22 h** e depois em **Rodar lembretes**.
2. Na conversa do cliente, toque em **Responder SIM** ou **Responder NÃO**.
3. Para ver a liberação, avance o relógio até faltarem menos de 2h para o horário de alguém que não respondeu e rode os lembretes de novo. No fim, toque em **Horário real**.

### Configuração

Variáveis de ambiente opcionais (`PORT`, `CAMINHO_BANCO`, `FUSO_HORARIO`, `MODO_DEMONSTRACAO`, `WHATSAPP_WEBHOOK_TOKEN`) em [docs/08-arquitetura.md](docs/08-arquitetura.md#85-configuração-variáveis-de-ambiente).

## Como testar

```bash
npm test                 # 180 testes automatizados (unidade, integração, segurança, desempenho, sistema)
npm run test:cobertura   # com cobertura de código
npm run teste:e2e -- app_flutter/build/web   # app + servidor real no Edge, com capturas (antes: cd app_flutter && flutter build web --dart-define=SERVIDOR=http://localhost:3200)
npm run mutacao          # teste de mutação
npm run evidencias       # roda tudo e grava as evidências em testes/evidencias
```

Os testes também rodam automaticamente no **GitHub Actions** a cada envio (Ubuntu e Windows, Node 22 e 24).

## Estrutura do repositório

```
.
├── docs/                 # requisitos e documentação (RF, RNF, RN, RD, histórias, matriz, arquitetura, API)
├── modelagem/            # diagramas UML e modelo de dados
├── src/                  # código-fonte (servidor Node.js + telas)
│   ├── db/               #   schema SQL, banco e dados de demonstração
│   ├── dominio/          #   regras, máquina de estados, validações
│   ├── repositorios/     #   acesso ao banco
│   ├── servicos/         #   regras de negócio
│   ├── integracoes/      #   WhatsApp (simulado)
│   ├── jobs/             #   rotina de lembretes
│   └── web/              #   rotas da API e segurança
├── app_flutter/          # aplicativo em Flutter: a interface do sistema (cliente e equipe)
├── testes/               # plano, casos, métricas, testes automatizados e evidências
│   ├── automatizados/    #   unidade, integração, segurança, desempenho, sistema
│   ├── e2e/              #   teste ponta a ponta do app com o servidor real
│   └── evidencias/       #   resultados gerados pelos testes
└── .github/workflows/    # integração contínua
```

## Tecnologias

Flutter 3.50 / Dart 3.14 (app) · Node.js 22+ · Express 5 · SQLite (`node:sqlite`) · Jest · Supertest · Puppeteer-core · GitHub Actions
