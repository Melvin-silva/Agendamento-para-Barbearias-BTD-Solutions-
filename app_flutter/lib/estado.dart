// Estado global do app: de onde vêm os dados (servidor ou modo offline),
// qual barbearia está aberta e quem está logado. Guarda o essencial no aparelho
// (shared_preferences) para o login continuar valendo ao reabrir o app.

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:btd_barbearia/config.dart';
import 'package:btd_barbearia/dados/api_repositorio.dart';
import 'package:btd_barbearia/dados/demo_repositorio.dart';
import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/dados/repositorio.dart';

typedef CriarRepositorioApi = Repositorio Function(String servidor);
typedef CriarRepositorioDemo = Repositorio Function();

class AppEstado extends ChangeNotifier {
  AppEstado({
    required this.preferencias,
    CriarRepositorioApi? criarApi,
    CriarRepositorioDemo? criarDemo,
  })  : _criarApi = criarApi ?? ((url) => ApiRepositorio(url)),
        _criarDemo = criarDemo ?? (() => DemoRepositorio()),
        servidor = preferencias.getString(_chaveServidor) ?? servidorPadrao;

  static const _chaveServidor = 'servidor';

  final SharedPreferences preferencias;
  final CriarRepositorioApi _criarApi;
  final CriarRepositorioDemo _criarDemo;

  /// Endereço do servidor em uso (ou o último tentado).
  String servidor;

  Repositorio? _repositorio;
  List<BarbeariaResumo> barbearias = const [];
  Barbearia? barbearia;
  Sessao? cliente;
  Sessao? equipe;

  Repositorio get repositorio => _repositorio ?? (throw StateError('App ainda não conectado.'));
  bool get conectado => _repositorio != null;
  bool get offline => _repositorio?.offline ?? false;

  String _chave(String nome) => '${offline ? 'demo' : servidor}|$nome';
  String _chaveSessao(TipoAcesso tipo) => _chave('${tipo.api}|${barbearia?.slug}');

  /// Conecta ao servidor e restaura a barbearia e os logins salvos. Lança [ErroApi] se falhar.
  Future<void> conectar({String? novoServidor}) async {
    final url = normalizarUrl(novoServidor ?? servidor);
    servidor = url;
    final repositorio = _criarApi(url);
    final lista = await repositorio.listarBarbearias();
    await preferencias.setString(_chaveServidor, url);
    await _ativar(repositorio, lista);
  }

  /// Usa os dados de demonstração, sem servidor.
  Future<void> usarModoDemonstracao() async {
    final repositorio = _criarDemo();
    await _ativar(repositorio, await repositorio.listarBarbearias());
  }

  Future<void> _ativar(Repositorio repositorio, List<BarbeariaResumo> lista) async {
    _repositorio = repositorio;
    barbearias = lista;
    barbearia = null;
    cliente = null;
    equipe = null;
    final salva = preferencias.getString(_chave('barbearia'));
    final slug = lista.any((b) => b.slug == salva) ? salva : (lista.length == 1 ? lista.first.slug : null);
    if (slug != null) await escolherBarbearia(slug, avisar: false);
    notifyListeners();
  }

  Future<void> escolherBarbearia(String slug, {bool avisar = true}) async {
    barbearia = await repositorio.barbearia(slug);
    await preferencias.setString(_chave('barbearia'), slug);
    cliente = await _restaurar(TipoAcesso.cliente);
    equipe = await _restaurar(TipoAcesso.funcionario);
    if (avisar) notifyListeners();
  }

  Future<void> trocarBarbearia() async {
    await preferencias.remove(_chave('barbearia'));
    barbearia = null;
    cliente = null;
    equipe = null;
    notifyListeners();
  }

  /// Valida o login salvo; descarta se o servidor não reconhecer mais o token.
  Future<Sessao?> _restaurar(TipoAcesso tipo) async {
    final token = preferencias.getString(_chaveSessao(tipo));
    if (token == null) return null;
    try {
      return Sessao(token: token, usuario: await repositorio.eu(token));
    } on ErroApi catch (e) {
      if (e.naoAutenticado) await preferencias.remove(_chaveSessao(tipo));
      return null;
    }
  }

  Future<void> entrar(TipoAcesso tipo, Sessao sessao) async {
    await preferencias.setString(_chaveSessao(tipo), sessao.token);
    if (tipo == TipoAcesso.cliente) {
      cliente = sessao;
    } else {
      equipe = sessao;
    }
    notifyListeners();
  }

  Future<void> sair(TipoAcesso tipo) async {
    final sessao = tipo == TipoAcesso.cliente ? cliente : equipe;
    if (sessao != null) {
      try {
        await repositorio.sair(sessao.token);
      } on ErroApi {
        // sem conexão: o login é apagado no aparelho mesmo assim
      }
    }
    await preferencias.remove(_chaveSessao(tipo));
    if (tipo == TipoAcesso.cliente) {
      cliente = null;
    } else {
      equipe = null;
    }
    notifyListeners();
  }

  /// O dono mudou logo/cores: o app inteiro passa a usar a nova aparência (RF-07).
  void atualizarBarbearia(Barbearia nova) {
    barbearia = nova;
    notifyListeners();
  }
}

/// Disponibiliza o [AppEstado] para todas as telas.
class EstadoEscopo extends InheritedNotifier<AppEstado> {
  const EstadoEscopo({super.key, required AppEstado estado, required super.child}) : super(notifier: estado);

  /// Use no build: a tela se redesenha quando o estado muda.
  static AppEstado of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EstadoEscopo>()!.notifier!;

  /// Use em botões e callbacks.
  static AppEstado ler(BuildContext context) => context.getInheritedWidgetOfExactType<EstadoEscopo>()!.notifier!;
}
