// Contrato único de acesso aos dados. Duas implementações:
//   ApiRepositorio  — conversa com o servidor do sistema (dados reais, gravados no banco);
//   DemoRepositorio — modo offline, com dados de demonstração na memória do app.
// As telas só conhecem este contrato, então funcionam igual nos dois modos.

import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/dados/simulador_whatsapp.dart';

/// Erro devolvido pela API (ou simulado pelo modo offline), com mensagem pronta para o usuário.
class ErroApi implements Exception {
  const ErroApi(this.status, this.codigo, this.mensagem);

  final int status;
  final String codigo;
  final String mensagem;

  bool get semConexao => status == 0;
  bool get naoAutenticado => status == 401;

  @override
  String toString() => mensagem;
}

String mensagemDeErro(Object erro) =>
    erro is ErroApi ? erro.mensagem : 'Erro inesperado. Tente de novo.';

abstract class Repositorio {
  /// true no modo demonstração (sem servidor).
  bool get offline;

  /// Simulador de WhatsApp do servidor; null quando não há servidor (modo offline).
  SimuladorWhatsApp? get simulador;

  /// Hora atual do servidor no fuso da barbearia ('AAAA-MM-DD HH:MM').
  Future<String> agora();

  // ----------------------------------------------------------- públicas
  Future<List<BarbeariaResumo>> listarBarbearias();
  Future<Barbearia> barbearia(String slug);
  Future<List<Servico>> servicos(String slug);
  Future<List<Barbeiro>> barbeiros(String slug);
  Future<List<String>> horariosLivres(String slug, {required int barbeiroId, required int servicoId, required String data});
  Future<PedidoCodigo> pedirCodigo(String slug, {required String telefone, required TipoAcesso tipo});
  Future<Sessao> verificarCodigo(String slug,
      {required String telefone, required String codigo, required TipoAcesso tipo, String? nome});

  // ------------------------------------------------------------ sessão
  Future<Usuario> eu(String token);
  Future<void> sair(String token);

  // ----------------------------------------------------------- cliente
  Future<AgendamentoCliente> agendar(String token, {required int barbeiroId, required int servicoId, required String inicio});
  Future<List<AgendamentoCliente>> meusAgendamentos(String token);
  Future<AgendamentoCliente> cancelar(String token, int agendamentoId);

  // ------------------------------------------------------------ equipe
  Future<List<Barbeiro>> barbeirosDoPainel(String token);
  Future<List<AgendamentoEquipe>> agendaDoDia(String token, {required String data, int? barbeiroId});
  Future<AgendamentoEquipe> registrarAtendimento(String token, int agendamentoId, {int? valorCobradoCentavos});
  Future<AgendamentoEquipe> registrarFalta(String token, int agendamentoId);
  Future<AgendamentoEquipe> encaixar(String token,
      {required String telefone, String? nome, required int barbeiroId, required int servicoId, required String inicio});
  Future<Fechamento> fechamento(String token, {required String data});
  Future<HistoricoFaltas> historicoDeFaltas(String token);
  Future<Barbearia> salvarAparencia(String token,
      {String? logoUrl, required String corPrimaria, required String corSecundaria});
}
