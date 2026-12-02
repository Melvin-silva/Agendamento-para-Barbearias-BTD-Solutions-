# Evidências de execução dos testes

Arquivos gerados pelos próprios testes. Nada aqui foi escrito à mão. Para gerar de novo:

```bash
npm run evidencias   # testes automatizados + cobertura + desempenho
npm run teste:e2e -- app_flutter/build/web   # app + servidor real + capturas de tela
npm run mutacao      # teste de mutação
```

| Arquivo | Conteúdo |
| --- | --- |
| [relatorio-testes.md](relatorio-testes.md) | Resumo e resultado de **cada um** dos 180 testes automatizados, com tempo |
| [execucao-testes.txt](execucao-testes.txt) | Saída completa do Jest no terminal |
| [cobertura.txt](cobertura.txt) | Cobertura de código por arquivo (linhas, desvios, funções) |
| [cobertura-resumo.json](cobertura-resumo.json) | Totais de cobertura em JSON |
| [desempenho.json](desempenho.json) | Medições do RNF-01 (média, p95, máximo) |
| [mutacao.json](mutacao.json) | Resultado dos 7 mutantes |
| [../../app_flutter/capturas/](../../app_flutter/capturas) | **Teste pela interface (app + servidor real):** resultado dos 15 passos (`e2e-app.json`), 19 capturas de tela (celular, 390 px) e saída de `flutter analyze` e `flutter test` |

## Capturas de tela (app ligado ao servidor real, no Microsoft Edge)

| | | |
| --- | --- | --- |
| **Login** | **Agendar** | **Confirmar** |
| ![](../../app_flutter/capturas/02-login-cliente.png) | ![](../../app_flutter/capturas/04-cliente-escolher-horario.png) | ![](../../app_flutter/capturas/05-cliente-confirmar.png) |
| **Horário marcado** | **Meus horários** | **Lembrete e SIM no WhatsApp** |
| ![](../../app_flutter/capturas/06-cliente-agendado.png) | ![](../../app_flutter/capturas/07-cliente-meus-horarios.png) | ![](../../app_flutter/capturas/08-whatsapp-lembrete-confirmado.png) |
| **Agenda do dono** | **Fechamento do dia** | **Agenda do barbeiro** (só a dele) |
| ![](../../app_flutter/capturas/12-dono-agenda.png) | ![](../../app_flutter/capturas/14-dono-fechamento.png) | ![](../../app_flutter/capturas/17-barbeiro-agenda-propria.png) |
| **Faltas** | **Aparência salva** | **Servidor fora do ar** |
| ![](../../app_flutter/capturas/15-dono-faltas.png) | ![](../../app_flutter/capturas/16-dono-aparencia-salva.png) | ![](../../app_flutter/capturas/18-servidor-fora-do-ar.png) |

Todas as 19 capturas estão em [app_flutter/capturas](../../app_flutter/capturas).
