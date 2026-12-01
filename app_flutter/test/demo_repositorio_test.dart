// O modo offline precisa se comportar como o servidor: mesmas regras e mesmos erros.
// Relógio fixo em terça, 01/12/2026 10:00 — igual aos testes do servidor.

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:btd_barbearia/dados/demo_repositorio.dart';
import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/dados/repositorio.dart';

const slug = DemoRepositorio.slugDemo;
final agora = DateTime(2026, 12, 1, 10, 0);

DemoRepositorio novo() => DemoRepositorio(relogio: () => agora, aleatorio: Random(7));

Future<Sessao> entrar(DemoRepositorio repo, String telefone, TipoAcesso tipo, {String? nome}) async {
  final pedido = await repo.pedirCodigo(slug, telefone: telefone, tipo: tipo);
  return repo.verificarCodigo(slug, telefone: telefone, codigo: pedido.codigoDemonstracao!, tipo: tipo, nome: nome);
}

Matcher erro(int status, [String? codigo]) => throwsA(isA<ErroApi>()
    .having((e) => e.status, 'status', status)
    .having((e) => e.codigo, 'codigo', codigo ?? anything));

void main() {
  test('APP-D01 login do cliente por código; novo cliente precisa de nome (RF-08)', () async {
    final repo = novo();
    final pedido = await repo.pedirCodigo(slug, telefone: '(81) 98888-7777', tipo: TipoAcesso.cliente);
    expect(pedido.clienteNovo, isTrue);
    expect(
      repo.verificarCodigo(slug, telefone: '81988887777', codigo: pedido.codigoDemonstracao!, tipo: TipoAcesso.cliente),
      erro(400),
    );
    expect(repo.verificarCodigo(slug, telefone: '81988887777', codigo: '000000', tipo: TipoAcesso.cliente), erro(401, 'CODIGO_INVALIDO'));
    final s = await repo.verificarCodigo(slug,
        telefone: '81988887777', codigo: pedido.codigoDemonstracao!, tipo: TipoAcesso.cliente, nome: 'Ana Lima');
    expect(s.usuario.nome, 'Ana Lima');
    expect((await repo.eu(s.token)).perfil, Perfil.cliente);
    await repo.sair(s.token);
    expect(repo.eu(s.token), erro(401));
  });

  test('APP-D02 telefone fora da equipe não recebe código', () async {
    final pedido = await novo().pedirCodigo(slug, telefone: '81911110001', tipo: TipoAcesso.funcionario);
    expect(pedido.codigoDemonstracao, isNull);
  });

  test('APP-D03 agenda, impede conflito e aplica RN-06 (RF-01, RF-02)', () async {
    final repo = novo();
    final ana = await entrar(repo, '81988887777', TipoAcesso.cliente, nome: 'Ana');
    final a = await repo.agendar(ana.token, barbeiroId: 2, servicoId: 3, inicio: '2026-12-02 09:00');
    expect(a.status, StatusAgendamento.agendado);
    expect(repo.agendar(ana.token, barbeiroId: 2, servicoId: 1, inicio: '2026-12-02 09:30'), erro(409, 'HORARIO_OCUPADO'));
    expect((await repo.agendar(ana.token, barbeiroId: 2, servicoId: 1, inicio: '2026-12-01 12:00')).status,
        StatusAgendamento.confirmado);
    expect(await repo.horariosLivres(slug, barbeiroId: 2, servicoId: 1, data: '2026-12-02'), isNot(contains('09:00')));
  });

  test('APP-D04 recusa horário passado, fora do expediente e fora da grade (RN-03)', () async {
    final repo = novo();
    final t = (await entrar(repo, '81988887777', TipoAcesso.cliente, nome: 'Ana')).token;
    expect(repo.agendar(t, barbeiroId: 2, servicoId: 1, inicio: '2026-12-01 09:30'), erro(422, 'HORARIO_PASSADO'));
    expect(repo.agendar(t, barbeiroId: 2, servicoId: 3, inicio: '2026-12-02 18:30'), erro(422, 'FORA_DO_EXPEDIENTE'));
    expect(repo.agendar(t, barbeiroId: 2, servicoId: 1, inicio: '2026-12-02 10:15'), erro(400));
    expect(repo.agendar(t, barbeiroId: 1, servicoId: 1, inicio: '2026-12-02 10:00'), erro(404)); // dono não é barbeiro
  });

  test('APP-D05 cliente cancela só o que é dele e antes do horário (RF-12)', () async {
    final repo = novo();
    final ana = await entrar(repo, '81988887777', TipoAcesso.cliente, nome: 'Ana');
    final marcos = await entrar(repo, '81911110001', TipoAcesso.cliente);
    final a = await repo.agendar(ana.token, barbeiroId: 3, servicoId: 1, inicio: '2026-12-03 09:00');
    expect(repo.cancelar(marcos.token, a.id), erro(404));
    expect((await repo.cancelar(ana.token, a.id)).status, StatusAgendamento.cancelado);
    expect(repo.cancelar(ana.token, a.id), erro(422, 'TRANSICAO_INVALIDA'));
  });

  test('APP-D06 barbeiro vê só a própria agenda; atendente não registra atendimento (RF-09, RN-14)', () async {
    final repo = novo();
    final caua = await entrar(repo, '81900000002', TipoAcesso.funcionario);
    final agenda = await repo.agendaDoDia(caua.token, data: '2026-12-01');
    expect(agenda.every((a) => a.barbeiro == 'Cauã Silva'), isTrue);
    expect(repo.agendaDoDia(caua.token, data: '2026-12-01', barbeiroId: 3), erro(403));
    final julia = await entrar(repo, '81900000004', TipoAcesso.funcionario);
    final lucas = (await repo.agendaDoDia(julia.token, data: '2026-12-01')).firstWhere((a) => a.clienteNome == 'Lucas Ferreira');
    expect(repo.registrarAtendimento(julia.token, lucas.id), erro(403));
    expect(repo.fechamento(julia.token, data: '2026-12-01'), erro(403));
  });

  test('APP-D07 atendimento calcula comissão e entra no fechamento (RF-05, RF-06)', () async {
    final repo = novo();
    final dono = await entrar(repo, '81900000001', TipoAcesso.funcionario);
    final lucas = (await repo.agendaDoDia(dono.token, data: '2026-12-01')).firstWhere((a) => a.clienteNome == 'Lucas Ferreira');
    expect(lucas.status, StatusAgendamento.confirmado); // 10:00, já começou
    final r = await repo.registrarAtendimento(dono.token, lucas.id);
    expect(r.valorComissaoCentavos, 2750); // 5500 × 50%
    final f = await repo.fechamento(dono.token, data: '2026-12-01');
    expect(f.quantidade, 2);
    expect(f.totalCobradoCentavos, 9000);
    expect(f.totalComissaoCentavos, 4150);
    expect(f.totalBarbeariaCentavos, 4850);
    final futuro = (await repo.agendaDoDia(dono.token, data: '2026-12-01')).firstWhere((a) => a.inicio.isAfter(agora));
    expect(repo.registrarFalta(dono.token, futuro.id), erro(422, 'AINDA_NAO_COMECOU'));
  });

  test('APP-D08 encaixe já nasce confirmado e respeita conflito (RF-11)', () async {
    final repo = novo();
    final julia = await entrar(repo, '81900000004', TipoAcesso.funcionario);
    final e = await repo.encaixar(julia.token,
        telefone: '81977770000', nome: 'Cliente da Porta', barbeiroId: 3, servicoId: 1, inicio: '2026-12-01 14:10');
    expect(e.status, StatusAgendamento.confirmado);
    expect(e.origem, 'ENCAIXE');
    expect(
      repo.encaixar(julia.token, telefone: '81977770001', nome: 'Outro', barbeiroId: 3, servicoId: 1, inicio: '2026-12-01 14:20'),
      erro(409),
    );
    expect(repo.encaixar(julia.token, telefone: '81977770002', barbeiroId: 3, servicoId: 1, inicio: '2026-12-01 16:00'), erro(400));
  });

  test('APP-D09 histórico de faltas e aparência só para o dono (RF-10, RF-07, RN-16)', () async {
    final repo = novo();
    final dono = await entrar(repo, '81900000001', TipoAcesso.funcionario);
    final h = await repo.historicoDeFaltas(dono.token);
    expect(h.clientes.first.nome, 'Paulo Souza');
    expect(h.clientes.first.faltas, 2);
    expect(h.geral.percentual, 28.6); // 2 faltas ÷ 7
    expect(repo.salvarAparencia(dono.token, corPrimaria: '#ffff00', corSecundaria: '#d97706'), erro(422, 'CONTRASTE_INSUFICIENTE'));
    expect(repo.salvarAparencia(dono.token, corPrimaria: '#14532d', corSecundaria: '#d97706', logoUrl: 'javascript:x'), erro(400));
    final b = await repo.salvarAparencia(dono.token, corPrimaria: '#14532D', corSecundaria: '#facc15');
    expect(b.corPrimaria, '#14532d');
    final caua = await entrar(repo, '81900000002', TipoAcesso.funcionario);
    expect(repo.historicoDeFaltas(caua.token), erro(403));
  });
}
