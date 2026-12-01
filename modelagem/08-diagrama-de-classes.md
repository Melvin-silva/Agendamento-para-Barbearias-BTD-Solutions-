# 8. Diagrama de classes (implementação)

> Classes reais do código em `src/`. O modelo conceitual (domínio) está em [03-modelo-dominio.puml](03-modelo-dominio.puml).
> Em Mermaid: o GitHub desenha direto nesta página.

## 8.1 Serviços (regras de negócio) e suas dependências

```mermaid
classDiagram
    direction LR

    class AutenticacaoServico {
        -repos
        -whatsapp : CanalWhatsApp
        -relogio : Relogio
        -modoDemonstracao : boolean
        +solicitarCodigo(pedido) Resposta
        +verificarCodigo(pedido) Sessao
        +obterSessao(token) Sessao
        +encerrarSessao(token)
    }
    class AgendaServico {
        -repos
        -relogio : Relogio
        -transacao
        +listarServicos(barbeariaId) Servico[]
        +listarBarbeiros(barbeariaId) Barbeiro[]
        +horariosLivres(consulta) String[]
        +agendar(pedido) Agendamento
        +encaixar(pedido) Agendamento
        +cancelarPeloCliente(pedido) Agendamento
        +listarDoCliente(barbeariaId, clienteId)
    }
    class LembreteServico {
        -repos
        -whatsapp : CanalWhatsApp
        -relogio : Relogio
        -transacao
        +enviarLembretes() Contagem
        +liberarNaoConfirmados() Contagem
        +processarResposta(mensagem) Resultado
    }
    class EquipeServico {
        -repos
        -relogio : Relogio
        -transacao
        +agendaDoDia(consulta) Agendamento[]
        +registrarAtendimento(pedido) Agendamento
        +registrarFalta(pedido) Agendamento
        +fechamentoDoDia(consulta) Fechamento
        +historicoDeFaltas(barbeariaId) Historico
    }
    class BarbeariaServico {
        -repos
        +listar() Barbearia[]
        +obterPorSlug(slug) Barbearia
        +obterPorId(id) Barbearia
        +configurarVisual(pedido) Barbearia
    }
    class CanalWhatsApp {
        <<interface>>
        +enviar(barbeariaId, telefone, texto)
        +registrarRecebida(barbeariaId, telefone, texto)
    }
    class WhatsAppSimulado {
        +enviar(barbeariaId, telefone, texto)
        +registrarRecebida(barbeariaId, telefone, texto)
        +conversa(barbeariaId, telefone)
    }
    class Relogio {
        <<interface>>
        +agora() String
        +avancar(minutos)
        +reiniciar()
    }
    class Agendador {
        +iniciarAgendador(lembreteServico, intervaloMs)
        +executar()
        +parar()
    }

    CanalWhatsApp <|.. WhatsAppSimulado
    AutenticacaoServico --> CanalWhatsApp
    LembreteServico --> CanalWhatsApp
    AutenticacaoServico --> Relogio
    AgendaServico --> Relogio
    LembreteServico --> Relogio
    EquipeServico --> Relogio
    Agendador --> LembreteServico
```

Cada método recebe um objeto com os campos nomeados (ex.: `agendar({ barbearia, clienteId, barbeiroId, servicoId, inicio, origem })`).

| Método | Requisito |
| --- | --- |
| `AutenticacaoServico.solicitarCodigo` / `verificarCodigo` | RF-08, RN-13, RNF-05 |
| `AutenticacaoServico.obterSessao` / `encerrarSessao` | RNF-06 |
| `AgendaServico.horariosLivres` | RF-01, RN-03 |
| `AgendaServico.agendar` | RF-01, RF-02, RN-01, RN-06 |
| `AgendaServico.encaixar` | RF-11, RN-15 |
| `AgendaServico.cancelarPeloCliente` | RF-12, RN-08 |
| `LembreteServico.enviarLembretes` | RF-03, RN-04, RNF-08 |
| `LembreteServico.liberarNaoConfirmados` | RF-04, RN-05 |
| `LembreteServico.processarResposta` | RF-03, RF-12, RN-07 |
| `EquipeServico.agendaDoDia` | RF-09, RN-14 |
| `EquipeServico.registrarAtendimento` | RF-05, RN-09, RN-11 |
| `EquipeServico.registrarFalta` | RF-13, RN-11 |
| `EquipeServico.fechamentoDoDia` | RF-06, RN-10 |
| `EquipeServico.historicoDeFaltas` | RF-10, RN-12 |
| `BarbeariaServico.configurarVisual` | RF-07, RN-16 |

## 8.2 Repositórios (acesso ao banco)

Cada repositório recebe a conexão `DatabaseSync` (SQLite) e só usa SQL parametrizado. Toda busca por id recebe também o `barbeariaId` (RNF-03).

```mermaid
classDiagram
    direction TB

    class Repositorios {
        +barbearias : BarbeariaRepositorio
        +funcionarios : FuncionarioRepositorio
        +clientes : ClienteRepositorio
        +servicos : ServicoRepositorio
        +agendamentos : AgendamentoRepositorio
        +lembretes : LembreteRepositorio
        +atendimentos : AtendimentoRepositorio
        +codigos : CodigoAcessoRepositorio
        +sessoes : SessaoRepositorio
        +mensagens : MensagemRepositorio
    }
    class AgendamentoRepositorio {
        +inserir(dados) id
        +buscarDetalhado(barbeariaId, id)
        +existeConflito(barbeiroId, inicio, fim) boolean
        +listarOcupadosNoDia(barbeiroId, data)
        +listarDoDia(barbeariaId, data, barbeiroId)
        +listarDoCliente(barbeariaId, clienteId)
        +atualizarStatus(id, novo, agora, esperado) int
        +listarParaLembrete(depoisDe, ate)
        +listarParaLiberacao(ate)
        +proximoAguardandoDoCliente(barbeariaId, clienteId, agora)
        +resumoFaltasPorCliente(barbeariaId)
        +contarFaltasEComparecimentos(barbeariaId, desde, ate, nobre)
    }
    class BarbeariaRepositorio {
        +inserir(dados)
        +buscarPorId(id)
        +buscarPorSlug(slug)
        +listar()
        +atualizarVisual(id, visual)
    }
    class FuncionarioRepositorio {
        +inserir(dados)
        +buscarPorId(barbeariaId, id)
        +buscarAtivoPorTelefone(barbeariaId, telefone)
        +listarBarbeiros(barbeariaId)
        +listarTodos(barbeariaId)
    }
    class ClienteRepositorio {
        +inserir(dados)
        +buscarPorId(barbeariaId, id)
        +buscarPorTelefone(barbeariaId, telefone)
        +listarTodos(barbeariaId)
    }
    class ServicoRepositorio {
        +inserir(dados)
        +buscarPorId(barbeariaId, id)
        +listarAtivos(barbeariaId)
    }
    class LembreteRepositorio {
        +inserir(agendamentoId, enviadoEm)
        +registrarResposta(agendamentoId, respondidoEm, resposta)
        +buscarPorAgendamento(agendamentoId)
    }
    class AtendimentoRepositorio {
        +inserir(dados)
        +listarDoDia(barbeariaId, data, barbeiroId)
    }
    class CodigoAcessoRepositorio {
        +contarDesde(barbeariaId, telefone, desde) int
        +invalidarAnteriores(barbeariaId, telefone, agora)
        +inserir(dados)
        +buscarVigente(barbeariaId, telefone, tipo)
        +registrarTentativa(id)
        +marcarUsado(id, agora)
    }
    class SessaoRepositorio {
        +inserir(dados)
        +buscar(tokenHash)
        +remover(tokenHash)
    }
    class MensagemRepositorio {
        +inserir(dados)
        +listarConversa(barbeariaId, telefone)
    }

    Repositorios *-- AgendamentoRepositorio
    Repositorios *-- BarbeariaRepositorio
    Repositorios *-- FuncionarioRepositorio
    Repositorios *-- ClienteRepositorio
    Repositorios *-- ServicoRepositorio
    Repositorios *-- LembreteRepositorio
    Repositorios *-- AtendimentoRepositorio
    Repositorios *-- CodigoAcessoRepositorio
    Repositorios *-- SessaoRepositorio
    Repositorios *-- MensagemRepositorio
```

## 8.3 Domínio e utilitários

```mermaid
classDiagram
    class StatusAgendamento {
        <<enumeration>>
        AGENDADO
        AGUARDANDO_CONFIRMACAO
        CONFIRMADO
        CONCLUIDO
        FALTOU
        LIBERADO
        CANCELADO
    }
    class statusAgendamento_js {
        <<module>>
        +STATUS_QUE_OCUPAM_HORARIO
        +TRANSICOES
        +podeTransitar(de, para) boolean
    }
    class regras_js {
        <<module>>
        +ANTECEDENCIA_LEMBRETE_MIN = 1440
        +LIMITE_CONFIRMACAO_MIN = 120
        +VALIDADE_CODIGO_MIN = 5
        +MAX_TENTATIVAS_CODIGO = 5
        +MAX_CODIGOS_POR_HORA = 5
        +DIAS_MAXIMOS_ANTECEDENCIA = 60
        +CONTRASTE_MINIMO = 4.5
    }
    class validacoes_js {
        <<module>>
        +paraId(valor)
        +validarNome(nome)
        +transitar(repos, agendamento, novoStatus, agora)
    }
    class ErroNegocio {
        +status : int
        +codigo : String
        +message : String
    }
    class utils {
        <<module>>
        +normalizarTelefone(valor) RD-02
        +calcularComissao(valorCentavos, percentual) RN-09
        +contraste(corA, corB) RN-16
        +somarMinutos(dataHora, minutos) RD-04
    }

    statusAgendamento_js ..> StatusAgendamento
    validacoes_js ..> statusAgendamento_js
    validacoes_js ..> ErroNegocio
    Error <|-- ErroNegocio
```
