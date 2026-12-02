# Métricas de qualidade

> Medição de 30/11/2026 (Windows 10, Node 24.19, Edge 158). Para medir de novo: `npm run evidencias`, `npm run teste:e2e` e `npm run mutacao`.
> Cada métrica tem **meta**, **resultado** e a **evidência** de onde o número saiu.

## 1. Painel

| # | Métrica | Fórmula / como mede | Meta | Resultado | Situação | Evidência |
| --- | --- | --- | --- | --- | --- | --- |
| M-01 | Taxa de aprovação dos testes automatizados | aprovados ÷ executados | 100% | **180 / 180 = 100%** | ✅ | [relatorio-testes.md](evidencias/relatorio-testes.md) |
| M-02 | Verificações pela interface aprovadas (app + servidor real) | aprovadas ÷ executadas | 100% | **15 / 15 = 100%** | ✅ | [e2e-app.json](../app_flutter/capturas/e2e-app.json), [capturas](../app_flutter/capturas) |
| M-03 | Cobertura de linhas | linhas executadas pelos testes ÷ linhas de código | ≥ 85% | **98,19%** (761/775) | ✅ | [cobertura.txt](evidencias/cobertura.txt) |
| M-04 | Cobertura de desvios (branches) | caminhos de `if`/`?:` testados ÷ total | ≥ 75% | **92,6%** (377/407) | ✅ | [cobertura.txt](evidencias/cobertura.txt) |
| M-05 | Cobertura de funções | funções chamadas nos testes ÷ total | ≥ 85% | **99,58%** | ✅ | [cobertura-resumo.json](evidencias/cobertura-resumo.json) |
| M-06 | Cobertura de requisitos funcionais | RF com ao menos 1 teste ÷ total de RF | 100% | **13 / 13 = 100%** | ✅ | [matriz](../docs/07-matriz-de-rastreabilidade.md) |
| M-07 | Cobertura de requisitos não funcionais | RNF com verificação ÷ total | 100% | **14 / 14 = 100%** (4 com parte manual pendente) | ⚠️ | [matriz](../docs/07-matriz-de-rastreabilidade.md#72-requisitos-não-funcionais-de-domínio-e-regras-de-negócio) |
| M-08 | Cobertura dos critérios de aceitação | cenários Gherkin com teste ÷ total | 100% | **100%** | ✅ | [casos-de-teste.md](casos-de-teste.md) |
| M-09 | Escore de mutação | mutantes mortos ÷ (mutantes − equivalentes) | ≥ 80% | **6 / 6 = 100%** (1 equivalente) | ✅ | [mutacao.json](evidencias/mutacao.json) |
| M-10 | Tempo de resposta da agenda do dia (p95, servidor) | percentil 95 de 200 requisições com 500 agendamentos/mês | < 200 ms | **7,9 ms** (média 5,6 ms) | ✅ | [desempenho.json](evidencias/desempenho.json) |
| M-11 | Tempo de resposta dos horários livres (p95) | idem | < 200 ms | **5,4 ms** | ✅ | [desempenho.json](evidencias/desempenho.json) |
| M-12 | Telas para concluir um agendamento | telas percorridas no ponta a ponta | ≤ 3 | **3** (login, escolher, confirmar) | ✅ | APP-E2E.3 a APP-E2E.5 |
| M-13 | Densidade de defeitos | defeitos encontrados ÷ KLOC | registrar | **10 ÷ 7,03 = 1,42 por KLOC** (servidor + app) | ℹ️ | seção 3 |
| M-14 | Defeitos abertos de severidade alta ou média | contagem | 0 | **0** | ✅ | seção 3 |
| M-15 | Acessos cruzados entre barbearias | testes de isolamento que vazaram dados | 0 | **0** (8 casos CT-RNF03) | ✅ | [relatorio-testes.md](evidencias/relatorio-testes.md) |
| M-16 | Duplicidade sob concorrência | agendamentos criados em 10 pedidos simultâneos | 1 | **1** | ✅ | CT-02.4 |
| M-17 | Razão teste/código do servidor | linhas de teste ÷ linhas de código | ≥ 0,5 | **1.350 ÷ 1.726 = 0,78** (no app: 637 ÷ 5.300 = 0,12, e as telas também são cobertas pelo ponta a ponta) | ✅ | seção 2 |
| M-18 | Testes do app Flutter aprovados | aprovados ÷ executados | 100% | **38 / 38 = 100%** (regras, API, simulador, modo offline e telas) | ✅ | [execucao-testes.txt](../app_flutter/capturas/execucao-testes.txt) |
| M-19 | Avisos da análise estática do app | `flutter analyze` | 0 | **0** | ✅ | idem |

Legenda: ✅ meta atingida · ⚠️ atingida na parte automatizada, com parte manual pendente · ℹ️ só acompanhamento, sem meta.

## 2. Tamanho do código

Contagem sem linhas em branco e sem comentários.

| Parte | Linhas | Arquivos |
| --- | --- | --- |
| Servidor (`src/`, JS + SQL) | 1.726 | 31 |
| App Flutter (`app_flutter/lib`, Dart) — a interface | 5.300 | 35 |
| **Total do sistema** | **7.026** | **66** |
| Testes automatizados do servidor (`testes/automatizados/`) | 1.350 | 10 arquivos de teste + apoio |
| Testes do app (`app_flutter/test`) | 637 | 4 |
| Ponta a ponta do app, mutação, gerador de evidências | 436 | 4 |

## 3. Registro de defeitos

Todos os defeitos encontrados durante o desenvolvimento e os testes desta entrega:

| ID | Severidade | Descrição | Como foi encontrado | Correção | Teste que garante | Situação |
| --- | --- | --- | --- | --- | --- | --- |
| DEF-01 | Média | Um agendamento feito **exatamente 2h antes** ficava AGENDADO: estava fora da janela do lembrete (que exige mais de 2h) e da regra de "nasce confirmado" (que exigia menos de 2h). Nunca recebia lembrete nem era confirmado. | Revisão ao escrever o teste de sistema CT-SIS.1 | RN-06 passou a valer para "2h ou menos" (`<=`) em `agendaServico.js` e nos dados de demonstração | CT-01.6, CT-04.1; mutante M2 | ✅ Corrigido |
| DEF-02 | Média | Na rotina de lembretes, se um agendamento mudasse de status entre a leitura e a gravação, o erro interrompia a rotina inteira e os lembretes seguintes não saíam. | Revisão de código | `try/catch` por agendamento em `enviarLembretes()` | CT-RNF08.1, CT-U08 | ✅ Corrigido |
| DEF-03 | Baixa | (Telas web da 1ª versão, substituídas pelo app.) Ao sair da conta, o celular anterior continuava no campo. No aparelho do balcão, o próximo login falhava e o número de outra pessoa ficava à mostra. | Teste pela interface da 1ª versão | `reiniciar()` limpa os formulários em `comum.js` | — (tela removida) | ✅ Corrigido |
| DEF-04 | Baixa | (Telas web da 1ª versão.) As páginas não tinham ícone, e o navegador registrava erro 404 (`/favicon.ico`) no console. | Teste pela interface da 1ª versão | Ícone SVG em `src/public/img` | — (tela removida) | ✅ Corrigido |
| DEF-05 | Cosmética | (Telas web da 1ª versão.) A mensagem "Nenhum horário livre" ficava espremida numa coluna estreita da grade de horários. | Teste exploratório manual no navegador | CSS `.opcoes > .vazio { grid-column: 1 / -1 }` | Inspeção visual | ✅ Corrigido |

| DEF-06 | Baixa | App Flutter: o cabeçalho do menu lateral tinha altura fixa e o texto estourava quando a fonte ficava maior (acessibilidade do celular). | Teste de widget (overflow detectado) | Cabeçalho sem altura fixa em `menu_lateral.dart` | APP-N04, APP-N11 | ✅ Corrigido |
| DEF-07 | Cosmética | App Flutter: nos botões de serviço e de dia, a segunda linha (preço e data) era cortada. | Revisão das capturas de tela | Texto numa linha só ("Corte · R$ 35,00", "ter 01/12") | Capturas 04 | ✅ Corrigido |
| DEF-08 | Baixa | App Flutter: no encaixe, o texto do serviço ("Corte + barba (60 min · R$ 55,00)") estourava a largura do campo em telas estreitas. | Teste de widget APP-N09 (overflow detectado) | Campo ocupa a largura toda e corta o texto com reticências | APP-N09 | ✅ Corrigido |
| DEF-09 | Baixa | App Flutter (painel da equipe): a mensagem de confirmação ("Atendimento registrado") ficava por cima da barra de abas e impedia tocar em outra aba por alguns segundos. | Testes de widget APP-N08 e APP-N09 (toque não atingiu a aba) | Barra de abas passou para o lugar próprio do Scaffold, que sobe a mensagem | APP-N08, APP-N09 | ✅ Corrigido |
| DEF-10 | Cosmética | App Flutter (novo visual): os links da tela de login e o cartão de "Meus horários" estouravam a largura em telas estreitas. | Testes de widget (overflow detectado) | Links em `Wrap`; preço movido para a linha da data | APP-N01, APP-N05 | ✅ Corrigido |

**Distribuição por fase de detecção:** revisão (2), teste automatizado de interface (6), teste exploratório ou revisão visual (2). Nenhum defeito chegou à entrega.

## 4. Teste de mutação

Para medir se os testes **realmente detectam erros**, o script [mutacao.js](mutacao.js) introduz um defeito por vez e roda a suíte inteira:

| Mutante | Regra | Defeito introduzido | Testes que falharam | Resultado |
| --- | --- | --- | --- | --- |
| M1 | RN-01 / RF-02 | Verificação de conflito sempre diz "livre" | 2 | Morto |
| M2 | RN-06 | Limite de 2h com `<` em vez de `<=` | 3 | Morto |
| M3 | RN-09 | Comissão arredondada para baixo | 1 | Morto |
| M4 | RN-14 / RF-09 | Barbeiro deixa de ser filtrado para a própria agenda | 1 | Morto |
| M5 | RN-13 / RNF-03 | Código de acesso não expira | 1 | Morto |
| M6 | RN-05 | Consulta de liberação inclui agendamentos sem lembrete | 0 | **Equivalente:** a gravação só muda o status se ele ainda for "aguardando confirmação", então o defeito não tem efeito. É defesa em profundidade, não falha dos testes. |
| M7 | RN-05 / RF-04 | Libera quando faltam 24h em vez de 2h | 1 | Morto |

**Escore de mutação = 6 ÷ 6 = 100%** (mutantes válidos, sem o equivalente).

## 5. Qualidade em uso (meta de negócio)

A meta do projeto (seção 1.1 da [visão](../docs/01-visao-e-stakeholders.md)) só pode ser medida com a barbearia usando o sistema. O sistema já calcula o indicador:

| Indicador | Meta | Onde ver |
| --- | --- | --- |
| Taxa de faltas no horário nobre (60 dias) | De ~20% para 10% | Painel do dono → aba **Faltas** → "Horário nobre" |
| Fechamento diário sem caderno | 100% dos dias | Painel → aba **Fechamento** |

## 6. Pendências de verificação

| Caso | Por que ainda não foi feito | Quando |
| --- | --- | --- |
| CT-RNF01.2 — agenda em celular 4G | Exige o sistema publicado e um celular de entrada | Antes da apresentação |
| CT-RNF04.1 — 10 usuários | Exige recrutar participantes | Antes da apresentação |
| CT-RNF12.1 — app em celular Android e iPhone | Exige instalar o Android Studio (Android) e um iPhone | Antes da apresentação |
| Integração contínua (GitHub Actions) | Roda automaticamente no primeiro push | Após o envio ao GitHub |
