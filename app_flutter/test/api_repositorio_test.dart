// Testes do acesso à API com um servidor simulado (MockClient):
// confere endereço, cabeçalhos, corpo enviado, leitura das respostas e tratamento de erros.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:btd_barbearia/dados/api_repositorio.dart';
import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/dados/demo_repositorio.dart';
import 'package:btd_barbearia/dados/repositorio.dart';

http.Response json(Object corpo, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(corpo)), status, headers: {'content-type': 'application/json'});

void main() {
  test('APP-A01 lista serviços da barbearia (formato real da API)', () async {
    late http.Request pedido;
    final api = ApiRepositorio('http://servidor:3000', cliente: MockClient((r) async {
      pedido = r;
      return json([
        {'id': 1, 'nome': 'Corte', 'precoCentavos': 3500, 'duracaoMinutos': 30},
        {'id': 3, 'nome': 'Corte + barba', 'precoCentavos': 5500, 'duracaoMinutos': 60},
      ]);
    }));
    final servicos = await api.servicos('barbearia-do-caua');
    expect(pedido.method, 'GET');
    expect(pedido.url.toString(), 'http://servidor:3000/api/barbearias/barbearia-do-caua/servicos');
    expect(servicos.map((s) => s.nome), ['Corte', 'Corte + barba']);
    expect(servicos.last.duracaoMinutos, 60);
  });

  test('APP-A02 agendar envia o token e o JSON esperado (RF-01)', () async {
    late http.Request pedido;
    final api = ApiRepositorio('http://s', cliente: MockClient((r) async {
      pedido = r;
      return json({
        'id': 26, 'inicio': '2026-12-02 09:00', 'fim': '2026-12-02 10:00', 'status': 'AGENDADO',
        'servico': 'Corte + barba', 'precoCentavos': 5500, 'barbeiro': 'Cauã Silva', 'barbearia': 'Barbearia do Cauã',
      }, 201);
    }));
    final a = await api.agendar('tok123', barbeiroId: 2, servicoId: 3, inicio: '2026-12-02 09:00');
    expect(pedido.method, 'POST');
    expect(pedido.url.path, '/api/agendamentos');
    expect(pedido.headers['Authorization'], 'Bearer tok123');
    expect(jsonDecode(pedido.body), {'barbeiroId': 2, 'servicoId': 3, 'inicio': '2026-12-02 09:00'});
    expect(a.id, 26);
    expect(a.status, StatusAgendamento.agendado);
    expect(a.inicio, DateTime(2026, 12, 2, 9));
  });

  test('APP-A03 erro da API vira ErroApi com a mensagem do servidor (RF-02)', () async {
    final api = ApiRepositorio('http://s', cliente: MockClient((_) async => json({
          'erro': 'HORARIO_OCUPADO',
          'mensagem': 'Esse horário não está mais disponível para este barbeiro. Escolha outro.',
        }, 409)));
    await expectLater(
      api.agendar('t', barbeiroId: 2, servicoId: 1, inicio: '2026-12-02 09:00'),
      throwsA(isA<ErroApi>()
          .having((e) => e.status, 'status', 409)
          .having((e) => e.codigo, 'codigo', 'HORARIO_OCUPADO')
          .having((e) => e.mensagem, 'mensagem', contains('não está mais disponível'))),
    );
  });

  test('APP-A04 sem conexão vira ErroApi de status 0', () async {
    final api = ApiRepositorio('http://desligado:3000',
        cliente: MockClient((_) async => throw http.ClientException('Connection refused')));
    await expectLater(
      api.listarBarbearias(),
      throwsA(isA<ErroApi>().having((e) => e.semConexao, 'semConexao', isTrue)),
    );
  });

  test('APP-A05 agenda da equipe com filtro e atendimento (RF-05, RF-09)', () async {
    final pedidos = <http.Request>[];
    final api = ApiRepositorio('http://s', cliente: MockClient((r) async {
      pedidos.add(r);
      final item = {
        'id': 7, 'inicio': '2026-12-01 10:00', 'fim': '2026-12-01 11:00', 'status': 'CONCLUIDO', 'origem': 'APP',
        'barbeiroId': 3, 'barbeiro': 'Rafael Costa',
        'cliente': {'nome': 'Lucas Ferreira', 'telefone': '(81) 91111-0003'},
        'servico': {'nome': 'Corte + barba', 'precoCentavos': 5500, 'duracaoMinutos': 60},
        'atendimento': {'valorCobradoCentavos': 5500, 'valorComissaoCentavos': 2750},
      };
      return r.url.path.endsWith('/agenda') ? json({'data': '2026-12-01', 'agendamentos': [item]}) : json(item);
    }));
    final agenda = await api.agendaDoDia('t', data: '2026-12-01', barbeiroId: 3);
    expect(pedidos.first.url.queryParameters, {'data': '2026-12-01', 'barbeiroId': '3'});
    expect(agenda.single.valorComissaoCentavos, 2750);
    expect(agenda.single.clienteTelefone, '(81) 91111-0003');
    await api.registrarAtendimento('t', 7, valorCobradoCentavos: 5000);
    expect(jsonDecode(pedidos.last.body), {'valorCobradoCentavos': 5000});
  });

  test('APP-A06 fechamento e faltas no formato da API (RF-06, RF-10)', () async {
    final api = ApiRepositorio('http://s', cliente: MockClient((r) async {
      if (r.url.path.endsWith('/fechamento')) {
        return json({
          'data': '2026-12-01',
          'barbeiros': [
            {
              'barbeiroId': 2, 'barbeiro': 'Cauã Silva', 'quantidade': 1, 'totalCobradoCentavos': 3500,
              'totalComissaoCentavos': 1400,
              'atendimentos': [
                {'agendamentoId': 1, 'inicio': '2026-12-01 09:00', 'cliente': 'Marcos', 'servico': 'Corte',
                  'valorCobradoCentavos': 3500, 'percentualComissao': 40, 'valorComissaoCentavos': 1400},
              ],
            },
          ],
          'totais': {'quantidade': 1, 'totalCobradoCentavos': 3500, 'totalComissaoCentavos': 1400, 'totalBarbeariaCentavos': 2100},
        });
      }
      return json({
        'indicador': {
          'periodo': {'desde': '2026-10-02', 'ate': '2026-12-01'},
          'geral': {'faltas': 2, 'comparecimentos': 5, 'taxaFaltasPercentual': 28.6},
          'horarioNobre': {'faltas': 0, 'comparecimentos': 0, 'taxaFaltasPercentual': 0},
          'metaPercentual': 10,
        },
        'clientes': [
          {'clienteId': 2, 'nome': 'Paulo Souza', 'telefone': '(81) 91111-0002', 'totalAgendamentos': 3,
            'faltas': 2, 'atendimentosConcluidos': 0, 'ultimaFalta': '2026-11-30 11:00'},
        ],
      });
    }));
    final f = await api.fechamento('t', data: '2026-12-01');
    expect(f.totalBarbeariaCentavos, 2100);
    expect(f.barbeiros.single.atendimentos.single.percentualComissao, 40);
    final h = await api.historicoDeFaltas('t');
    expect(h.geral.percentual, 28.6);
    expect(h.clientes.single.ultimaFalta, DateTime(2026, 11, 30, 11));
  });

  test('APP-A07 login: pede código e verifica (RF-08)', () async {
    final api = ApiRepositorio('http://s', cliente: MockClient((r) async {
      if (r.url.path.endsWith('/auth/codigo')) {
        expect(jsonDecode(r.body), {'telefone': '81988887777', 'tipo': 'CLIENTE'});
        return json({'mensagem': 'Enviamos um código pelo WhatsApp.', 'clienteNovo': true, 'codigoDemonstracao': '123456'});
      }
      expect(jsonDecode(r.body), {'telefone': '81988887777', 'codigo': '123456', 'tipo': 'CLIENTE', 'nome': 'Ana'});
      return json({
        'token': 'a' * 64,
        'usuario': {'id': 9, 'nome': 'Ana', 'telefone': '(81) 98888-7777', 'perfil': 'CLIENTE'},
      });
    }));
    final pedido = await api.pedirCodigo('b', telefone: '81988887777', tipo: TipoAcesso.cliente);
    expect(pedido.clienteNovo, isTrue);
    expect(pedido.codigoDemonstracao, '123456');
    final sessao = await api.verificarCodigo('b', telefone: '81988887777', codigo: '123456', tipo: TipoAcesso.cliente, nome: ' Ana ');
    expect(sessao.usuario.perfil, Perfil.cliente);
    expect(sessao.token.length, 64);
  });

  test('APP-A08 simulador de WhatsApp: conversa, resposta SIM, relógio e rotina de lembretes (RF-03, RF-04)', () async {
    final pedidos = <String>[];
    final api = ApiRepositorio('http://s', cliente: MockClient((r) async {
      pedidos.add('${r.method} ${r.url.path}');
      return switch (r.url.path) {
        '/api/demo/contatos' => json([
            {'nome': 'Marcos Oliveira', 'papel': 'CLIENTE', 'telefone': '81911110001', 'telefoneFormatado': '(81) 91111-0001'},
          ]),
        '/api/demo/whatsapp' => json({
            'telefone': '(81) 91111-0001',
            'mensagens': [
              {'id': 1, 'direcao': 'ENVIADA', 'texto': 'Lembrete… Responda SIM', 'criadoEm': '2026-12-01 10:00'},
              {'id': 2, 'direcao': 'RECEBIDA', 'texto': 'SIM', 'criadoEm': '2026-12-01 10:05'},
            ],
          }),
        '/api/demo/whatsapp/responder' => json({'resultado': 'CONFIRMADO', 'agendamentoId': 13}),
        '/api/demo/relogio/avancar' => json({'agora': '2026-12-02 08:00', 'deslocamentoMinutos': 1320}),
        '/api/demo/rotinas/executar' => json({
            'agora': '2026-12-02 08:00',
            'lembretes': {'enviados': 2, 'falhas': 0},
            'liberacao': {'liberados': 1},
          }),
        _ => json({'erro': 'NAO_ENCONTRADO', 'mensagem': 'Rota não encontrada.'}, 404),
      };
    }));
    final sim = api.simulador;
    expect((await sim.contatos('b')).single.telefoneFormatado, '(81) 91111-0001');
    final conversa = await sim.conversa('b', '81911110001');
    expect(conversa.first.enviadaPeloSistema, isTrue);
    expect(conversa.last.enviadaPeloSistema, isFalse);
    expect(await sim.responder('b', '81911110001', 'SIM'), 'CONFIRMADO');
    expect((await sim.avancar(22 * 60)).deslocamentoMinutos, 1320);
    final r = await sim.executarRotinas();
    expect((r.lembretesEnviados, r.falhas, r.liberados), (2, 0, 1));
    expect(pedidos, contains('POST /api/demo/whatsapp/responder'));
    // Sem servidor (modo offline) não existe simulador.
    expect(DemoRepositorio().simulador, isNull);
  });
}
