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
     │        └► Confirmar ─► Horário marcado           └► Menu: Por dentro do app · WhatsApp · Servidor · Sobre · Sair
     └► Por dentro do app ─► Nuvem e redes / Engenharia / Qualidade ─► Diagrama (zoom)
```

| Para o cliente | Para a equipe |
| --- | --- |
| **Login** com o celular e um código de 6 dígitos (sem CPF e sem senha) | **Login** com o celular cadastrado (dono, barbeiro ou atendente) |
| **Início**: próximo horário, atalhos, serviços com preço e a equipe | **Agenda do dia**: o barbeiro vê só a dele; registrar **atendido** (com valor) ou **falta** |
| **Agendar** em 2 passos: serviço, barbeiro, dia e horário livre → confirmar | **Encaixe** de cliente que ligou ou chegou na porta |
| **Horários**: próximos e histórico, com **cancelar** | **Fechamento do dia** com comissão por barbeiro |
| **Perfil**: dados, área da equipe, servidor, sobre e sair | **Faltas**: histórico com taxa e meta · **Aparência**: cores da barbearia |

**Simulador de WhatsApp** (Perfil ou menu da equipe, com o servidor ligado): mostra o código de acesso e o lembrete que o sistema enviou, deixa responder **SIM** ou **NÃO** e adiantar o relógio para demonstrar o lembrete 24h antes e a liberação do horário (RF-03 e RF-04).

O login fica salvo no aparelho. **Servidor fora do ar?** O app avisa e oferece o **modo demonstração**: funciona sem internet, com dados de exemplo e as mesmas regras do servidor.

### Conteúdo interdisciplinar: "Por dentro do app"

A área **Por dentro do app** (na tela de login, no início do cliente, no perfil e no menu da equipe) explica **como este próprio sistema** usa o conteúdo das disciplinas integradas:

| Seção | Disciplina | Assuntos |
| --- | --- | --- |
| **Nuvem e redes** | Redes de Computadores · Cloud Computing | Cliente e servidor · endereços, portas e DNS · HTTP e API REST (métodos e códigos) · IaaS, PaaS e SaaS · várias barbearias num servidor (multi-inquilino) · disponibilidade e falhas · segurança na rede (HTTPS, token, CORS) |
| **Engenharia de software** | Engenharia e Qualidade de Software | Requisitos funcionais · regras de negócio · histórias de usuário · modelagem UML · arquitetura em camadas · rastreabilidade |
| **Qualidade de software** | Engenharia e Qualidade de Software | ISO/IEC 25010 · pirâmide de testes · métricas medidas · defeitos encontrados · integração contínua |
| **Diagramas do projeto** | Engenharia de Software | 7 diagramas UML com zoom: arquitetura, casos de uso, domínio, dados (DER), estados, sequências |

Ela também mostra a **conexão real do aparelho** (servidor, protocolo) e **mede o tempo de resposta** (latência) do servidor.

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
| `test/telas_test.dart` | Telas e navegação: login, agendamento, login salvo, cancelamento, conflito, equipe por perfil, encaixe, aparência, sessão vencida, perfil, "Por dentro do app" |

Também há o **teste de ponta a ponta com o servidor real** (`testes/e2e/app.e2e.js`, na raiz do repositório). Ele sobe o servidor Node, usa o app no navegador e confere no banco que o agendamento feito no app foi gravado. Resultado em [`capturas/e2e-app.json`](capturas/e2e-app.json) (15 de 15, incluindo o lembrete pelo WhatsApp) e saída dos testes em [`capturas/execucao-testes.txt`](capturas/execucao-testes.txt).

## Estrutura

```
lib/
├── main.dart, app.dart        # inicialização e rotas
├── tema.dart                  # tema escuro + cores da barbearia
├── rotas.dart                 # nomes das rotas e para onde ir ao abrir
├── config.dart                # endereço padrão do servidor
├── estado.dart                # conexão, barbearia escolhida e logins salvos no aparelho
├── conteudo/por_dentro.dart   # textos de "Por dentro do app" (Cloud, Engenharia, Qualidade)
├── dados/
│   ├── repositorio.dart       # contrato único de acesso aos dados
│   ├── api_repositorio.dart   # implementação que chama a API do servidor (http)
│   ├── demo_repositorio.dart  # modo demonstração (offline), com as mesmas regras
│   ├── modelos.dart           # modelos no formato da API
│   └── regras.dart            # regras de negócio usadas no modo offline
├── telas/
│   ├── abertura, escolher_barbearia, login, configuracoes, sobre
│   ├── cliente/               # abas Início, Agendar, Horários, Perfil + confirmar e sucesso
│   ├── equipe/                # painel e abas por perfil
│   └── por_dentro/            # seções e diagramas
├── util/formato.dart          # datas, horas e reais em português
└── widgets/                   # componentes visuais reutilizados
assets/diagramas/              # 7 diagramas UML do projeto (imagens)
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
| ![](capturas/09-inicio-com-proximo-horario.png) | ![](capturas/10-por-dentro-do-app.png) | ![](capturas/11-por-dentro-nuvem.png) | ![](capturas/12-diagrama-arquitetura.png) |
| Próximo horário | Por dentro do app | Nuvem e redes | Diagrama |
| ![](capturas/13-por-dentro-qualidade.png) | ![](capturas/14-login-equipe.png) | ![](capturas/15-dono-agenda.png) | ![](capturas/16-dono-encaixe.png) |
| Qualidade | Login da equipe | Agenda (dono) | Encaixe |
| ![](capturas/17-dono-fechamento.png) | ![](capturas/18-dono-faltas.png) | ![](capturas/19-dono-aparencia-salva.png) | ![](capturas/20-barbeiro-agenda-propria.png) |
| Fechamento | Faltas | Aparência | Agenda (barbeiro) |
| ![](capturas/21-servidor-fora-do-ar.png) | ![](capturas/22-modo-demonstracao.png) | | |
| Servidor fora do ar | Modo demonstração | | |
