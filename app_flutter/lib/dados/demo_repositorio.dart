// Modo demonstração (offline): usado quando o servidor não está disponível.
// Aplica as mesmas regras e devolve os mesmos erros que a API do servidor,
// mas guarda tudo na memória do app (os dados voltam ao inicial ao reabrir).

import 'dart:math';

import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/dados/regras.dart';
import 'package:btd_barbearia/dados/repositorio.dart';
import 'package:btd_barbearia/dados/simulador_whatsapp.dart';
import 'package:btd_barbearia/util/formato.dart';

class _Funcionario {
  const _Funcionario(this.id, this.nome, this.telefone, this.perfil, [this.percentualComissao]);
  final int id;
  final String nome;
  final String telefone;
  final Perfil perfil;
  final double? percentualComissao;
}

class _Cliente {
  _Cliente(this.id, this.nome, this.telefone);
  final int id;
  final String nome;
  final String telefone;
}

class _Agendamento {
  _Agendamento({
    required this.id,
    required this.cliente,
    required this.barbeiro,
    required this.servico,
    required this.inicio,
    required this.status,
    required this.origem,
  });

  final int id;
  final _Cliente cliente;
  final _Funcionario barbeiro;
  final Servico servico;
  final DateTime inicio;
  final String origem;
  StatusAgendamento status;
  int? valorCobradoCentavos;
  double? percentualComissao;
  int? valorComissaoCentavos;

  DateTime get fim => inicio.add(Duration(minutes: servico.duracaoMinutos));
}

class _Codigo {
  _Codigo(this.codigo, this.expiraEm, this.tipo);
  final String codigo;
  final DateTime expiraEm;
  final TipoAcesso tipo;
  int tentativas = 0;
}

ErroApi _validacao(String mensagem) => ErroApi(400, 'DADOS_INVALIDOS', mensagem);
ErroApi _regra(String codigo, String mensagem) => ErroApi(422, codigo, mensagem);
const _semPermissao = ErroApi(403, 'SEM_PERMISSAO', 'Você não tem permissão para esta ação.');

class DemoRepositorio implements Repositorio {
  /// [relogio] e [aleatorio] permitem testes determinísticos.
  /// [simularServidor] faz os testes de tela tratarem este repositório como se fosse o servidor.
  DemoRepositorio({DateTime Function()? relogio, Random? aleatorio, this.simularServidor = false})
      : _relogio = relogio ?? DateTime.now,
        _aleatorio = aleatorio ?? Random() {
    _popular();
  }

  final bool simularServidor;

  static const slugDemo = 'barbearia-do-caua';

  final DateTime Function() _relogio;
  final Random _aleatorio;

  Barbearia _barbearia = const Barbearia(
    nome: 'Barbearia do Cauã',
    slug: slugDemo,
    corPrimaria: '#1f2937',
    corSecundaria: '#c9a227',
    abreAs: '09:00',
    fechaAs: '19:00',
  );

  static const _servicos = [
    Servico(id: 1, nome: 'Corte', precoCentavos: 3500, duracaoMinutos: 30),
    Servico(id: 2, nome: 'Barba', precoCentavos: 2500, duracaoMinutos: 30),
    Servico(id: 3, nome: 'Corte + barba', precoCentavos: 5500, duracaoMinutos: 60),
  ];

  static const _equipe = [
    _Funcionario(1, 'Ricardo Lima', '81900000001', Perfil.dono),
    _Funcionario(2, 'Cauã Silva', '81900000002', Perfil.barbeiro, 40),
    _Funcionario(3, 'Rafael Costa', '81900000003', Perfil.barbeiro, 50),
    _Funcionario(4, 'Júlia Santos', '81900000004', Perfil.atendente),
  ];

  final _clientes = <_Cliente>[];
  final _agendamentos = <_Agendamento>[];
  final _codigos = <String, _Codigo>{};
  final _sessoes = <String, (TipoAcesso, int)>{};
  int _proximoId = 1;

  @override
  bool get offline => !simularServidor;

  /// No modo offline não há servidor, então não há simulador de WhatsApp.
  @override
  SimuladorWhatsApp? get simulador => null;

  /// Hora atual com precisão de minuto (como no servidor).
  DateTime get _agora {
    final a = _relogio();
    return DateTime(a.year, a.month, a.day, a.hour, a.minute);
  }

  DateTime get _hoje => DateTime(_agora.year, _agora.month, _agora.day);

  // ------------------------------------------------------------------ dados
  void _popular() {
    const pessoas = {
      'Marcos Oliveira': '81911110001',
      'Paulo Souza': '81911110002',
      'Lucas Ferreira': '81911110003',
      'André Gomes': '81911110004',
      'Gustavo Ramos': '81911110005',
    };
    pessoas.forEach((nome, telefone) => _clientes.add(_Cliente(_clientes.length + 1, nome, telefone)));

    // (dias a partir de hoje, hora, minuto, cliente, barbeiro, serviço, status previsto)
    const agenda = <(int, int, int, String, String, String, StatusAgendamento)>[
      (-7, 9, 30, 'Marcos Oliveira', 'Rafael Costa', 'Corte + barba', StatusAgendamento.concluido),
      (-6, 18, 0, 'Paulo Souza', 'Cauã Silva', 'Corte', StatusAgendamento.faltou),
      (-2, 15, 0, 'Lucas Ferreira', 'Cauã Silva', 'Barba', StatusAgendamento.concluido),
      (-1, 10, 0, 'Marcos Oliveira', 'Cauã Silva', 'Corte', StatusAgendamento.concluido),
      (-1, 11, 0, 'Paulo Souza', 'Rafael Costa', 'Corte + barba', StatusAgendamento.faltou),
      (-1, 16, 0, 'André Gomes', 'Rafael Costa', 'Corte', StatusAgendamento.concluido),
      (0, 9, 0, 'Marcos Oliveira', 'Cauã Silva', 'Corte', StatusAgendamento.concluido),
      (0, 10, 0, 'Lucas Ferreira', 'Rafael Costa', 'Corte + barba', StatusAgendamento.concluido),
      (0, 11, 30, 'André Gomes', 'Cauã Silva', 'Barba', StatusAgendamento.faltou),
      (0, 14, 0, 'Paulo Souza', 'Cauã Silva', 'Corte + barba', StatusAgendamento.concluido),
      (0, 15, 0, 'Gustavo Ramos', 'Rafael Costa', 'Corte', StatusAgendamento.concluido),
      (0, 17, 0, 'Lucas Ferreira', 'Cauã Silva', 'Corte', StatusAgendamento.agendado),
      (1, 10, 0, 'Marcos Oliveira', 'Cauã Silva', 'Corte + barba', StatusAgendamento.agendado),
      (1, 15, 0, 'Paulo Souza', 'Rafael Costa', 'Corte', StatusAgendamento.agendado),
      (1, 16, 0, 'Gustavo Ramos', 'Cauã Silva', 'Corte', StatusAgendamento.agendado),
    ];

    final agora = _agora;
    for (final (dias, h, min, cliente, barbeiro, servico, previsto) in agenda) {
      final s = _servicos.firstWhere((x) => x.nome == servico);
      final inicio = DateTime(agora.year, agora.month, agora.day + dias, h, min);
      final a = _Agendamento(
        id: _proximoId++,
        cliente: _clientes.firstWhere((c) => c.nome == cliente),
        barbeiro: _equipe.firstWhere((f) => f.nome == barbeiro),
        servico: s,
        inicio: inicio,
        origem: 'APP',
        status: _statusReal(inicio, inicio.add(Duration(minutes: s.duracaoMinutos)), previsto, agora),
      );
      if (a.status == StatusAgendamento.concluido) _concluir(a, s.precoCentavos);
      _agendamentos.add(a);
    }
  }

  /// O que já passou fica concluído (ou falta); o que falta menos de 24h está aguardando confirmação.
  static StatusAgendamento _statusReal(DateTime inicio, DateTime fim, StatusAgendamento previsto, DateTime agora) {
    if (!fim.isAfter(agora)) {
      return previsto == StatusAgendamento.faltou ? StatusAgendamento.faltou : StatusAgendamento.concluido;
    }
    if (!inicio.isAfter(agora) || nasceConfirmado(inicio, agora)) return StatusAgendamento.confirmado;
    if (inicio.difference(agora) <= const Duration(hours: 24)) return StatusAgendamento.aguardandoConfirmacao;
    return StatusAgendamento.agendado;
  }

  void _concluir(_Agendamento a, int valor) {
    final percentual = a.barbeiro.percentualComissao ?? 0;
    a
      ..status = StatusAgendamento.concluido
      ..valorCobradoCentavos = valor
      ..percentualComissao = percentual
      ..valorComissaoCentavos = calcularComissao(valor, percentual);
  }

  // --------------------------------------------------------------- apoio
  void _verificarSlug(String slug) {
    if (slug != slugDemo) throw const ErroApi(404, 'NAO_ENCONTRADO', 'Barbearia não encontrada.');
  }

  Servico _servico(int id) => _servicos.firstWhere((s) => s.id == id,
      orElse: () => throw const ErroApi(404, 'NAO_ENCONTRADO', 'Serviço não encontrado.'));

  _Funcionario _barbeiro(int id) => _equipe.firstWhere((f) => f.id == id && f.perfil == Perfil.barbeiro,
      orElse: () => throw const ErroApi(404, 'NAO_ENCONTRADO', 'Barbeiro não encontrado.'));

  (TipoAcesso, int) _sessao(String token) =>
      _sessoes[token] ?? (throw const ErroApi(401, 'NAO_AUTENTICADO', 'Faça login para continuar.'));

  _Cliente _clienteDaSessao(String token) {
    final (tipo, id) = _sessao(token);
    if (tipo != TipoAcesso.cliente) throw _semPermissao;
    return _clientes.firstWhere((c) => c.id == id);
  }

  _Funcionario _funcionarioDaSessao(String token, [Set<Perfil>? perfis]) {
    final (tipo, id) = _sessao(token);
    if (tipo != TipoAcesso.funcionario) throw _semPermissao;
    final f = _equipe.firstWhere((x) => x.id == id);
    if (perfis != null && !perfis.contains(f.perfil)) throw _semPermissao;
    return f;
  }

  DateTime _lerData(String data) {
    try {
      return lerData(data);
    } on FormatException {
      throw _validacao('Data inválida. Use o formato AAAA-MM-DD.');
    }
  }

  Iterable<(DateTime, DateTime)> _ocupados(int barbeiroId) => _agendamentos
      .where((a) => a.barbeiro.id == barbeiroId && a.status.ocupaHorario)
      .map((a) => (a.inicio, a.fim));

  AgendamentoCliente _paraCliente(_Agendamento a) => AgendamentoCliente(
        id: a.id,
        inicio: a.inicio,
        fim: a.fim,
        status: a.status,
        servico: a.servico.nome,
        precoCentavos: a.servico.precoCentavos,
        barbeiro: a.barbeiro.nome,
        barbearia: _barbearia.nome,
      );

  AgendamentoEquipe _paraEquipe(_Agendamento a) => AgendamentoEquipe(
        id: a.id,
        inicio: a.inicio,
        fim: a.fim,
        status: a.status,
        origem: a.origem,
        barbeiroId: a.barbeiro.id,
        barbeiro: a.barbeiro.nome,
        clienteNome: a.cliente.nome,
        clienteTelefone: telefoneFormatado(a.cliente.telefone),
        servicoNome: a.servico.nome,
        precoCentavos: a.servico.precoCentavos,
        valorCobradoCentavos: a.valorCobradoCentavos,
        valorComissaoCentavos: a.valorComissaoCentavos,
      );

  Usuario _usuarioCliente(_Cliente c) =>
      Usuario(id: c.id, nome: c.nome, telefone: telefoneFormatado(c.telefone), perfil: Perfil.cliente);

  Usuario _usuarioFuncionario(_Funcionario f) => Usuario(id: f.id, nome: f.nome, perfil: f.perfil);

  // ------------------------------------------------------------ públicas
  @override
  Future<String> agora() async => escreverDataHora(_agora);

  @override
  Future<List<BarbeariaResumo>> listarBarbearias() async => [BarbeariaResumo(nome: _barbearia.nome, slug: slugDemo)];

  @override
  Future<Barbearia> barbearia(String slug) async {
    _verificarSlug(slug);
    return _barbearia;
  }

  @override
  Future<List<Servico>> servicos(String slug) async {
    _verificarSlug(slug);
    return List.of(_servicos);
  }

  @override
  Future<List<Barbeiro>> barbeiros(String slug) async {
    _verificarSlug(slug);
    return [
      for (final f in _equipe)
        if (f.perfil == Perfil.barbeiro) Barbeiro(id: f.id, nome: f.nome),
    ];
  }

  @override
  Future<List<String>> horariosLivres(String slug,
      {required int barbeiroId, required int servicoId, required String data}) async {
    _verificarSlug(slug);
    final dia = _lerData(data);
    final b = _barbeiro(barbeiroId);
    final s = _servico(servicoId);
    if (dia.isBefore(_hoje) || dia.isAfter(_hoje.add(const Duration(days: diasMaximosAntecedencia)))) return [];
    return [
      for (final h in calcularHorariosLivres(dia: dia, duracaoMinutos: s.duracaoMinutos, ocupados: _ocupados(b.id), agora: _agora))
        hora(h),
    ];
  }

  @override
  Future<PedidoCodigo> pedirCodigo(String slug, {required String telefone, required TipoAcesso tipo}) async {
    _verificarSlug(slug);
    final numero = normalizarTelefone(telefone) ?? (throw _validacao('Informe um celular válido com DDD.'));
    const mensagemEquipe = 'Se o número for da equipe, o código chegará pelo WhatsApp.';
    if (tipo == TipoAcesso.funcionario && !_equipe.any((f) => f.telefone == numero)) {
      return const PedidoCodigo(mensagem: mensagemEquipe);
    }
    final codigo = (_aleatorio.nextInt(900000) + 100000).toString();
    _codigos[numero] = _Codigo(codigo, _agora.add(const Duration(minutes: 5)), tipo);
    return tipo == TipoAcesso.cliente
        ? PedidoCodigo(
            mensagem: 'Enviamos um código pelo WhatsApp.',
            clienteNovo: !_clientes.any((c) => c.telefone == numero),
            codigoDemonstracao: codigo,
          )
        : PedidoCodigo(mensagem: mensagemEquipe, codigoDemonstracao: codigo);
  }

  @override
  Future<Sessao> verificarCodigo(String slug,
      {required String telefone, required String codigo, required TipoAcesso tipo, String? nome}) async {
    _verificarSlug(slug);
    final numero = normalizarTelefone(telefone);
    if (numero == null || !RegExp(r'^\d{6}$').hasMatch(codigo)) {
      throw _validacao('Informe o celular e o código de 6 dígitos.');
    }
    final registro = _codigos[numero];
    if (registro == null || registro.tipo != tipo || !_agora.isBefore(registro.expiraEm)) {
      throw const ErroApi(401, 'CODIGO_EXPIRADO', 'Código expirado ou inexistente. Peça um novo código.');
    }
    if (registro.tentativas >= 5) {
      throw const ErroApi(429, 'CODIGO_BLOQUEADO', 'Muitas tentativas erradas. Peça um novo código.');
    }
    if (registro.codigo != codigo) {
      registro.tentativas++;
      throw const ErroApi(401, 'CODIGO_INVALIDO', 'Código incorreto. Confira e tente de novo.');
    }

    final Usuario usuario;
    if (tipo == TipoAcesso.cliente) {
      var cliente = _clientes.where((c) => c.telefone == numero).firstOrNull;
      if (cliente == null) {
        final nomeLimpo = (nome ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
        if (nomeLimpo.length < 2) throw _validacao('Informe o nome (de 2 a 80 letras).');
        cliente = _Cliente(_clientes.length + 1, nomeLimpo, numero);
        _clientes.add(cliente);
      }
      usuario = _usuarioCliente(cliente);
    } else {
      usuario = _usuarioFuncionario(_equipe.firstWhere((f) => f.telefone == numero));
    }
    _codigos.remove(numero);
    final token = [for (var i = 0; i < 32; i++) _aleatorio.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
    _sessoes[token] = (tipo, usuario.id);
    return Sessao(token: token, usuario: usuario);
  }

  // -------------------------------------------------------------- sessão
  @override
  Future<Usuario> eu(String token) async {
    final (tipo, id) = _sessao(token);
    return tipo == TipoAcesso.cliente
        ? _usuarioCliente(_clientes.firstWhere((c) => c.id == id))
        : _usuarioFuncionario(_equipe.firstWhere((f) => f.id == id));
  }

  @override
  Future<void> sair(String token) async => _sessoes.remove(token);

  // ------------------------------------------------------------- cliente
  /// RF-01, RF-02, RN-01, RN-03, RN-06.
  _Agendamento _criar(_Cliente cliente,
      {required int barbeiroId, required int servicoId, required String inicio, required bool encaixe}) {
    final DateTime ini;
    try {
      ini = lerDataHora(inicio);
    } on FormatException {
      throw _validacao('Horário inválido. Use o formato AAAA-MM-DD HH:MM.');
    }
    final b = _barbeiro(barbeiroId);
    final s = _servico(servicoId);
    final agora = _agora;
    if (!ini.isAfter(agora)) throw _regra('HORARIO_PASSADO', 'Esse horário já passou. Escolha outro.');
    if (ini.difference(agora) > const Duration(days: diasMaximosAntecedencia)) {
      throw _regra('MUITO_DISTANTE', 'Só é possível marcar com até $diasMaximosAntecedencia dias de antecedência.');
    }
    final fim = ini.add(Duration(minutes: s.duracaoMinutos));
    final minutoInicio = ini.hour * 60 + ini.minute;
    final minutoFim = fim.hour * 60 + fim.minute;
    if (!mesmoDia(ini, fim) || minutoInicio < abreAsMinutos || minutoFim > fechaAsMinutos) {
      throw _regra('FORA_DO_EXPEDIENTE', 'A barbearia atende das ${_barbearia.abreAs} às ${_barbearia.fechaAs}.');
    }
    if (!encaixe && (minutoInicio - abreAsMinutos) % intervaloMinutos != 0) {
      throw _validacao('Escolha um dos horários da lista.');
    }
    if (existeConflito(_ocupados(b.id), ini, fim)) {
      throw const ErroApi(
          409, 'HORARIO_OCUPADO', 'Esse horário não está mais disponível para este barbeiro. Escolha outro.');
    }
    final a = _Agendamento(
      id: _proximoId++,
      cliente: cliente,
      barbeiro: b,
      servico: s,
      inicio: ini,
      origem: encaixe ? 'ENCAIXE' : 'APP',
      status: encaixe || nasceConfirmado(ini, agora) ? StatusAgendamento.confirmado : StatusAgendamento.agendado,
    );
    _agendamentos.add(a);
    return a;
  }

  @override
  Future<AgendamentoCliente> agendar(String token,
      {required int barbeiroId, required int servicoId, required String inicio}) async {
    final cliente = _clienteDaSessao(token);
    return _paraCliente(_criar(cliente, barbeiroId: barbeiroId, servicoId: servicoId, inicio: inicio, encaixe: false));
  }

  @override
  Future<List<AgendamentoCliente>> meusAgendamentos(String token) async {
    final cliente = _clienteDaSessao(token);
    return [
      for (final a in _agendamentos.where((a) => a.cliente.id == cliente.id).toList()
        ..sort((x, y) => y.inicio.compareTo(x.inicio)))
        _paraCliente(a),
    ];
  }

  @override
  Future<AgendamentoCliente> cancelar(String token, int agendamentoId) async {
    final cliente = _clienteDaSessao(token);
    final a = _agendamentos.where((x) => x.id == agendamentoId && x.cliente.id == cliente.id).firstOrNull ??
        (throw const ErroApi(404, 'NAO_ENCONTRADO', 'Agendamento não encontrado.'));
    if (!a.inicio.isAfter(_agora)) {
      throw _regra('JA_INICIADO', 'Não é possível cancelar um horário que já começou ou já passou.');
    }
    if (!a.status.ativo) throw _regra('TRANSICAO_INVALIDA', 'Este agendamento não pode mais ser cancelado.');
    a.status = StatusAgendamento.cancelado;
    return _paraCliente(a);
  }

  // -------------------------------------------------------------- equipe
  @override
  Future<List<Barbeiro>> barbeirosDoPainel(String token) async {
    _funcionarioDaSessao(token);
    return barbeiros(slugDemo);
  }

  @override
  Future<List<AgendamentoEquipe>> agendaDoDia(String token, {required String data, int? barbeiroId}) async {
    final f = _funcionarioDaSessao(token);
    final dia = _lerData(data);
    var filtro = barbeiroId;
    if (f.perfil == Perfil.barbeiro) {
      if (filtro != null && filtro != f.id) {
        throw const ErroApi(403, 'SEM_PERMISSAO', 'Você só pode ver a sua própria agenda.');
      }
      filtro = f.id;
    }
    final lista = _agendamentos
        .where((a) => mesmoDia(a.inicio, dia) && (filtro == null || a.barbeiro.id == filtro))
        .toList()
      ..sort((x, y) {
        final porHora = x.inicio.compareTo(y.inicio);
        return porHora != 0 ? porHora : x.barbeiro.nome.compareTo(y.barbeiro.nome);
      });
    return [for (final a in lista) _paraEquipe(a)];
  }

  _Agendamento _paraAlterar(_Funcionario f, int id) {
    final a = _agendamentos.where((x) => x.id == id).firstOrNull ??
        (throw const ErroApi(404, 'NAO_ENCONTRADO', 'Agendamento não encontrado.'));
    if (f.perfil == Perfil.barbeiro && a.barbeiro.id != f.id) {
      throw const ErroApi(403, 'SEM_PERMISSAO', 'Você só pode alterar os seus próprios atendimentos.');
    }
    if (a.inicio.isAfter(_agora)) {
      throw _regra('AINDA_NAO_COMECOU', 'Só é possível registrar depois do horário de início.');
    }
    if (!a.status.ativo) {
      throw _regra('TRANSICAO_INVALIDA', 'Este agendamento está ${a.status.texto.toLowerCase()} e não pode mudar.');
    }
    return a;
  }

  @override
  Future<AgendamentoEquipe> registrarAtendimento(String token, int agendamentoId, {int? valorCobradoCentavos}) async {
    final f = _funcionarioDaSessao(token, {Perfil.dono, Perfil.barbeiro});
    final a = _paraAlterar(f, agendamentoId);
    final valor = valorCobradoCentavos ?? a.servico.precoCentavos;
    if (valor < 0 || valor > 1000000) throw _validacao('Valor cobrado inválido.');
    _concluir(a, valor);
    return _paraEquipe(a);
  }

  @override
  Future<AgendamentoEquipe> registrarFalta(String token, int agendamentoId) async {
    final f = _funcionarioDaSessao(token);
    final a = _paraAlterar(f, agendamentoId)..status = StatusAgendamento.faltou;
    return _paraEquipe(a);
  }

  @override
  Future<AgendamentoEquipe> encaixar(String token,
      {required String telefone,
      String? nome,
      required int barbeiroId,
      required int servicoId,
      required String inicio}) async {
    _funcionarioDaSessao(token, {Perfil.dono, Perfil.atendente});
    final numero = normalizarTelefone(telefone) ?? (throw _validacao('Informe o celular do cliente com DDD.'));
    final existente = _clientes.where((c) => c.telefone == numero).firstOrNull;
    final nomeLimpo = (nome ?? '').trim();
    if (existente == null && nomeLimpo.length < 2) throw _validacao('Informe o nome (de 2 a 80 letras).');
    final cliente = existente ?? _Cliente(_clientes.length + 1, nomeLimpo, numero);
    final a = _criar(cliente, barbeiroId: barbeiroId, servicoId: servicoId, inicio: inicio, encaixe: true);
    if (existente == null) _clientes.add(cliente); // só cadastra se o encaixe deu certo
    return _paraEquipe(a);
  }

  @override
  Future<Fechamento> fechamento(String token, {required String data}) async {
    final f = _funcionarioDaSessao(token, {Perfil.dono, Perfil.barbeiro});
    final dia = _lerData(data);
    final porBarbeiro = <String, List<_Agendamento>>{};
    for (final a in _agendamentos) {
      if (a.status != StatusAgendamento.concluido || !mesmoDia(a.inicio, dia)) continue;
      if (f.perfil == Perfil.barbeiro && a.barbeiro.id != f.id) continue;
      porBarbeiro.putIfAbsent(a.barbeiro.nome, () => []).add(a);
    }
    final nomes = porBarbeiro.keys.toList()..sort();
    final linhas = [
      for (final nome in nomes)
        LinhaFechamento(
          barbeiro: nome,
          quantidade: porBarbeiro[nome]!.length,
          totalCobradoCentavos: porBarbeiro[nome]!.fold(0, (s, a) => s + a.valorCobradoCentavos!),
          totalComissaoCentavos: porBarbeiro[nome]!.fold(0, (s, a) => s + a.valorComissaoCentavos!),
          atendimentos: [
            for (final a in porBarbeiro[nome]!..sort((x, y) => x.inicio.compareTo(y.inicio)))
              ItemFechamento(
                inicio: a.inicio,
                cliente: a.cliente.nome,
                servico: a.servico.nome,
                valorCobradoCentavos: a.valorCobradoCentavos!,
                percentualComissao: a.percentualComissao!,
                valorComissaoCentavos: a.valorComissaoCentavos!,
              ),
          ],
        ),
    ];
    final cobrado = linhas.fold(0, (s, l) => s + l.totalCobradoCentavos);
    final comissao = linhas.fold(0, (s, l) => s + l.totalComissaoCentavos);
    return Fechamento(
      data: data,
      barbeiros: linhas,
      quantidade: linhas.fold(0, (s, l) => s + l.quantidade),
      totalCobradoCentavos: cobrado,
      totalComissaoCentavos: comissao,
      totalBarbeariaCentavos: cobrado - comissao,
    );
  }

  @override
  Future<HistoricoFaltas> historicoDeFaltas(String token) async {
    _funcionarioDaSessao(token, {Perfil.dono});
    final desde = _hoje.subtract(const Duration(days: 60));
    TaxaFaltas taxa({required bool nobre}) {
      var faltas = 0;
      var comparecimentos = 0;
      for (final a in _agendamentos) {
        if (a.inicio.isBefore(desde) || !a.inicio.isBefore(_agora)) continue;
        // Horário nobre (hipótese P-02): sexta das 17h às 20h e sábado inteiro.
        final ehNobre = a.inicio.weekday == DateTime.saturday ||
            (a.inicio.weekday == DateTime.friday && a.inicio.hour >= 17 && a.inicio.hour < 20);
        if (nobre && !ehNobre) continue;
        if (a.status == StatusAgendamento.faltou) faltas++;
        if (a.status == StatusAgendamento.concluido) comparecimentos++;
      }
      final total = faltas + comparecimentos;
      return TaxaFaltas(
        faltas: faltas,
        comparecimentos: comparecimentos,
        percentual: total == 0 ? 0 : (faltas * 1000 / total).round() / 10,
      );
    }

    final clientes = <FaltasCliente>[];
    for (final c in _clientes) {
      final dele = _agendamentos.where((a) => a.cliente.id == c.id).toList();
      if (dele.isEmpty) continue;
      final faltas = dele.where((a) => a.status == StatusAgendamento.faltou).toList();
      clientes.add(FaltasCliente(
        nome: c.nome,
        telefone: telefoneFormatado(c.telefone),
        totalAgendamentos: dele.length,
        faltas: faltas.length,
        atendimentosConcluidos: dele.where((a) => a.status == StatusAgendamento.concluido).length,
        ultimaFalta: faltas.isEmpty ? null : faltas.map((a) => a.inicio).reduce((x, y) => x.isAfter(y) ? x : y),
      ));
    }
    clientes.sort((x, y) {
      final porFaltas = y.faltas.compareTo(x.faltas);
      return porFaltas != 0 ? porFaltas : x.nome.compareTo(y.nome);
    });
    return HistoricoFaltas(
      geral: taxa(nobre: false),
      horarioNobre: taxa(nobre: true),
      metaPercentual: 10,
      clientes: clientes,
    );
  }

  @override
  Future<Barbearia> salvarAparencia(String token,
      {String? logoUrl, required String corPrimaria, required String corSecundaria}) async {
    _funcionarioDaSessao(token, {Perfil.dono});
    if (!ehCorHex(corPrimaria) || !ehCorHex(corSecundaria)) {
      throw _validacao('As cores devem estar no formato #RRGGBB.');
    }
    if (contraste(corPrimaria, '#ffffff') < 4.5) {
      throw _regra('CONTRASTE_INSUFICIENTE',
          'A cor primária é clara demais: o texto branco ficaria ilegível. Escolha um tom mais escuro.');
    }
    final logo = (logoUrl ?? '').trim();
    if (logo.isNotEmpty && !logo.startsWith('https://')) {
      throw _validacao('O logo precisa ser um endereço https://.');
    }
    _barbearia = Barbearia(
      nome: _barbearia.nome,
      slug: slugDemo,
      logoUrl: logo.isEmpty ? null : logo,
      corPrimaria: corPrimaria.toLowerCase(),
      corSecundaria: corSecundaria.toLowerCase(),
      abreAs: _barbearia.abreAs,
      fechaAs: _barbearia.fechaAs,
    );
    return _barbearia;
  }
}
