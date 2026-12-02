# 3. Requisitos não funcionais

> Versão 2.0. RNF-01 a RNF-04 vêm da [1ª entrega](requisitos-v1-entrega1.docx). RNF-05 a RNF-14 completam as características de qualidade da **ISO/IEC 25010** que faltavam (confiabilidade, manutenibilidade, portabilidade, compatibilidade e mais segurança e usabilidade).
> Cada RNF tem uma **métrica com meta numérica** e diz **como é verificado**. Os resultados medidos estão em [testes/metricas-de-qualidade.md](../testes/metricas-de-qualidade.md).

## 3.1 Lista de requisitos não funcionais

| ID | Característica ISO/IEC 25010 (subcaracterística) | Requisito | Métrica e meta | Verificação | Situação |
| --- | --- | --- | --- | --- | --- |
| <a id="rnf-01"></a>**RNF-01** | Eficiência de desempenho (comportamento temporal) | A tela da agenda do dia deve abrir rápido em celular simples, rede 4G, com até 500 agendamentos no mês. | ≤ 2 s em 95% das aberturas. Meta interna para o servidor: p95 < 200 ms. | CT-RNF01.1 e CT-RNF01.3 (automatizados, servidor); CT-RNF01.2 (manual, celular 4G) | ✅ Servidor: p95 ≈ 8 ms · ⏳ Celular 4G: pendente (manual) |
| <a id="rnf-02"></a>**RNF-02** | Confiabilidade (disponibilidade) | O sistema deve ficar no ar durante o expediente. | ≥ 99,5% entre 8h e 20h, medido mês a mês (máx. ~3h fora do ar por mês). | Endpoint de saúde `GET /api/saude` para monitoramento externo (CT-RNF02.1); medição mensal só em produção | ✅ Endpoint pronto · ⏳ Medição: depende de implantação |
| <a id="rnf-03"></a>**RNF-03** | Segurança (confidencialidade) | Os dados de cada barbearia ficam separados das demais; o código de acesso vale por pouco tempo. | 0 acessos cruzados entre barbearias nos testes; código válido por 5 min. | CT-RNF03.1 a CT-RNF03.8, CT-08.5, CT-03.9 | ✅ |
| <a id="rnf-04"></a>**RNF-04** | Usabilidade / capacidade de interação (operabilidade, aprendizagem) | O cliente deve concluir o agendamento rápido, sem cadastro longo. | ≤ 3 telas e ≤ 60 s, validado com 10 usuários. | APP-E2E.3 a APP-E2E.5 e APP-N03 (automatizado: login + 2 telas); CT-RNF04.1 (teste com 10 usuários) | ✅ 3 telas · ⏳ Teste com 10 usuários: planejado |
| <a id="rnf-05"></a>**RNF-05** | Segurança (integridade e resistência a ataques) | O sistema deve resistir a ataques comuns na web e guardar segredos de forma segura. | Código e token guardados só como hash (SHA-256); ≤ 5 tentativas por código; ≤ 5 códigos por hora por telefone; consultas SQL só parametrizadas; cabeçalhos CSP, `X-Frame-Options` e `nosniff` em 100% das respostas; nenhum detalhe interno em erros 500. | CT-RNF05.1 a CT-RNF05.9, CT-08.4, CT-08.7, CT-07.3 | ✅ |
| <a id="rnf-06"></a>**RNF-06** | Segurança (autenticidade) | As sessões de login devem ser imprevisíveis e expirar. | Token aleatório de 256 bits; expira em 12 h (equipe) e 30 dias (cliente); invalidado ao sair ou quando o funcionário é desativado. | CT-RNF06.1 a CT-RNF06.4 | ✅ |
| <a id="rnf-07"></a>**RNF-07** | Confiabilidade (maturidade) + Segurança (integridade) | Nenhum agendamento duplicado, mesmo com pedidos simultâneos. | 0 duplicidades em 10 pedidos simultâneos para o mesmo horário. | CT-02.4, CT-02.5 | ✅ |
| <a id="rnf-08"></a>**RNF-08** | Confiabilidade (tolerância a falhas e recuperabilidade) | Falha no WhatsApp não pode derrubar a rotina nem perder lembretes. | 0 lembretes perdidos; reenvio automático na próxima execução (≤ 1 min); horário sem lembrete enviado nunca é liberado. | CT-RNF08.1 a CT-RNF08.3, CT-U08 | ✅ |
| <a id="rnf-09"></a>**RNF-09** | Manutenibilidade (modularidade e testabilidade) | O código deve ser organizado em camadas, com regras parametrizadas num único arquivo e alta cobertura de testes. | Camadas web → serviços → repositórios; parâmetros em `src/dominio/regras.js`; cobertura ≥ 85% de linhas e ≥ 75% de desvios (o `npm test` falha abaixo disso). | Limite de cobertura configurado no `package.json`; [relatório de cobertura](../testes/evidencias/cobertura.txt) | ✅ 98,2% linhas / 92,6% desvios |
| <a id="rnf-10"></a>**RNF-10** | Manutenibilidade (modificabilidade e reusabilidade) | Uma nova barbearia deve entrar sem alteração de código. | 0 linhas de código alteradas para incluir uma barbearia (só dados). | Base de testes com 2 barbearias (Alfa e Beta) e dados de demonstração com 2 barbearias | ✅ |
| <a id="rnf-11"></a>**RNF-11** | Portabilidade / flexibilidade (instalabilidade) | O sistema deve instalar e rodar com poucos comandos em Windows, Linux e macOS. | 2 comandos (`npm install` e `npm start`); Node.js 22.13+; sem servidor de banco nem dependência nativa (usa o SQLite embutido no Node). | Integração contínua no GitHub Actions: Ubuntu e Windows × Node 22 e 24 ([workflow](../.github/workflows/testes.yml)) | ✅ Windows local e CI verde no GitHub Actions |
| <a id="rnf-12"></a>**RNF-12** | Portabilidade / flexibilidade (adaptabilidade) | O app deve funcionar em celulares Android e iPhone, e também no navegador. | Telas de 360 px a 480 px de largura sem nada cortado; um único código Flutter para Android, iOS e web. | Testes de tela APP-N01 a APP-N14 (480 px); APP-E2E no Edge (390 px, com capturas); CT-RNF12.1 (manual em celular Android e iPhone) | ✅ web e testes de tela · ⏳ Android/iPhone: manual |
| <a id="rnf-13"></a>**RNF-13** | Compatibilidade (interoperabilidade) | A integração com o WhatsApp deve ser trocável sem mudar as regras de negócio. | Contrato do adaptador com 2 métodos (`enviar`, `registrarRecebida`); webhook JSON autenticado por token. | CT-03.8; testes trocam o adaptador por um que falha (CT-RNF08.*) | ✅ |
| <a id="rnf-14"></a>**RNF-14** | Usabilidade / capacidade de interação (acessibilidade e proteção contra erro do usuário) | As telas devem ser legíveis e orientar o usuário quando algo der errado. | Contraste da cor principal com o texto branco ≥ 4,5:1 (WCAG 2.1 AA); 100% dos campos com rótulo; mensagens de erro em português dizendo o que fazer. | CT-U04, CT-07.3; revisão das telas | ✅ |

Legenda: ✅ verificado nesta entrega · ⏳ depende de teste manual ou do sistema em produção (planejado no [plano de testes](../testes/plano-de-testes.md)).

## 3.2 Cobertura das características da ISO/IEC 25010

| Característica | Requisitos |
| --- | --- |
| Adequação funcional | RF-01 a RF-13 (critérios de aceitação), RN-09 (cálculo exato da comissão) |
| Eficiência de desempenho | RNF-01 |
| Compatibilidade | RNF-13 |
| Usabilidade (capacidade de interação, na revisão de 2023) | RNF-04, RNF-14 |
| Confiabilidade | RNF-02, RNF-07, RNF-08 |
| Segurança | RNF-03, RNF-05, RNF-06, RNF-07 |
| Manutenibilidade | RNF-09, RNF-10 |
| Portabilidade (flexibilidade, na revisão de 2023) | RNF-11, RNF-12 |

## 3.3 Como os RNF aparecem no código

| RNF | Onde |
| --- | --- |
| RNF-01 | Índices `ix_agendamento_*` em [schema.sql](../src/db/schema.sql); consultas por intervalo de datas em [agendamentoRepositorio.js](../src/repositorios/agendamentoRepositorio.js) |
| RNF-03 | Toda consulta recebe `barbeariaId`; nas rotas autenticadas a barbearia vem da sessão, nunca do pedido ([middlewares.js](../src/web/middlewares.js)) |
| RNF-05 | Hash do código e do token em [autenticacaoServico.js](../src/servicos/autenticacaoServico.js); cabeçalhos em [middlewares.js](../src/web/middlewares.js); o app mostra tudo como texto (`Text`), sem interpretar HTML |
| RNF-07 | Transação `BEGIN IMMEDIATE` em [banco.js](../src/db/banco.js) + índice único parcial em [schema.sql](../src/db/schema.sql) |
| RNF-08 | `try/catch` por agendamento em [lembreteServico.js](../src/servicos/lembreteServico.js); [agendador.js](../src/jobs/agendador.js) não para em erro |
| RNF-09 | Relógio, banco e WhatsApp injetados em [app.js](../src/app.js); parâmetros em [regras.js](../src/dominio/regras.js) |
| RNF-13 | Adaptador [whatsappSimulado.js](../src/integracoes/whatsappSimulado.js) |
| RNF-14 | Verificação de contraste em [cores.js](../src/utils/cores.js) |
