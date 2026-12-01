// Simulador de WhatsApp: só existe no servidor em modo demonstração (RES-03).
// Mostra as mensagens que o sistema "enviou" (código de acesso, lembrete 24h antes),
// deixa responder ao lembrete (RF-03) e adiantar o relógio para ver a liberação (RF-04).

import 'package:btd_barbearia/dados/repositorio.dart';

class ContatoDemo {
  const ContatoDemo({required this.nome, required this.papel, required this.telefone, required this.telefoneFormatado});

  factory ContatoDemo.fromJson(Map<String, dynamic> j) => ContatoDemo(
        nome: j['nome'] as String,
        papel: j['papel'] as String,
        telefone: j['telefone'] as String,
        telefoneFormatado: j['telefoneFormatado'] as String,
      );

  final String nome;

  /// CLIENTE, DONO, BARBEIRO ou ATENDENTE.
  final String papel;
  final String telefone;
  final String telefoneFormatado;
}

class MensagemWhatsApp {
  const MensagemWhatsApp({required this.enviadaPeloSistema, required this.texto, required this.criadaEm});

  factory MensagemWhatsApp.fromJson(Map<String, dynamic> j) => MensagemWhatsApp(
        enviadaPeloSistema: j['direcao'] == 'ENVIADA',
        texto: j['texto'] as String,
        criadaEm: j['criadoEm'] as String,
      );

  final bool enviadaPeloSistema;
  final String texto;

  /// 'AAAA-MM-DD HH:MM'
  final String criadaEm;
}

class RelogioDemo {
  const RelogioDemo({required this.agora, required this.deslocamentoMinutos});

  factory RelogioDemo.fromJson(Map<String, dynamic> j) =>
      RelogioDemo(agora: j['agora'] as String, deslocamentoMinutos: (j['deslocamentoMinutos'] as num).toInt());

  final String agora;
  final int deslocamentoMinutos;
}

class ResultadoRotinas {
  const ResultadoRotinas({required this.lembretesEnviados, required this.falhas, required this.liberados});

  factory ResultadoRotinas.fromJson(Map<String, dynamic> j) {
    final lembretes = j['lembretes'] as Map<String, dynamic>;
    final liberacao = j['liberacao'] as Map<String, dynamic>;
    return ResultadoRotinas(
      lembretesEnviados: (lembretes['enviados'] as num).toInt(),
      falhas: (lembretes['falhas'] as num).toInt(),
      liberados: (liberacao['liberados'] as num).toInt(),
    );
  }

  final int lembretesEnviados;
  final int falhas;
  final int liberados;
}

/// Função que faz a chamada HTTP à API (fornecida pelo ApiRepositorio).
typedef ChamarApi = Future<dynamic> Function(String metodo, String caminho,
    {Object? corpo, Map<String, String>? consulta});

class SimuladorWhatsApp {
  const SimuladorWhatsApp(this._chamar);

  final ChamarApi _chamar;

  /// Lança [ErroApi] 404 se o servidor não estiver em modo demonstração.
  Future<List<ContatoDemo>> contatos(String slug) async => [
        for (final c in await _chamar('GET', '/demo/contatos', consulta: {'b': slug}) as List)
          ContatoDemo.fromJson(c as Map<String, dynamic>),
      ];

  Future<List<MensagemWhatsApp>> conversa(String slug, String telefone) async {
    final r = await _chamar('GET', '/demo/whatsapp', consulta: {'b': slug, 'telefone': telefone}) as Map<String, dynamic>;
    return [for (final m in r['mensagens'] as List) MensagemWhatsApp.fromJson(m as Map<String, dynamic>)];
  }

  /// Responde como se fosse o cliente no WhatsApp (ex.: "SIM" confirma o horário).
  Future<String> responder(String slug, String telefone, String texto) async {
    final r = await _chamar('POST', '/demo/whatsapp/responder',
        corpo: {'barbearia': slug, 'telefone': telefone, 'texto': texto}) as Map<String, dynamic>;
    return r['resultado'] as String? ?? '';
  }

  Future<RelogioDemo> relogio() async =>
      RelogioDemo.fromJson(await _chamar('GET', '/demo/relogio') as Map<String, dynamic>);

  Future<RelogioDemo> avancar(int minutos) async =>
      RelogioDemo.fromJson(await _chamar('POST', '/demo/relogio/avancar', corpo: {'minutos': minutos}) as Map<String, dynamic>);

  Future<RelogioDemo> reiniciarRelogio() async =>
      RelogioDemo.fromJson(await _chamar('POST', '/demo/relogio/reiniciar', corpo: const {}) as Map<String, dynamic>);

  /// Roda agora a rotina que o servidor roda a cada minuto: lembretes (RF-03) e liberação (RF-04).
  Future<ResultadoRotinas> executarRotinas() async =>
      ResultadoRotinas.fromJson(await _chamar('POST', '/demo/rotinas/executar', corpo: const {}) as Map<String, dynamic>);
}

/// Mensagem amigável quando o simulador não está disponível.
String motivoSimuladorIndisponivel(Object erro) => erro is ErroApi && erro.status == 404
    ? 'O simulador só funciona com o servidor em modo demonstração (MODO_DEMONSTRACAO=true).'
    : mensagemDeErro(erro);
