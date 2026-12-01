// Conteúdo da área "Por dentro do app": como este sistema usa os conceitos de
// Redes de Computadores (Cloud Computing) e de Engenharia e Qualidade de Software.
// Os números vêm das evidências do repositório (testes/metricas-de-qualidade.md).

import 'package:material_ui/material_ui.dart';

/// Uma imagem de diagrama do projeto (pasta assets/diagramas).
class Diagrama {
  const Diagrama(this.titulo, this.arquivo, this.descricao);

  final String titulo;
  final String arquivo;
  final String descricao;

  String get caminho => 'assets/diagramas/$arquivo';
}

/// Um assunto dentro de uma seção: resumo + itens (rótulo, explicação).
class Topico {
  const Topico({
    required this.titulo,
    required this.icone,
    required this.resumo,
    this.itens = const [],
    this.diagrama,
  });

  final String titulo;
  final IconData icone;
  final String resumo;
  final List<(String, String)> itens;
  final Diagrama? diagrama;
}

/// Uma seção (uma disciplina integrada).
class Secao {
  const Secao({
    required this.id,
    required this.titulo,
    required this.disciplina,
    required this.icone,
    required this.cor,
    required this.introducao,
    required this.numeros,
    required this.topicos,
  });

  final String id;
  final String titulo;
  final String disciplina;
  final IconData icone;
  final Color cor;
  final String introducao;

  /// Indicadores em destaque no topo da seção: (valor, rótulo).
  final List<(String, String)> numeros;
  final List<Topico> topicos;
}

// ------------------------------------------------------------------ diagramas
const dArquitetura = Diagrama('Arquitetura do sistema', 'arquitetura.png',
    'O app (no celular ou no navegador) fala com a API REST; o servidor aplica as regras e grava no banco.');
const dCasosDeUso = Diagrama('Casos de uso', 'casos-de-uso.png', 'Quem usa o sistema (cliente, dono, barbeiro, atendente) e para quê.');
const dDominio = Diagrama('Modelo de domínio', 'modelo-dominio.png', 'Os conceitos do negócio e como se relacionam.');
const dDados = Diagrama('Modelo de dados (DER)', 'modelo-de-dados.png', 'Tabelas do banco SQLite e suas chaves.');
const dEstados = Diagrama('Estados do agendamento', 'estados-agendamento.png',
    'Agendado → aguardando confirmação → confirmado → concluído, ou faltou / liberado / cancelado.');
const dSequenciaAgendar = Diagrama('Sequência: agendar horário', 'sequencia-agendar.png',
    'O caminho de uma marcação: app → API → serviço → banco, com a verificação de conflito.');
const dSequenciaLembrete = Diagrama('Sequência: lembrete no WhatsApp', 'sequencia-lembrete.png',
    'A rotina que envia o lembrete 24h antes e trata a resposta do cliente.');

const todosOsDiagramas = [dArquitetura, dCasosDeUso, dDominio, dDados, dEstados, dSequenciaAgendar, dSequenciaLembrete];

// ------------------------------------------------------------------ seções
const secaoNuvem = Secao(
  id: 'nuvem',
  titulo: 'Nuvem e redes',
  disciplina: 'Redes de Computadores · Cloud Computing',
  icone: Icons.cloud_rounded,
  cor: Color(0xFF60A5FA),
  introducao: 'O app não guarda a agenda no celular: ele conversa pela rede com um servidor. '
      'É esse servidor que, publicado na nuvem, deixa todas as barbearias usarem o mesmo sistema.',
  numeros: [('HTTP', 'protocolo'), ('JSON', 'formato dos dados'), ('3000', 'porta do servidor')],
  topicos: [
    Topico(
      titulo: 'Cliente e servidor',
      icone: Icons.devices_rounded,
      resumo: 'O app é o cliente: ele pede os dados à API do servidor, que responde em JSON.',
      itens: [
        ('Cliente', 'App Flutter (Android, iOS e navegador), usado pelo cliente e pela equipe.'),
        ('Servidor', 'Node.js com Express: recebe os pedidos e aplica as regras (conflito, lembrete, comissão).'),
        ('Banco de dados', 'SQLite, no servidor. O celular nunca acessa o banco direto.'),
        ('Dados em um lugar só', 'O agendamento feito pelo cliente aparece na hora na agenda da equipe, em outro celular.'),
      ],
      diagrama: dArquitetura,
    ),
    Topico(
      titulo: 'Endereços, portas e DNS',
      icone: Icons.lan_rounded,
      resumo: 'Para achar o servidor, o app precisa do endereço IP (ou nome) e da porta.',
      itens: [
        ('localhost:3000', 'Servidor no mesmo computador (app rodando no navegador).'),
        ('10.0.2.2:3000', 'No emulador Android, 10.0.2.2 é o computador que roda o emulador.'),
        ('192.168.x.x:3000', 'Celular de verdade na mesma rede Wi-Fi: o IP do computador na rede local.'),
        ('Na nuvem', 'Um domínio (ex.: app.btd.com.br) que o DNS traduz para o IP do servidor, na porta 443 (HTTPS).'),
      ],
    ),
    Topico(
      titulo: 'HTTP e a API REST',
      icone: Icons.swap_vert_rounded,
      resumo: 'Cada ação do app vira um pedido HTTP. O código da resposta diz o que aconteceu.',
      itens: [
        ('GET', 'Consultar: serviços, barbeiros, horários livres, agenda do dia.'),
        ('POST', 'Criar ou agir: pedir código, agendar, cancelar, registrar atendimento.'),
        ('PUT', 'Alterar: logo e cores da barbearia.'),
        ('200 / 201', 'Deu certo / foi criado.'),
        ('401', 'Login vencido: o app volta para a tela de login.'),
        ('409', 'Conflito: alguém marcou o mesmo horário antes. O app mostra a lista atualizada.'),
        ('Authorization: Bearer', 'Cabeçalho que leva o token de login em cada pedido.'),
      ],
    ),
    Topico(
      titulo: 'Modelos de serviço: IaaS, PaaS e SaaS',
      icone: Icons.layers_rounded,
      resumo: 'Quanto da infraestrutura fica com o provedor de nuvem e quanto fica com a gente.',
      itens: [
        ('IaaS', 'Infraestrutura como serviço: alugar uma máquina virtual (AWS EC2, Azure VM, Google Compute Engine) e instalar tudo.'),
        ('PaaS', 'Plataforma como serviço: só enviar o código do servidor e o provedor roda (ex.: Render, Heroku, Google App Engine).'),
        ('SaaS', 'Software como serviço: o que o BTD é para as barbearias. Elas assinam e usam pelo app ou navegador, sem instalar servidor.'),
        ('No BTD', 'O servidor pode ir para uma PaaS; as barbearias recebem o sistema como SaaS.'),
      ],
    ),
    Topico(
      titulo: 'Várias barbearias, um servidor (multi-inquilino)',
      icone: Icons.storefront_rounded,
      resumo: 'Cada barbearia é um "inquilino" do mesmo sistema. Os dados ficam separados por barbearia.',
      itens: [
        ('Separação', 'Toda consulta filtra pela barbearia da sessão; ninguém vê dados de outra (RNF-03).'),
        ('Nova barbearia', 'Entra sem mudar o código (RNF-10): é só um novo cadastro.'),
        ('Testado', '8 testes tentam acessar dados de outra barbearia: 0 vazamentos.'),
      ],
    ),
    Topico(
      titulo: 'Disponibilidade e falhas',
      icone: Icons.health_and_safety_rounded,
      resumo: 'Na nuvem, o sistema precisa continuar funcionando mesmo quando algo dá errado.',
      itens: [
        ('Meta', 'Ficar no ar 99,5% do expediente (RNF-02).'),
        ('Sem servidor', 'O app oferece o modo demonstração, com as mesmas regras, para não parar.'),
        ('Tempo limite', 'Se o servidor não responde em 8 segundos, o app avisa em vez de travar.'),
        ('Lembretes', 'Uma falha no WhatsApp não derruba a rotina dos outros lembretes (RNF-08).'),
        ('Escalar', 'Na nuvem dá para ligar mais servidores atrás de um balanceador de carga e fazer backup do banco.'),
      ],
    ),
    Topico(
      titulo: 'Segurança na rede',
      icone: Icons.lock_rounded,
      resumo: 'Os dados passam pela internet, então precisam ir protegidos.',
      itens: [
        ('HTTPS (TLS)', 'Em produção, tudo vai cifrado entre o celular e o servidor.'),
        ('Código de 6 dígitos', 'Vale 5 minutos, uma vez só, e fica guardado como hash (RN-13).'),
        ('Token de login', 'Aleatório, com validade: 12 h para a equipe e 30 dias para o cliente (RNF-06).'),
        ('CORS', 'O servidor diz quais sites podem chamar a API pelo navegador.'),
      ],
    ),
  ],
);

const secaoEngenharia = Secao(
  id: 'engenharia',
  titulo: 'Engenharia de software',
  disciplina: 'Engenharia e Qualidade de Software',
  icone: Icons.architecture_rounded,
  cor: Color(0xFFC084FC),
  introducao: 'Antes do código vieram os requisitos e a modelagem. Cada tela deste app sai de um requisito '
      'escrito e de uma regra de negócio combinada com a barbearia.',
  numeros: [('13', 'requisitos funcionais'), ('16', 'regras de negócio'), ('12', 'histórias de usuário')],
  topicos: [
    Topico(
      titulo: 'Requisitos funcionais',
      icone: Icons.checklist_rounded,
      resumo: 'O que o sistema faz. Cada um tem critérios de aceitação e testes.',
      itens: [
        ('RF-01', 'Agendar horário pelo celular'),
        ('RF-02', 'Impedir conflito de horário'),
        ('RF-03 / RF-04', 'Lembrete 24h antes e liberação do horário não confirmado'),
        ('RF-05 / RF-06', 'Registrar atendimento e fechamento do dia com comissão'),
        ('RF-07', 'Logo e cores da barbearia (aba Aparência)'),
        ('RF-08', 'Login por celular e código, sem CPF'),
        ('RF-09', 'Agenda por perfil'),
        ('RF-10 / RF-13', 'Histórico de faltas e registrar falta'),
        ('RF-11', 'Encaixe pelo atendente'),
        ('RF-12', 'Cancelamento pelo cliente'),
      ],
    ),
    Topico(
      titulo: 'Regras de negócio',
      icone: Icons.gavel_rounded,
      resumo: 'As regras combinadas com a barbearia, que o servidor e o app seguem.',
      itens: [
        ('RN-01', 'Um barbeiro não pode ter dois horários que se sobreponham.'),
        ('RN-03', 'Só horário futuro, dentro do expediente.'),
        ('RN-06', 'Marcado com 2h ou menos de antecedência já nasce confirmado.'),
        ('RN-08', 'O cliente só cancela os próprios horários, antes do início.'),
        ('RN-09', 'Comissão = valor cobrado × percentual do barbeiro, ao centavo.'),
        ('RN-14', 'Permissões por perfil: barbeiro vê só a própria agenda; atendente não vê valores.'),
        ('RN-16', 'A cor principal precisa ter contraste mínimo de 4,5:1 (acessibilidade).'),
      ],
    ),
    Topico(
      titulo: 'Histórias de usuário',
      icone: Icons.record_voice_over_rounded,
      resumo: 'Requisitos contados do ponto de vista de quem usa, com prioridade MoSCoW.',
      itens: [
        ('Cliente', '"Quero marcar pelo celular em poucos passos, sem cadastro, para não precisar ligar."'),
        ('Dono', '"Quero o fechamento do dia com a comissão de cada barbeiro, para largar o caderno."'),
        ('Barbeiro', '"Quero ver só a minha agenda do dia."'),
        ('Atendente', '"Quero encaixar quem chega sem horário, sem conflitar com a agenda."'),
        ('INVEST', 'Cada história foi conferida: independente, negociável, valiosa, estimável, pequena e testável.'),
      ],
      diagrama: dCasosDeUso,
    ),
    Topico(
      titulo: 'Modelagem UML',
      icone: Icons.account_tree_rounded,
      resumo: 'Diagramas que guiaram o código e os testes. Toque em "Ver diagrama" para ampliar.',
      itens: [
        ('Domínio', 'Barbearia, barbeiro, cliente, serviço, agendamento e atendimento.'),
        ('Estados', 'O ciclo de vida do agendamento, usado como "resposta certa" nos testes.'),
        ('Sequência', 'A ordem das chamadas ao agendar e ao enviar o lembrete.'),
        ('Dados', 'O DER com as tabelas do banco.'),
      ],
      diagrama: dEstados,
    ),
    Topico(
      titulo: 'Arquitetura em camadas',
      icone: Icons.view_agenda_rounded,
      resumo: 'Cada parte do código tem uma responsabilidade. Assim dá para mudar uma sem quebrar as outras.',
      itens: [
        ('Telas', 'App Flutter: só mostra e coleta dados.'),
        ('API (web)', 'Rotas HTTP, login e permissões.'),
        ('Serviços', 'As regras de negócio (agenda, lembrete, equipe).'),
        ('Repositórios', 'Acesso ao banco com SQL parametrizado.'),
        ('No app', 'O contrato Repositorio tem duas versões: a da API (servidor) e a do modo demonstração.'),
      ],
      diagrama: dSequenciaAgendar,
    ),
    Topico(
      titulo: 'Rastreabilidade',
      icone: Icons.link_rounded,
      resumo: 'Uma matriz liga cada requisito ao código e aos testes que o verificam.',
      itens: [
        ('Exemplo', 'RF-02 (conflito) → verificação no servidor → teste de 10 pedidos simultâneos → 1 agendamento criado.'),
        ('No app', 'Cada tela do app aponta para o requisito que implementa.'),
      ],
    ),
  ],
);

const secaoQualidade = Secao(
  id: 'qualidade',
  titulo: 'Qualidade de software',
  disciplina: 'Engenharia e Qualidade de Software',
  icone: Icons.verified_rounded,
  cor: Color(0xFF4ADE80),
  introducao: 'Qualidade medida, não só prometida: cada requisito não funcional tem uma meta em número '
      'e uma evidência gerada pelos próprios testes.',
  numeros: [('218', 'testes automatizados'), ('98,2%', 'cobertura de linhas'), ('100%', 'escore de mutação')],
  topicos: [
    Topico(
      titulo: 'ISO/IEC 25010',
      icone: Icons.workspace_premium_rounded,
      resumo: 'O modelo de qualidade usado para escrever os requisitos não funcionais (RNF-01 a RNF-14).',
      itens: [
        ('Adequação funcional', 'Faz o que foi pedido: RF-01 a RF-13 com critérios de aceitação.'),
        ('Eficiência', 'Agenda do dia responde em menos de 200 ms no servidor (medido: 7,9 ms).'),
        ('Usabilidade', 'Agendar em até 3 telas; cores com contraste legível.'),
        ('Confiabilidade', 'Sem duplicidade; falha no WhatsApp não perde lembrete; modo offline no app.'),
        ('Segurança', 'Dados separados por barbearia, código que expira, token com validade.'),
        ('Manutenibilidade', 'Camadas, regras num só lugar e alta cobertura de testes.'),
        ('Portabilidade', 'Windows e Linux; app em Android, iOS e web.'),
        ('Compatibilidade', 'O WhatsApp é um adaptador trocável.'),
      ],
    ),
    Topico(
      titulo: 'Pirâmide de testes',
      icone: Icons.change_history_rounded,
      resumo: 'Muitos testes pequenos e rápidos na base, poucos testes completos no topo.',
      itens: [
        ('Unidade', 'Funções puras: horário, telefone, comissão, contraste, estados.'),
        ('Integração', 'Cada requisito pela API, com banco em memória e relógio parado.'),
        ('Segurança', 'Tentativas de ver dados de outra barbearia, injeção e sessões.'),
        ('Sistema', 'Um dia inteiro da barbearia, de ponta a ponta.'),
        ('Interface', 'O app roda no navegador ligado ao servidor real; o teste clica nas telas e tira capturas.'),
        ('App', '38 testes do app (regras, API, simulador, modo offline e telas) e 15 verificações com o servidor real.'),
      ],
    ),
    Topico(
      titulo: 'Métricas medidas',
      icone: Icons.insights_rounded,
      resumo: 'Os números da última execução, com meta e resultado.',
      itens: [
        ('Testes do servidor', '180 de 180 passando (meta 100%).'),
        ('Testes do app', '38 de 38 passando; análise estática sem avisos.'),
        ('Cobertura', '98,2% das linhas e 92,6% dos desvios (meta 85% e 75%).'),
        ('Mutação', '6 de 6 defeitos de propósito detectados (meta 80%).'),
        ('Desempenho', 'p95 de 7,9 ms na agenda do dia (meta < 200 ms).'),
        ('Concorrência', '10 pedidos simultâneos para o mesmo horário → 1 agendamento.'),
      ],
    ),
    Topico(
      titulo: 'Defeitos encontrados e corrigidos',
      icone: Icons.bug_report_rounded,
      resumo: '10 defeitos registrados, todos corrigidos antes da entrega. Nenhum de severidade alta.',
      itens: [
        ('DEF-01', 'Horário marcado exatamente 2h antes ficava sem lembrete e sem confirmação.'),
        ('DEF-02', 'Um erro na rotina de lembretes interrompia os seguintes.'),
        ('DEF-03', 'Ao sair, o celular anterior continuava no campo do login.'),
        ('DEF-06 a 10', 'No app: textos que estouravam a largura da tela e uma mensagem que cobria as abas, achados pelos testes de tela.'),
      ],
    ),
    Topico(
      titulo: 'Integração contínua',
      icone: Icons.sync_rounded,
      resumo: 'A cada envio ao GitHub, os testes rodam sozinhos (GitHub Actions).',
      itens: [
        ('Servidor', 'Windows e Ubuntu, Node 22 e 24.'),
        ('App', 'flutter analyze e flutter test.'),
        ('Regra', 'Só entra no projeto o que passa em todos os testes.'),
      ],
    ),
  ],
);

const todasAsSecoes = [secaoNuvem, secaoEngenharia, secaoQualidade];
