// Datas, horas e dinheiro em português (sem pacotes externos).
// A API troca datas como texto 'AAAA-MM-DD HH:MM' no horário da barbearia.

String doisDigitos(int n) => n.toString().padLeft(2, '0');

/// '2026-12-02 15:00' -> DateTime(2026, 12, 2, 15, 0)
DateTime lerDataHora(String texto) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2})$').firstMatch(texto);
  if (m == null) throw FormatException('Data/hora inválida: $texto');
  return DateTime(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!), int.parse(m[4]!), int.parse(m[5]!));
}

/// '2026-12-02' -> DateTime(2026, 12, 2)
DateTime lerData(String texto) => lerDataHora('$texto 00:00');

String escreverData(DateTime d) => '${d.year}-${doisDigitos(d.month)}-${doisDigitos(d.day)}';

String escreverDataHora(DateTime d) => '${escreverData(d)} ${hora(d)}';

String hora(DateTime d) => '${doisDigitos(d.hour)}:${doisDigitos(d.minute)}';

String dataCurta(DateTime d) => '${doisDigitos(d.day)}/${doisDigitos(d.month)}';

String dataCompleta(DateTime d) => '${dataCurta(d)}/${d.year}';

const _diasDaSemana = ['seg', 'ter', 'qua', 'qui', 'sex', 'sáb', 'dom'];
const _diasPorExtenso = [
  'segunda-feira', 'terça-feira', 'quarta-feira', 'quinta-feira', 'sexta-feira', 'sábado', 'domingo',
];

String diaSemana(DateTime d) => _diasDaSemana[d.weekday - 1];
String diaSemanaExtenso(DateTime d) => _diasPorExtenso[d.weekday - 1];

/// Soma dias a uma data 'AAAA-MM-DD'.
String somarDias(String data, int dias) {
  final d = lerData(data);
  return escreverData(DateTime(d.year, d.month, d.day + dias));
}

/// 5500 -> 'R$ 55,00'; 123456 -> 'R$ 1.234,56'
String reais(int centavos) {
  final negativo = centavos < 0;
  final valor = centavos.abs();
  final inteiro = (valor ~/ 100).toString();
  final partes = <String>[];
  for (var i = inteiro.length; i > 0; i -= 3) {
    partes.insert(0, inteiro.substring(i - 3 < 0 ? 0 : i - 3, i));
  }
  return '${negativo ? '-' : ''}R\$ ${partes.join('.')},${doisDigitos(valor % 100)}';
}

/// '55,00' ou '55' ou '1.234,56' -> centavos; null se inválido.
int? lerReais(String texto) {
  final limpo = texto.replaceAll('R\$', '').replaceAll(' ', '').replaceAll('.', '').replaceAll(',', '.');
  final valor = double.tryParse(limpo);
  if (valor == null || valor < 0) return null;
  return (valor * 100).round();
}

/// '81999990001' -> '(81) 99999-0001'
String telefoneFormatado(String digitos) {
  if (digitos.length < 10) return digitos;
  final ddd = digitos.substring(0, 2);
  final local = digitos.substring(2);
  final corte = local.length == 9 ? 5 : 4;
  return '($ddd) ${local.substring(0, corte)}-${local.substring(corte)}';
}

String percentual(double valor) => '${valor.toStringAsFixed(1).replaceAll('.', ',')}%';
