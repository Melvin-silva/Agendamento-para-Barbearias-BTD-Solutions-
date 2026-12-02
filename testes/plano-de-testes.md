# Plano de testes

> Sistema de Agendamento para Barbearias — BTD Solutions · Versão 1.0
> Estrutura baseada na ISO/IEC/IEEE 29119-3 (documentação de teste), simplificada para o projeto.

## 1. Objetivo

Verificar que o sistema atende aos requisitos funcionais (RF-01 a RF-13), às regras de negócio (RN-01 a RN-16), aos requisitos de domínio (RD) e aos requisitos não funcionais (RNF-01 a RNF-14). Também gerar evidências reproduzíveis dessa verificação para a entrega.

## 2. Escopo

| Dentro do escopo | Fora do escopo |
| --- | --- |
| API REST, regras de negócio, banco de dados, rotina de lembretes, app Flutter (telas do cliente e da equipe, simulador de WhatsApp) | Integração real com a API do WhatsApp (simulada — RES-03) |
| Segurança: isolamento entre barbearias, login, sessões, entradas maliciosas | Teste de invasão profissional |
| Desempenho do servidor com 500 agendamentos/mês | Teste de carga com milhares de usuários simultâneos |
| Portabilidade em Windows e Linux, Node 22 e 24 | macOS (sem máquina disponível; coberto por ser Node puro) |

## 3. Itens de teste

| Item | Local |
| --- | --- |
| Código-fonte | Servidor em [`src/`](../src) e app em [`app_flutter/`](../app_flutter) |
| Requisitos | [`docs/02`](../docs/02-requisitos-funcionais.md) a [`docs/06`](../docs/06-historias-de-usuario.md) |
| Modelagem usada como oráculo (resultado esperado) | Máquina de estados ([05](../modelagem/05-estados-agendamento.puml)) e sequências ([04](../modelagem/04-sequencia-lembrete-whatsapp.puml), [09](../modelagem/09-sequencia-agendar-horario.md)) |

## 4. Estratégia (níveis e tipos de teste)

| Nível / tipo | O que verifica | Técnica de projeto dos casos | Ferramenta | Pasta | Automação |
| --- | --- | --- | --- | --- | --- |
| **Unidade** | Funções puras: tempo, telefone, comissão, contraste, máquina de estados, interpretação de respostas | Partição de equivalência e análise de valor limite (ex.: 4 vs 5 minutos, 2h exatas, 100%) | Jest | `automatizados/unidade` | ✅ |
| **Integração (API + banco)** | Cada RF pela API, com banco SQLite em memória e relógio parado | Critérios de aceitação Gherkin → casos; tabela de decisão de perfis (RN-14); transição de estados | Jest + Supertest | `automatizados/integracao` | ✅ |
| **Segurança** | Isolamento entre barbearias, cabeçalhos, injeção, XSS, sessões | Casos de abuso (o que um usuário mal-intencionado tentaria) | Jest + Supertest | `automatizados/seguranca` | ✅ |
| **Desempenho** | RNF-01 no servidor | Medição de 200 repetições, percentil 95 | Jest + `perf_hooks` | `automatizados/desempenho` | ✅ |
| **Sistema** | Um dia inteiro da barbearia de ponta a ponta pela API | Cenário baseado nas histórias US-01 a US-12 | Jest + Supertest | `automatizados/sistema` | ✅ |
| **Mutação** | A qualidade dos próprios testes: eles pegam defeitos introduzidos de propósito? | 7 mutantes em regras críticas | Script próprio | `mutacao.js` | ✅ (`npm run mutacao`) |
| **App Flutter: unidade, API e widget** | Regras em Dart, chamadas à API (servidor simulado), modo offline e todas as telas | Mesmos valores dos testes do servidor; um roteiro por fluxo | `flutter_test`, `http/testing` | `app_flutter/test` | ✅ (`flutter test`) |
| **Ponta a ponta pela interface** | App Flutter (versão web) no navegador, ligado ao servidor de verdade; confere no banco o que foi gravado; lembrete pelo simulador de WhatsApp; servidor desligado → modo offline | Roteiro de uso dos perfis | Puppeteer-core + Edge | `e2e/app.e2e.js` | ✅ (`npm run teste:e2e`) |
| **App Flutter: análise estática** | Código Dart sem avisos | Regras recomendadas `flutter_lints` | `flutter analyze` | `app_flutter` | ✅ |
| **Aceitação / usabilidade** | RNF-04 com 10 usuários reais; RNF-01 em celular 4G; RNF-12 em celular Android e iPhone | Roteiro de tarefas cronometradas | Manual | [casos-de-teste.md](casos-de-teste.md#3-casos-de-teste-manuais) | ⏳ Planejado |

**Isolamento dos testes:** cada teste cria o próprio banco em memória, com um cenário fixo de duas barbearias (Alfa e Beta). O relógio fica parado em 01/12/2026 10:00 (terça-feira). Assim os testes não dependem da data em que rodam nem uns dos outros ([apoio/contexto.js](automatizados/apoio/contexto.js)).

## 5. Critérios

| Critério | Definição |
| --- | --- |
| **Entrada** | Requisito com critério de aceitação escrito (DoR); código compilando; `npm install` concluído |
| **Aprovação de um caso** | Resultado obtido igual ao esperado em todas as verificações (`expect`) |
| **Saída (fim dos testes)** | 100% dos casos automatizados passando; cobertura ≥ 85% de linhas e ≥ 75% de desvios; 0 defeitos de severidade alta ou média em aberto; escore de mutação ≥ 80% |
| **Suspensão** | Falha de ambiente (banco, Node) que impeça a execução; volta quando o ambiente for corrigido |

## 6. Ambiente

| Item | Configuração |
| --- | --- |
| Máquina local | Windows 10 Pro (x64), Node.js 24.19, Microsoft Edge 158 |
| Integração contínua | GitHub Actions: Ubuntu e Windows × Node 22 e 24, mais um job do app Flutter ([workflow](../.github/workflows/testes.yml)) |
| App Flutter | Flutter 3.50.1 · Dart 3.14.0; capturas no Edge com tela de 390 px |
| Banco | SQLite em memória (um banco novo por teste) |
| Dados de teste | Cenário fixo em [contexto.js](automatizados/apoio/contexto.js); dados de demonstração em [seed.js](../src/db/seed.js) |

## 7. Como executar

```bash
npm install
npm test                 # todos os testes automatizados
npm run test:cobertura   # com relatório de cobertura
npm run mutacao          # teste de mutação
npm run evidencias       # roda tudo com cobertura e grava as evidências em testes/evidencias

cd app_flutter           # app móvel (precisa do Flutter 3.50+)
flutter analyze
flutter test
flutter build web --dart-define=SERVIDOR=http://localhost:3200
cd ..
npm run teste:e2e -- app_flutter/build/web   # ponta a ponta: app + servidor real (precisa de Edge ou Chrome)
```

## 8. Papéis e responsabilidades

| Integrante | Responsabilidade principal |
| --- | --- |
| Diego Henrique | Requisitos e critérios de aceitação (oráculo dos testes); casos manuais de aceitação |
| Melvin Silva | Implementação e testes de unidade/integração |
| Adriano Augusto | Plano de testes, testes de sistema, ponta a ponta, desempenho e métricas |

## 9. Riscos de teste

| Risco | Impacto | Mitigação |
| --- | --- | --- |
| Regras que dependem de hora (24h, 2h, 5 min) darem resultado diferente conforme o horário de execução | Testes instáveis | Relógio injetado e parado em data fixa |
| WhatsApp real indisponível para teste | RF-03/RF-04 sem verificação | Adaptador simulado + testes de falha (RNF-08) |
| Teste com usuários reais não ficar pronto até a entrega | RNF-04 sem validação final | Medição automática de telas no ponta a ponta; roteiro manual pronto |
| Diferença entre Windows e Linux | Falha só em produção | Matriz de integração contínua |

## 10. Entregáveis

| Entregável | Local |
| --- | --- |
| Plano de testes | este arquivo |
| Casos de teste | [casos-de-teste.md](casos-de-teste.md) |
| Código dos testes automatizados | [automatizados/](automatizados), [e2e/](e2e) |
| Evidências de execução | [evidencias/](evidencias) |
| Métricas de qualidade | [metricas-de-qualidade.md](metricas-de-qualidade.md) |
