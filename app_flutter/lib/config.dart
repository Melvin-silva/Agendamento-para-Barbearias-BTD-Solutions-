import 'package:flutter/foundation.dart';

/// Endereço do servidor definido na compilação: flutter run --dart-define=SERVIDOR=http://...
const String _servidorDefinido = String.fromEnvironment('SERVIDOR');

/// Endereço padrão do servidor do sistema (pode ser trocado na tela "Servidor e conexão").
/// - navegador e Windows: http://localhost:3000
/// - emulador Android: http://10.0.2.2:3000 (é o "localhost" do computador visto pelo emulador)
/// - celular de verdade: o IP do computador na rede, ex.: http://192.168.0.10:3000
String get servidorPadrao {
  if (_servidorDefinido.isNotEmpty) return _servidorDefinido;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) return 'http://10.0.2.2:3000';
  return 'http://localhost:3000';
}

/// 'localhost:3000/' -> 'http://localhost:3000'
String normalizarUrl(String endereco) {
  var url = endereco.trim();
  if (!RegExp(r'^https?://').hasMatch(url)) url = 'http://$url';
  while (url.endsWith('/')) {
    url = url.substring(0, url.length - 1);
  }
  return url;
}
