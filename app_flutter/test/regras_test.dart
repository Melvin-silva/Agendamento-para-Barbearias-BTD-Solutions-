// Testes de unidade das regras e da formatação (relógio fixo: terça, 01/12/2026 10:00).

import 'package:flutter_test/flutter_test.dart';

import 'package:btd_barbearia/config.dart';
import 'package:btd_barbearia/dados/regras.dart';
import 'package:btd_barbearia/util/formato.dart';

final agora = DateTime(2026, 12, 1, 10, 0);

void main() {
  test('APP-U01 comissão arredonda ao centavo (RN-09)', () {
    expect(calcularComissao(5500, 40), 2200);
    expect(calcularComissao(3500, 45), 1575);
    expect(calcularComissao(999, 33.3), 333);
    expect(() => calcularComissao(-1, 40), throwsArgumentError);
    expect(() => calcularComissao(1000, 101), throwsArgumentError);
  });

  test('APP-U02 telefone brasileiro com DDD (RD-02)', () {
    expect(normalizarTelefone('(81) 99999-0001'), '81999990001');
    expect(normalizarTelefone('+55 81 99999-0001'), '81999990001');
    expect(normalizarTelefone('8133334444'), '8133334444');
    expect(normalizarTelefone('(81) 89999-0001'), isNull); // celular começa com 9
    expect(normalizarTelefone('9999-0001'), isNull);
  });

  test('APP-U03 com 2h ou menos o agendamento nasce confirmado (RN-06)', () {
    expect(nasceConfirmado(agora.add(const Duration(hours: 2)), agora), isTrue);
    expect(nasceConfirmado(agora.add(const Duration(hours: 2, minutes: 30)), agora), isFalse);
  });

  test('APP-U04 horários livres pulam o passado e os ocupados (RF-01, RN-01)', () {
    final ocupados = [(DateTime(2026, 12, 1, 14), DateTime(2026, 12, 1, 15))];
    final livres = calcularHorariosLivres(dia: agora, duracaoMinutos: 30, ocupados: ocupados, agora: agora).map(hora);
    expect(livres.first, '10:30');
    expect(livres, isNot(contains('14:00')));
    expect(livres, isNot(contains('14:30')));
    expect(livres, contains('15:00'));
    expect(livres.last, '18:30');
    expect(existeConflito(ocupados, DateTime(2026, 12, 1, 13, 30), DateTime(2026, 12, 1, 14, 30)), isTrue);
    expect(existeConflito(ocupados, DateTime(2026, 12, 1, 15), DateTime(2026, 12, 1, 15, 30)), isFalse);
  });

  test('APP-U05 contraste WCAG da cor principal (RN-16)', () {
    expect(contraste('#000000', '#ffffff'), closeTo(21, 0.1));
    expect(contraste('#1f2937', '#ffffff'), greaterThan(4.5));
    expect(contraste('#ffff00', '#ffffff'), lessThan(4.5));
    expect(ehCorHex('#14532d'), isTrue);
    expect(ehCorHex('verde'), isFalse);
  });

  test('APP-U06 datas, horas e reais em português', () {
    expect(lerDataHora('2026-12-02 15:00'), DateTime(2026, 12, 2, 15));
    expect(escreverDataHora(DateTime(2026, 12, 2, 9, 5)), '2026-12-02 09:05');
    expect(somarDias('2026-12-31', 1), '2027-01-01');
    expect(() => lerDataHora('02/12/2026'), throwsFormatException);
    expect(reais(5500), r'R$ 55,00');
    expect(reais(123456), r'R$ 1.234,56');
    expect(lerReais('55,00'), 5500);
    expect(lerReais('1.234,56'), 123456);
    expect(lerReais('abc'), isNull);
    expect(diaSemana(DateTime(2026, 12, 1)), 'ter');
    expect(telefoneFormatado('81999990001'), '(81) 99999-0001');
  });

  test('APP-U07 endereço do servidor é normalizado', () {
    expect(normalizarUrl('localhost:3000/'), 'http://localhost:3000');
    expect(normalizarUrl(' https://api.btd.com.br '), 'https://api.btd.com.br');
  });
}
