# 10. Arquitetura — componentes e implantação

> Decisões e tecnologias explicadas em [docs/08-arquitetura.md](../docs/08-arquitetura.md).
> Em Mermaid: o GitHub desenha direto nesta página.

## 10.1 Diagrama de componentes

```mermaid
flowchart LR
    subgraph Servidor["Servidor Node.js (um processo)"]
        direction TB
        WEB["Web: rotas e middlewares<br/>autenticação, perfis, segurança"]
        SRV["Serviços: Autenticação, Agenda,<br/>Lembrete, Equipe, Barbearia"]
        DOM["Domínio: regras, máquina de estados"]
        REP["Repositórios: SQL parametrizado"]
        JOB["Agendador<br/>(a cada minuto)"]
        ADP["Adaptador WhatsApp<br/>(simulado)"]
    end

    subgraph Celular["Celular (Android / iOS) ou navegador"]
        APP["App Flutter<br/>cliente, equipe e simulador de WhatsApp<br/>modo offline se o servidor cair (D-08)"]
    end

    DB[("SQLite<br/>dados/barbearia.db")]
    WA["WhatsApp Business API<br/>(futuro, RES-03)"]
    APP -- "HTTP/JSON + token" --> WEB

    WEB --> SRV
    JOB --> SRV
    SRV --> DOM
    SRV --> REP
    SRV --> ADP
    REP --> DB
    ADP -. "troca do adaptador" .-> WA
    WA -. "webhook com token" .-> WEB
```

## 10.2 Diagrama de implantação

```mermaid
flowchart TB
    subgraph Cliente["Dispositivo do usuário"]
        BR["App Flutter<br/>Android / iOS / navegador"]
    end
    subgraph Host["Servidor (Windows, Linux ou macOS)"]
        NODE["Node.js 22.13+<br/>npm start → src/server.js<br/>porta 3000"]
        ARQ[("Arquivo SQLite<br/>dados/barbearia.db")]
        NODE --- ARQ
    end
    subgraph CI["GitHub"]
        REPO["Repositório"]
        GA["GitHub Actions<br/>testes em Ubuntu e Windows,<br/>Node 22 e 24"]
        REPO --> GA
    end

    BR -- "HTTPS (produção) / HTTP (local)" --> NODE
```
