# 4. Regras de negócio

> Versão 2.0. RN-01 e RN-02 vêm da descrição do [UC-02](../modelagem/02-descricao-caso-de-uso.md) (2ª entrega). As demais detalham as decisões da entrevista e da negociação.
> Os valores numéricos (24h, 2h, 5 min etc.) ficam num único arquivo: [src/dominio/regras.js](../src/dominio/regras.js).

| ID | Regra | Requisitos | Onde está no código | Testes |
| --- | --- | --- | --- | --- |
| <a id="rn-01"></a>**RN-01** | **Sem sobreposição.** Um barbeiro não pode ter dois agendamentos ativos cujos intervalos [início, fim) se sobreponham. "Ativo" = agendado, aguardando confirmação, confirmado ou concluído. Liberado, cancelado e faltou não ocupam o horário. | RF-02, RF-11 | `existeConflito()` em [agendamentoRepositorio.js](../src/repositorios/agendamentoRepositorio.js); `STATUS_QUE_OCUPAM_HORARIO` | CT-02.1 a CT-02.6, CT-U06 |
| <a id="rn-02"></a>**RN-02** | **Dados mínimos.** Do cliente só são coletados nome e telefone (RD-01). | RF-08 | Tabela `cliente` em [schema.sql](../src/db/schema.sql) | CT-RD01.1, CT-RD01.2 |
| <a id="rn-03"></a>**RN-03** | **Janela de agendamento.** Só é possível marcar: (a) horário futuro; (b) dentro do expediente da barbearia (o serviço precisa terminar até o fechamento); (c) pelo cliente, só nos horários da grade de 30 min; (d) até 60 dias à frente. | RF-01 | `AgendaServico.agendar()` e `horariosLivres()` | CT-01.2, CT-01.5 |
| <a id="rn-04"></a>**RN-04** | **Lembrete.** O lembrete é enviado uma única vez, quando faltam 24h ou menos e mais de 2h para o horário. Depois do envio, o agendamento fica "aguardando confirmação". A rotina roda a cada minuto. | RF-03 | `LembreteServico.enviarLembretes()`; [agendador.js](../src/jobs/agendador.js) | CT-03.1 a CT-03.3 |
| <a id="rn-05"></a>**RN-05** | **Liberação.** O agendamento que ainda está "aguardando confirmação" quando faltam 2h ou menos vira "liberado", e o barbeiro é avisado. Agendamento cujo lembrete não pôde ser enviado (WhatsApp fora do ar) **não** é liberado: o cliente não teve a chance de confirmar. | RF-04, RNF-08 | `LembreteServico.liberarNaoConfirmados()` | CT-04.1 a CT-04.3, CT-RNF08.2 |
| <a id="rn-06"></a>**RN-06** | **Nasce confirmado.** Encaixe feito pela recepção, ou marcação com 2h ou menos de antecedência, já nasce "confirmado", porque não haveria tempo para o lembrete. | RF-01, RF-11 | `AgendaServico.agendar()` | CT-01.6, CT-04.1, CT-11.1 |
| <a id="rn-07"></a>**RN-07** | **Respostas ao lembrete.** "SIM", "S", "1", "CONFIRMO", "CONFIRMAR", "CONFIRMADO" ou "OK" confirmam; "NÃO", "N", "2", "CANCELAR", "CANCELA" ou "CANCELO" cancelam (com ou sem acento e pontuação). Vale a mensagem inteira ou só a primeira palavra (ex.: "Sim, obrigado" confirma). A resposta vale para o **próximo** horário aguardando confirmação daquele telefone, naquela barbearia. Resposta não entendida não muda nada e o sistema pede SIM ou NÃO. | RF-03, RF-12 | `interpretarResposta()` e `processarResposta()` em [lembreteServico.js](../src/servicos/lembreteServico.js) | CT-U07, CT-03.4 a CT-03.7 |
| <a id="rn-08"></a>**RN-08** | **Cancelamento.** O cliente só cancela agendamentos **dele** e **antes** do horário de início. | RF-12 | `AgendaServico.cancelarPeloCliente()` | CT-12.1 a CT-12.4 |
| <a id="rn-09"></a>**RN-09** | **Comissão.** Comissão = valor cobrado × percentual do barbeiro **no momento do atendimento**, arredondada ao centavo. O percentual e o valor ficam gravados no atendimento; mudar o percentual depois não altera fechamentos antigos. O valor cobrado é o preço do serviço, a não ser que o barbeiro informe outro. | RF-05, RF-06 | `calcularComissao()` em [dinheiro.js](../src/utils/dinheiro.js); `EquipeServico.registrarAtendimento()` | CT-U03, CT-05.1, CT-05.2, CT-05.5 |
| <a id="rn-10"></a>**RN-10** | **Fechamento.** O fechamento de um dia soma os atendimentos concluídos cujo horário era naquele dia, agrupados por barbeiro. O valor da barbearia é o total cobrado menos as comissões. | RF-06 | `EquipeServico.fechamentoDoDia()` | CT-06.1 a CT-06.3 |
| <a id="rn-11"></a>**RN-11** | **Atendimento e falta só depois do início.** O atendimento concluído e a falta só podem ser registrados depois do horário de início do agendamento. | RF-05, RF-13 | `EquipeServico.registrarAtendimento()` e `registrarFalta()` | CT-05.4, CT-13.2 |
| <a id="rn-12"></a>**RN-12** | **Faltas não bloqueiam.** O histórico de faltas é só informativo: nenhum cliente é bloqueado automaticamente (negociação 1.4). Taxa de faltas = faltas ÷ (faltas + comparecimentos) nos últimos 60 dias. "Horário nobre" usa a hipótese da pendência P-02: sexta das 17h às 20h e sábado inteiro. | RF-10 | `EquipeServico.historicoDeFaltas()`; `contarFaltasEComparecimentos()` | CT-10.1 a CT-10.4 |
| <a id="rn-13"></a>**RN-13** | **Código de acesso.** O código tem 6 dígitos aleatórios, vale 5 minutos e só pode ser usado uma vez. Permite 5 tentativas erradas; pedir um código novo invalida o anterior. Cada telefone pode pedir no máximo 5 códigos por hora. | RF-08, RNF-03, RNF-05 | [autenticacaoServico.js](../src/servicos/autenticacaoServico.js) | CT-08.4 a CT-08.7 |
| <a id="rn-14"></a>**RN-14** | **Permissões por perfil.** Ver a tabela abaixo. | RF-05, RF-06, RF-09, RF-10, RF-11, RF-13, RF-07 | `exigirPerfil()` em [middlewares.js](../src/web/middlewares.js); filtros em [equipeServico.js](../src/servicos/equipeServico.js) | CT-05.3, CT-06.2, CT-09.2, CT-10.2, CT-11.4, CT-13.3, CT-07.4 |
| <a id="rn-15"></a>**RN-15** | **Encaixe.** Feito por atendente ou dono, em qualquer minuto dentro do expediente (sem a grade de 30 min), sempre respeitando a RN-01. Se o telefone ainda não for cliente, o nome é obrigatório e o cliente é cadastrado. | RF-11 | `AgendaServico.encaixar()` | CT-11.1 a CT-11.4 |
| <a id="rn-16"></a>**RN-16** | **Identidade visual.** As cores são no formato `#RRGGBB`. A cor principal precisa ter contraste mínimo de 4,5:1 com texto branco (WCAG AA). O logo só pode ser um endereço `https://` ou um arquivo do próprio sistema (`/img/...`). | RF-07, RNF-14 | `BarbeariaServico.configurarVisual()` | CT-07.3, CT-U04 |

## 4.1 Permissões por perfil (RN-14)

| Ação | Cliente | Barbeiro | Atendente | Dono |
| --- | :---: | :---: | :---: | :---: |
| Agendar / cancelar o próprio horário | ✅ | — | — | — |
| Ver agenda do dia | — | Só a própria | Todos | Todos |
| Fazer encaixe | — | — | ✅ | ✅ |
| Registrar atendimento | — | Só os próprios | — | ✅ |
| Registrar falta | — | Só os próprios | ✅ | ✅ |
| Ver fechamento do dia | — | Só o próprio | — | Todos |
| Ver histórico de faltas | — | — | — | ✅ |
| Configurar logo e cores | — | — | — | ✅ |

## 4.2 Ciclo de vida do agendamento

As regras RN-04 a RN-08 e RN-11 formam a máquina de estados do agendamento. O diagrama está em [modelagem/05-estados-agendamento.puml](../modelagem/05-estados-agendamento.puml) e a implementação em [src/dominio/statusAgendamento.js](../src/dominio/statusAgendamento.js).
