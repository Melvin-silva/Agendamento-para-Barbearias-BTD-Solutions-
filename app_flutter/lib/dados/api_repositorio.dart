// Acesso ao servidor do sistema pela API REST (docs/09-api.md).
// Os dados são reais: tudo o que o app grava fica no banco do servidor e aparece para a equipe na hora.

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/dados/repositorio.dart';
import 'package:btd_barbearia/dados/simulador_whatsapp.dart';

class ApiRepositorio implements Repositorio {
  ApiRepositorio(this.servidor, {http.Client? cliente, this.limiteDeTempo = const Duration(seconds: 8)})
      : _cliente = cliente ?? http.Client();

  /// Endereço base, ex.: http://localhost:3000
  final String servidor;
  final http.Client _cliente;
  final Duration limiteDeTempo;

  @override
  bool get offline => false;

  @override
  SimuladorWhatsApp get simulador =>
      SimuladorWhatsApp((metodo, caminho, {corpo, consulta}) => _chamar(metodo, caminho, corpo: corpo, consulta: consulta));

  Future<dynamic> _chamar(
    String metodo,
    String caminho, {
    String? token,
    Object? corpo,
    Map<String, String>? consulta,
  }) async {
    final uri = Uri.parse('$servidor/api$caminho').replace(queryParameters: consulta);
    final cabecalhos = <String, String>{
      if (corpo != null) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final http.Response resposta;
    try {
      final corpoJson = corpo == null ? null : jsonEncode(corpo);
      final Future<http.Response> pedido = switch (metodo) {
        'GET' => _cliente.get(uri, headers: cabecalhos),
        'POST' => _cliente.post(uri, headers: cabecalhos, body: corpoJson),
        'PUT' => _cliente.put(uri, headers: cabecalhos, body: corpoJson),
        _ => throw ArgumentError('Método não suportado: $metodo'),
      };
      resposta = await pedido.timeout(limiteDeTempo);
    } on TimeoutException {
      throw const ErroApi(0, 'SEM_CONEXAO', 'O servidor não respondeu a tempo. Verifique a conexão.');
    } on http.ClientException {
      throw ErroApi(0, 'SEM_CONEXAO', 'Não foi possível conectar ao servidor ($servidor).');
    }

    final texto = utf8.decode(resposta.bodyBytes);
    final dados = texto.isEmpty ? null : jsonDecode(texto);
    if (resposta.statusCode >= 400) {
      final mapa = dados is Map<String, dynamic> ? dados : const <String, dynamic>{};
      throw ErroApi(
        resposta.statusCode,
        mapa['erro'] as String? ?? 'ERRO',
        mapa['mensagem'] as String? ?? 'Erro inesperado (${resposta.statusCode}).',
      );
    }
    return dados;
  }

  List<T> _lista<T>(dynamic dados, T Function(Map<String, dynamic>) converter) =>
      [for (final item in dados as List) converter(item as Map<String, dynamic>)];

  @override
  Future<String> agora() async => ((await _chamar('GET', '/saude')) as Map<String, dynamic>)['agora'] as String;

  @override
  Future<List<BarbeariaResumo>> listarBarbearias() async =>
      _lista(await _chamar('GET', '/barbearias'), BarbeariaResumo.fromJson);

  @override
  Future<Barbearia> barbearia(String slug) async =>
      Barbearia.fromJson(await _chamar('GET', '/barbearias/${Uri.encodeComponent(slug)}'));

  @override
  Future<List<Servico>> servicos(String slug) async =>
      _lista(await _chamar('GET', '/barbearias/${Uri.encodeComponent(slug)}/servicos'), Servico.fromJson);

  @override
  Future<List<Barbeiro>> barbeiros(String slug) async =>
      _lista(await _chamar('GET', '/barbearias/${Uri.encodeComponent(slug)}/barbeiros'), Barbeiro.fromJson);

  @override
  Future<List<String>> horariosLivres(String slug,
      {required int barbeiroId, required int servicoId, required String data}) async {
    final r = await _chamar('GET', '/barbearias/${Uri.encodeComponent(slug)}/horarios',
        consulta: {'barbeiroId': '$barbeiroId', 'servicoId': '$servicoId', 'data': data});
    return [for (final h in (r as Map<String, dynamic>)['horarios'] as List) h as String];
  }

  @override
  Future<PedidoCodigo> pedirCodigo(String slug, {required String telefone, required TipoAcesso tipo}) async =>
      PedidoCodigo.fromJson(await _chamar('POST', '/barbearias/${Uri.encodeComponent(slug)}/auth/codigo',
          corpo: {'telefone': telefone, 'tipo': tipo.api}));

  @override
  Future<Sessao> verificarCodigo(String slug,
      {required String telefone, required String codigo, required TipoAcesso tipo, String? nome}) async {
    final r = await _chamar('POST', '/barbearias/${Uri.encodeComponent(slug)}/auth/verificar', corpo: {
      'telefone': telefone,
      'codigo': codigo,
      'tipo': tipo.api,
      if (nome != null && nome.trim().isNotEmpty) 'nome': nome.trim(),
    }) as Map<String, dynamic>;
    return Sessao(token: r['token'] as String, usuario: Usuario.fromJson(r['usuario'] as Map<String, dynamic>));
  }

  @override
  Future<Usuario> eu(String token) async =>
      Usuario.fromJson(((await _chamar('GET', '/eu', token: token)) as Map<String, dynamic>)['usuario']
          as Map<String, dynamic>);

  @override
  Future<void> sair(String token) async => _chamar('POST', '/auth/sair', token: token);

  @override
  Future<AgendamentoCliente> agendar(String token,
          {required int barbeiroId, required int servicoId, required String inicio}) async =>
      AgendamentoCliente.fromJson(await _chamar('POST', '/agendamentos',
          token: token, corpo: {'barbeiroId': barbeiroId, 'servicoId': servicoId, 'inicio': inicio}));

  @override
  Future<List<AgendamentoCliente>> meusAgendamentos(String token) async =>
      _lista(await _chamar('GET', '/agendamentos/meus', token: token), AgendamentoCliente.fromJson);

  @override
  Future<AgendamentoCliente> cancelar(String token, int agendamentoId) async =>
      AgendamentoCliente.fromJson(await _chamar('POST', '/agendamentos/$agendamentoId/cancelar', token: token));

  @override
  Future<List<Barbeiro>> barbeirosDoPainel(String token) async =>
      _lista(await _chamar('GET', '/painel/barbeiros', token: token), Barbeiro.fromJson);

  @override
  Future<List<AgendamentoEquipe>> agendaDoDia(String token, {required String data, int? barbeiroId}) async {
    final r = await _chamar('GET', '/painel/agenda',
        token: token, consulta: {'data': data, if (barbeiroId != null) 'barbeiroId': '$barbeiroId'});
    return _lista((r as Map<String, dynamic>)['agendamentos'], AgendamentoEquipe.fromJson);
  }

  @override
  Future<AgendamentoEquipe> registrarAtendimento(String token, int agendamentoId,
          {int? valorCobradoCentavos}) async =>
      AgendamentoEquipe.fromJson(await _chamar('POST', '/painel/agendamentos/$agendamentoId/atendimento',
          token: token, corpo: {'valorCobradoCentavos': ?valorCobradoCentavos}));

  @override
  Future<AgendamentoEquipe> registrarFalta(String token, int agendamentoId) async =>
      AgendamentoEquipe.fromJson(await _chamar('POST', '/painel/agendamentos/$agendamentoId/falta', token: token));

  @override
  Future<AgendamentoEquipe> encaixar(String token,
          {required String telefone,
          String? nome,
          required int barbeiroId,
          required int servicoId,
          required String inicio}) async =>
      AgendamentoEquipe.fromJson(await _chamar('POST', '/painel/encaixes', token: token, corpo: {
        'telefone': telefone,
        if (nome != null && nome.trim().isNotEmpty) 'nome': nome.trim(),
        'barbeiroId': barbeiroId,
        'servicoId': servicoId,
        'inicio': inicio,
      }));

  @override
  Future<Fechamento> fechamento(String token, {required String data}) async =>
      Fechamento.fromJson(await _chamar('GET', '/painel/fechamento', token: token, consulta: {'data': data}));

  @override
  Future<HistoricoFaltas> historicoDeFaltas(String token) async =>
      HistoricoFaltas.fromJson(await _chamar('GET', '/painel/faltas', token: token));

  @override
  Future<Barbearia> salvarAparencia(String token,
          {String? logoUrl, required String corPrimaria, required String corSecundaria}) async =>
      Barbearia.fromJson(await _chamar('PUT', '/painel/aparencia', token: token, corpo: {
        'logoUrl': logoUrl ?? '',
        'corPrimaria': corPrimaria,
        'corSecundaria': corSecundaria,
      }));
}
