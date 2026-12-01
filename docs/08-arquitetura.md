# 8. Arquitetura e decisões técnicas

> Diagramas de componentes e de classes: [modelagem/10-arquitetura.md](../modelagem/10-arquitetura.md) e [modelagem/08-diagrama-de-classes.md](../modelagem/08-diagrama-de-classes.md).

## 8.1 Visão geral

Um **aplicativo Flutter** (a interface) e um **servidor** Node.js em camadas, num único processo, que expõe a API REST:

| Camada | Pasta | Responsabilidade |
| --- | --- | --- |
| Apresentação (app) | `app_flutter` | Aplicativo Flutter/Dart do cliente e da equipe: login, área do cliente com abas, painel da equipe, simulador de WhatsApp e "Por dentro do app". Conversa com o servidor só pela API REST; sem servidor, entra em modo demonstração (ver D-08). |
| Web (API REST) | `src/web` | Rotas Express, autenticação, permissões por perfil, cabeçalhos de segurança e tradução de erros para HTTP. Não tem regra de negócio. |
| Serviços (regras de negócio) | `src/servicos`, `src/dominio` | Casos de uso: agendar, lembrar, liberar, registrar atendimento etc. Parâmetros das regras em `src/dominio/regras.js`, máquina de estados em `src/dominio/statusAgendamento.js`. |
| Repositórios (dados) | `src/repositorios` | Todo o SQL do sistema, sempre parametrizado e sempre filtrado pela barbearia. |
| Banco | `src/db` | SQLite (arquivo `dados/barbearia.db`), schema em `schema.sql`. |
| Integrações | `src/integracoes` | Adaptador de WhatsApp (simulado nesta versão). |
| Tarefas programadas | `src/jobs` | Rotina que roda a cada minuto: lembretes (RF-03) e liberação (RF-04). |

A montagem das peças fica em [src/app.js](../src/app.js): banco, relógio e WhatsApp são **recebidos de fora**. É isso que permite aos testes usar um banco em memória, um relógio parado numa data fixa e um WhatsApp que falha de propósito (RNF-09).

## 8.2 Tecnologias

| Tecnologia | Uso | Por quê |
| --- | --- | --- |
| Node.js 22.13+ | Servidor | Leve, roda em Windows, Linux e macOS; JavaScript tem bom suporte a testes |
| `node:sqlite` (SQLite 3 embutido no Node) | Banco de dados | Não precisa instalar servidor de banco nem compilar dependência nativa (RNF-11) |
| Express 5 | API REST | Simples e muito conhecido |
| Jest + Supertest | Testes de unidade, integração, segurança, desempenho e sistema | Padrão de mercado em JavaScript; mede cobertura |
| Puppeteer-core + Edge/Chrome | Teste de ponta a ponta do app (versão web) com o servidor real, com capturas de tela | Usa o navegador já instalado, sem baixar outro |
| GitHub Actions | Integração contínua | Roda os testes a cada envio, em Linux e Windows |
| Flutter 3.50 / Dart 3.14 | Interface do sistema (`app_flutter`) | Um código só para Android, iOS e navegador; exigido pela disciplina de Dispositivos Móveis |

## 8.3 Decisões de arquitetura

| # | Decisão | Alternativas consideradas | Motivo |
| --- | --- | --- | --- |
| D-01 | Uma base de dados para todas as barbearias, com `barbearia_id` em todas as tabelas (multi-inquilino) | Um banco por barbearia | RNF-10: nova barbearia sem mudar código. O isolamento (RNF-03) é garantido porque a barbearia das rotas autenticadas vem da sessão e toda consulta filtra por ela. |
| D-02 | Conflito de horário verificado dentro de transação `BEGIN IMMEDIATE`, mais um índice único parcial no banco | Só checar antes de gravar | RNF-07: impede duplicidade mesmo com pedidos simultâneos ou com vários processos. |
| D-03 | Datas como texto local `AAAA-MM-DD HH:MM` | Guardar em UTC | A regra de negócio é toda em horário local da barbearia; o Brasil não tem horário de verão (RD-04). Comparação de texto já ordena corretamente. |
| D-04 | Dinheiro em centavos inteiros | Número decimal | RD-03: evita erro de arredondamento no fechamento. |
| D-05 | WhatsApp atrás de um adaptador | Chamar a API direto no serviço | RES-03 (custo zero) e RNF-13: hoje simulado, amanhã a API oficial, sem mexer nas regras. |
| D-06 | Login sem senha (código por WhatsApp) também para a equipe | Usuário e senha para a equipe | Um mecanismo só, sem senha para esquecer ou vazar; o celular já identifica o barbeiro. |
| D-07 | Relógio injetável e "modo demonstração" que adianta o relógio | `new Date()` espalhado pelo código | Testar as regras de 24h e 2h sem esperar o tempo passar; demonstrar o lembrete em sala. |
| D-08 | App Flutter consome a API REST do servidor; se o servidor estiver fora do ar, oferece um modo demonstração offline | Só dados locais no app; ou só online | O app é só a interface: as regras e os dados ficam no servidor, iguais para todas as barbearias. O modo offline garante que o app abra na avaliação mesmo sem servidor; ele usa o mesmo contrato (`Repositorio`) e as mesmas regras e mensagens de erro da API, testadas com os mesmos valores dos testes do servidor. A API libera CORS (`ORIGENS_PERMITIDAS`) porque o login é por token, não por cookie. |

## 8.4 Estrutura de pastas do código

```
src/
├── server.js              # ponto de entrada (npm start)
├── app.js                 # monta repositórios → serviços → rotas
├── config.js              # variáveis de ambiente
├── erros.js               # erros de negócio → HTTP
├── db/                    # schema.sql, abertura do banco, dados de demonstração
├── dominio/               # regras (parâmetros), máquina de estados, validações, DTOs
├── repositorios/          # acesso ao banco (SQL)
├── servicos/              # regras de negócio (casos de uso)
├── integracoes/           # adaptador de WhatsApp
├── jobs/                  # tarefa programada (lembretes e liberação)
├── utils/                 # tempo, telefone, dinheiro, cores, relógio
└── web/                   # rotas e middlewares Express (a API)

app_flutter/               # o app: interface do sistema (ver app_flutter/README.md)
├── lib/dados/             # contrato Repositorio: ApiRepositorio (servidor) e DemoRepositorio (offline)
├── lib/telas/             # login, cliente, equipe, simulador de WhatsApp e "Por dentro do app"
└── test/                  # testes de regras, API e telas
```

## 8.5 Configuração (variáveis de ambiente)

| Variável | Padrão | Para que serve |
| --- | --- | --- |
| `PORT` | `3000` | Porta HTTP |
| `CAMINHO_BANCO` | `dados/barbearia.db` | Arquivo do banco SQLite |
| `FUSO_HORARIO` | `America/Recife` | Fuso usado em "agora" (RD-04) |
| `MODO_DEMONSTRACAO` | `true` fora de produção | Mostra o código de acesso no app e libera o simulador de WhatsApp (rotas `/api/demo`) |
| `WHATSAPP_WEBHOOK_TOKEN` | `token-de-desenvolvimento` | Token exigido no webhook do WhatsApp |
| `INTERVALO_AGENDADOR_MS` | `60000` | Intervalo da rotina de lembretes |
| `ORIGENS_PERMITIDAS` | `*` | Origens que podem chamar a API pelo navegador (ex.: o app Flutter rodando no navegador); lista separada por vírgula |
| `NODE_ENV` | — | Com `production`, o modo demonstração desliga por padrão |
