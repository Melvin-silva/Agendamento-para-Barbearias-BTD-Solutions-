// Regras de negócio (docs/04-regras-de-negocio.md) usadas pelo modo offline.
// No modo conectado, quem aplica as regras é o servidor.

import 'dart:math';

/// Expediente padrão: 09h às 19h, em horários de 30 em 30 minutos (RN-03).
const int abreAsMinutos = 9 * 60;
const int fechaAsMinutos = 19 * 60;
const int intervaloMinutos = 30;
const int diasMaximosAntecedencia = 60;

/// RN-06: com 2h ou menos de antecedência o agendamento já nasce confirmado.
const Duration limiteConfirmacao = Duration(hours: 2);

String somenteDigitos(String texto) => texto.replaceAll(RegExp(r'\D'), '');

/// RD-02: devolve o celular só com dígitos (DDD + número) ou null se inválido.
String? normalizarTelefone(String texto) {
  var d = somenteDigitos(texto);
  if ((d.length == 12 || d.length == 13) && d.startsWith('55')) d = d.substring(2);
  if (d.length != 10 && d.length != 11) return null;
  if (d.length == 11 && d[2] != '9') return null; // celular começa com 9
  return d;
}

bool telefoneValido(String texto) => normalizarTelefone(texto) != null;

/// RN-09: comissão = valor × percentual, arredondada ao centavo.
int calcularComissao(int valorCentavos, double percentual) {
  if (valorCentavos < 0) throw ArgumentError('O valor cobrado não pode ser negativo.');
  if (percentual < 0 || percentual > 100) throw ArgumentError('O percentual deve estar entre 0 e 100.');
  return (valorCentavos * percentual / 100).round();
}

bool mesmoDia(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// RN-01: o intervalo [inicio, fim) se sobrepõe a algum dos ocupados?
bool existeConflito(Iterable<(DateTime, DateTime)> ocupados, DateTime inicio, DateTime fim) =>
    ocupados.any((o) => inicio.isBefore(o.$2) && fim.isAfter(o.$1));

/// Horários livres no dia para a duração do serviço (RF-01).
List<DateTime> calcularHorariosLivres({
  required DateTime dia,
  required int duracaoMinutos,
  required Iterable<(DateTime, DateTime)> ocupados,
  required DateTime agora,
}) {
  final livres = <DateTime>[];
  for (var m = abreAsMinutos; m + duracaoMinutos <= fechaAsMinutos; m += intervaloMinutos) {
    final inicio = DateTime(dia.year, dia.month, dia.day, m ~/ 60, m % 60);
    if (!inicio.isAfter(agora)) continue;
    if (existeConflito(ocupados, inicio, inicio.add(Duration(minutes: duracaoMinutos)))) continue;
    livres.add(inicio);
  }
  return livres;
}

/// RN-06: com 2h ou menos de antecedência já nasce confirmado.
bool nasceConfirmado(DateTime inicio, DateTime agora) => inicio.difference(agora) <= limiteConfirmacao;

/// RN-16: razão de contraste WCAG entre duas cores '#RRGGBB'.
double contraste(String corA, String corB) {
  double luminancia(String hex) {
    final canais = [1, 3, 5].map((i) => int.parse(hex.substring(i, i + 2), radix: 16) / 255);
    final l = canais.map((c) => c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4).toDouble()).toList();
    return 0.2126 * l[0] + 0.7152 * l[1] + 0.0722 * l[2];
  }

  final a = luminancia(corA);
  final b = luminancia(corB);
  return (max(a, b) + 0.05) / (min(a, b) + 0.05);
}

bool ehCorHex(String valor) => RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(valor);
