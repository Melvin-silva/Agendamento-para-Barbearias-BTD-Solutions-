# BTD Barbearia — aplicativo Flutter

**Projeto Integrador – 3º ciclo · Análise e Desenvolvimento de Sistemas · 4º período**
Disciplina responsável: Programação para Dispositivos Móveis · Disciplinas integradas: Redes de Computadores (Cloud Computing) e Engenharia e Qualidade de Software.

## Integrantes

| Nome |
| --- |
| Diego Henrique |
| Melvin Silva |
| Adriano Augusto |

## O que é

O aplicativo móvel do **Sistema de Agendamento para Barbearias** da equipe. Ele **funciona de verdade**, ligado ao servidor do sistema:

- o que o cliente marca no celular é gravado no banco de dados;
- a equipe vê esse agendamento na hora, no painel da equipe do próprio app.

Visual escuro com dourado, cartões arredondados e navegação por abas na parte de baixo da tela. O dono pode trocar as cores da barbearia, e o app inteiro muda junto.

### Telas e navegação

```
Abertura ──► Escolher barbearia ──► Login (cliente ou equipe)
                                       │
           ┌───────────────────────────┴─────────────────────────────┐
           ▼                                                         ▼
  Área do cliente (abas embaixo)                     Painel da equipe (abas por perfil)
  Início · Agendar · Horários · Perfil               Agenda · Encaixe · Fechamento · Faltas · Aparência
     │        │                                         │
              └► Confirmar ─► Horário marcado           └► Menu: Servidor e conexão · WhatsApp · Sobre · Sair
```

| Para o cliente | Para a equipe |
| --- | --- |
| **Login** com o celular e um código de 6 dígitos (sem CPF e sem senha) | **Login** com o celular cadastrado (dono, barbeiro ou atendente) |
| **Início**: próximo horário, atalhos, serviços com preço e a equipe | **Agenda do dia**: o barbeiro vê só a dele; registrar **atendido** (com valor) ou **falta** |
| **Agendar** em 2 passos: serviço, barbeiro, dia e horário livre → confirmar | **Encaixe** de cliente que ligou ou chegou na porta |
| **Horários**: próximos e histórico, com **cancelar** | **Fechamento do dia** com comissão por barbeiro |
| **Perfil**: dados, área da equipe, servidor e conexão, sobre e sair | **Faltas**: histórico com taxa e meta · **Aparência**: cores da barbearia |

**Simulador de WhatsApp** (Perfil ou menu da equipe, com o servidor ligado): mostra o código de acesso e o lembrete que o sistema enviou, deixa responder **SIM** ou **NÃO** e adiantar o relógio para demonstrar o lembrete 24h antes e a liberação do horário (RF-03 e RF-04).

O login fica salvo no aparelho. **Servidor fora do ar?** O app avisa e oferece o **modo demonstração**: funciona sem internet, com dados de exemplo e as mesmas regras do servidor.

### Conteúdo interdisciplinar (item 3.4)

O app não tem telas de texto explicando matéria: cada assunto das disciplinas integradas virou uma **funcionalidade** que o app usa de verdade.

| Disciplina | Assunto | Funcionalidade no app | Onde ver |
| --- | --- | --- | --- |
| Redes de Computadores (Cloud Computing) | **SaaS (software como serviço) e multi-inquilino** | Várias barbearias usam o mesmo servidor, cada uma com os próprios clientes, agenda e cores. Nenhuma instala nada: só usa o app. | Tela **Escolher barbearia** · Perfil → **Trocar de barbearia** · painel → **Aparência** |
| Redes de Computadores (Cloud Computing) | **Cliente-servidor e API REST** | O app não guarda a agenda: pede tudo ao servidor por HTTP/JSON. O horário marcado no celular do cliente aparece na hora na agenda da equipe. | Agendar no cliente e abrir a **Agenda** da equipe |
| Redes de Computadores | **Endereço, porta, protocolo e latência** | Trocar o endereço do servidor (IP e porta) e **Testar conexão**: mede o tempo de resposta e mostra se é HTTP ou HTTPS. | Perfil → **Servidor e conexão** |
| Cloud Computing | **Disponibilidade e tolerância a falhas** | Se o servidor não responde em 8 s, o app avisa e oferece o **modo demonstração**, que continua funcionando sem rede. | Desligar o servidor e abrir o app |
| Redes (segurança) | **Autenticação por token** | Login com código de 6 dígitos; o servidor devolve um token com validade. Se ele vence, o app volta sozinho para o login. | Tela de **login** |
| Engenharia de Software | **Requisitos e regras de negócio** | Cada tela implementa um requisito (RF-01 a RF-13): conflito de horário, agenda por perfil, encaixe, fechamento com comissão. | Todas as telas |
| Qualidade de Software (ISO/IEC 25010) | **Usabilidade e acessibilidade** | Agendar em até 3 telas; o app recusa uma cor da barbearia sem contraste mínimo de 4,5:1. | **Agendar** · **Aparência** |
| Qualidade de Software | **Testes** | 38 testes automáticos do app e 15 verificações de ponta a ponta com o servidor real (seção "Testes e qualidade"). | Pasta `test/` e `capturas/` |

## Como executar

Pré-requisitos:
- [Flutter](https://docs.flutter.dev/get-started/install) 3.50 ou mais novo;
- para o modo conectado, o servidor do projeto: [Node.js](https://nodejs.org) 22 ou mais novo.

### 1. Ligar o servidor (na raiz do repositório)

```bash
npm install
npm start          # servidor em http://localhost:3000, com dados de demonstração
```

### 2. Rodar o app

```bash
cd app_flutter
flutter pub get
flutter run -d edge          # ou -d chrome, ou um emulador/celular Android
```

| Onde o app roda | Endereço do servidor |
| --- | --- |
| Navegador (Edge/Chrome) ou Windows | `http://localhost:3000` (padrão) |
| Emulador Android | `http://10.0.2.2:3000` (padrão no Android) |
| Celular de verdade | IP do computador na mesma rede Wi-Fi, ex.: `http://192.168.0.10:3000` |

O endereço pode ser trocado em **Servidor** (tela de login) ou **Perfil → Servidor e conexão**, ou já na compilação: `flutter run --dart-define=SERVIDOR=http://192.168.0.10:3000`.

Sem servidor, toque em **Usar modo demonstração**.

### Acessos de teste

O código aparece na tela porque o servidor de desenvolvimento roda em "modo demonstração". A lista também está na tela de login, em **Celulares de teste**.

| Perfil | Celular |
| --- | --- |
| Cliente novo | qualquer celular válido, ex.: (81) 98888-7777 |
| Cliente Marcos Oliveira | (81) 91111-0001 |
| Dono — Ricardo Lima | (81) 90000-0001 |
| Barbeiro — Cauã Silva | (81) 90000-0002 |
| Atendente — Júlia Santos | (81) 90000-0004 |

## Testes e qualidade

```bash
flutter analyze   # análise estática: nenhum problema
flutter test      # 38 testes: regras, acesso à API, simulador de WhatsApp, modo offline e telas
```

| Arquivo | O que testa |
| --- | --- |
| `test/regras_test.dart` | Regras de negócio e formatação |
| `test/api_repositorio_test.dart` | Chamadas à API: endereço, token, JSON enviado, leitura das respostas, erros e falta de conexão |
| `test/demo_repositorio_test.dart` | O modo offline segue as mesmas regras e erros do servidor |
| `test/telas_test.dart` | Telas e navegação: login, agendamento, login salvo, cancelamento, conflito, equipe por perfil, encaixe, aparência, sessão vencida, perfil, teste de conexão |

Também há o **teste de ponta a ponta com o servidor real** (`testes/e2e/app.e2e.js`, na raiz do repositório). Ele sobe o servidor Node, usa o app no navegador e confere no banco que o agendamento feito no app foi gravado. Resultado em [`capturas/e2e-app.json`](capturas/e2e-app.json) (15 de 15, incluindo o lembrete pelo WhatsApp) e saída dos testes em [`capturas/execucao-testes.txt`](capturas/execucao-testes.txt).

## Estrutura

```
lib/
├── main.dart, app.dart        # inicialização e rotas
├── tema.dart                  # tema escuro + cores da barbearia
├── rotas.dart                 # nomes das rotas e para onde ir ao abrir
├── config.dart                # endereço padrão do servidor
├── estado.dart                # conexão, barbearia escolhida e logins salvos no aparelho
├── dados/
│   ├── repositorio.dart       # contrato único de acesso aos dados
│   ├── api_repositorio.dart   # implementação que chama a API do servidor (http)
│   ├── demo_repositorio.dart  # modo demonstração (offline), com as mesmas regras
│   ├── modelos.dart           # modelos no formato da API
│   └── regras.dart            # regras de negócio usadas no modo offline
├── telas/
│   ├── abertura, escolher_barbearia, login, configuracoes, sobre
│   ├── cliente/               # abas Início, Agendar, Horários, Perfil + confirmar e sucesso
│   └── equipe/                # painel e abas por perfil
├── util/formato.dart          # datas, horas e reais em português
└── widgets/                   # componentes visuais reutilizados
test/                          # testes automatizados
capturas/                      # capturas de tela do app com o servidor real
```

## Capturas de tela (app ligado ao servidor real)

| | | | |
| --- | --- | --- | --- |
| ![](capturas/01-escolher-barbearia.png) | ![](capturas/02-login-cliente.png) | ![](capturas/03-cliente-inicio.png) | ![](capturas/04-cliente-escolher-horario.png) |
| Escolher barbearia | Login | Início do cliente | Agendar (1/2) |
| ![](capturas/05-cliente-confirmar.png) | ![](capturas/06-cliente-agendado.png) | ![](capturas/07-cliente-meus-horarios.png) | ![](capturas/08-whatsapp-lembrete-confirmado.png) |
| Confirmar (2/2) | Horário marcado | Meus horários | Lembrete no WhatsApp + SIM |
| ![](capturas/09-inicio-com-proximo-horario.png) | ![](capturas/10-servidor-testar-conexao.png) | ![](capturas/11-login-equipe.png) | ![](capturas/12-dono-agenda.png) |
| Próximo horário | Testar conexão | Login da equipe | Agenda (dono) |
| ![](capturas/13-dono-encaixe.png) | ![](capturas/14-dono-fechamento.png) | ![](capturas/15-dono-faltas.png) | ![](capturas/16-dono-aparencia-salva.png) |
| Encaixe | Fechamento | Faltas | Aparência |
| ![](capturas/17-barbeiro-agenda-propria.png) | ![](capturas/18-servidor-fora-do-ar.png) | ![](capturas/19-modo-demonstracao.png) | |
| Agenda (barbeiro) | Servidor fora do ar | Modo demonstração | |
