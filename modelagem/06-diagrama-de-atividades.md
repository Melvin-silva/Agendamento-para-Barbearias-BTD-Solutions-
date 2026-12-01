# 6. Diagramas de atividades

> Diagramas em Mermaid: o GitHub desenha direto nesta página.

## 6.1 UC-02 — Agendar horário

Raias: **Cliente** e **Sistema**. Corresponde ao [fluxo do UC-02](02-descricao-caso-de-uso.md#uc-02--agendar-horário) e às telas do app: login, **Agendar** e **Confirmar**.

```mermaid
flowchart TD
    inicio((●)) --> logado{Já está<br/>autenticado?}

    subgraph Cliente
        tel[Informa o celular]
        cod[Informa o código<br/>e o nome se for novo]
        esc[Escolhe serviço,<br/>barbeiro e dia]
        hor[Escolhe um horário livre]
        rev[Revisa o resumo<br/>e confirma]
        outro[Escolhe outro<br/>barbeiro ou dia]
    end

    subgraph Sistema
        envia[Gera código de 6 dígitos<br/>válido por 5 min<br/>e envia pelo WhatsApp]
        valida{Código certo<br/>e no prazo?}
        lista[Calcula horários livres<br/>RN-01 e RN-03]
        temHor{Há horário<br/>livre?}
        trans[Abre transação e<br/>verifica conflito de novo]
        livre{Continua<br/>livre?}
        grava[Grava o agendamento<br/>AGENDADO ou CONFIRMADO]
        msg[Mostra a confirmação]
        erroCod[Mostra erro e<br/>oferece novo código]
        erroOcup[Avisa que o horário<br/>foi ocupado]
    end

    logado -- não --> tel --> envia --> cod --> valida
    valida -- não --> erroCod --> tel
    valida -- sim --> esc
    logado -- sim --> esc
    esc --> lista --> temHor
    temHor -- não --> outro --> esc
    temHor -- sim --> hor --> rev --> trans --> livre
    livre -- não --> erroOcup --> lista
    livre -- sim --> grava --> msg --> fim((◉))
```

## 6.2 Rotina de lembretes e liberação (executada a cada minuto)

Corresponde ao [diagrama de sequência 04](04-sequencia-lembrete-whatsapp.puml) e a `src/jobs/agendador.js`.

```mermaid
flowchart TD
    inicio((●)) --> busca1[Busca agendamentos AGENDADO<br/>que começam entre agora+2h e agora+24h]
    busca1 --> cada1{Ainda há<br/>agendamento?}
    cada1 -- sim --> envia[Envia lembrete<br/>pelo WhatsApp]
    envia --> ok{Envio<br/>aceito?}
    ok -- sim --> marca[Grava lembrete e muda para<br/>AGUARDANDO_CONFIRMACAO]
    ok -- não --> mantem[Mantém AGENDADO<br/>tenta de novo no próximo minuto]
    marca --> cada1
    mantem --> cada1
    cada1 -- não --> busca2[Busca AGUARDANDO_CONFIRMACAO<br/>que começam até agora+2h]
    busca2 --> cada2{Ainda há<br/>agendamento?}
    cada2 -- sim --> libera[Muda para LIBERADO<br/>horário volta a ficar livre]
    libera --> avisa[Avisa o barbeiro<br/>pelo WhatsApp]
    avisa --> cada2
    cada2 -- não --> fim((◉))
```

## 6.3 Fechamento do dia (dono ou barbeiro)

```mermaid
flowchart TD
    inicio((●)) --> abre[Usuário abre a aba Fechamento<br/>e escolhe o dia]
    abre --> perfil{Perfil?}
    perfil -- Barbeiro --> filtro[Filtra só os<br/>atendimentos dele]
    perfil -- Dono --> todos[Considera todos<br/>os barbeiros]
    filtro --> soma
    todos --> soma[Soma por barbeiro: quantidade,<br/>total cobrado e comissão gravada]
    soma --> total[Calcula o que fica para a barbearia:<br/>total cobrado − comissões]
    total --> mostra[Exibe cartões e tabela por barbeiro]
    mostra --> fim((◉))
```
