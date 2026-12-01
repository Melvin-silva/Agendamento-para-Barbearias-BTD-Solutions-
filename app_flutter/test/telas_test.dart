// Testes de widget: telas e navegação do app inteiro.
// O "servidor" é um DemoRepositorio com simularServidor = true (mesmas regras da API),
// e o servidor fora do ar é um ApiRepositorio de verdade apontado para um cliente HTTP que falha.

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:btd_barbearia/app.dart';
import 'package:btd_barbearia/dados/api_repositorio.dart';
import 'package:btd_barbearia/dados/demo_repositorio.dart';
import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/tema.dart';

final agora = DateTime(2026, 12, 1, 10, 0); // terça

DemoRepositorio servidorFalso() => DemoRepositorio(relogio: () => agora, aleatorio: Random(3), simularServidor: true);

Future<AppEstado> abrirApp(
  WidgetTester tester, {
  DemoRepositorio? servidor,
  bool servidorForaDoAr = false,
  Map<String, Object> preferenciasIniciais = const {},
}) async {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 2.5; // tela de 480 × 1200
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(preferenciasIniciais);
  final preferencias = await SharedPreferences.getInstance();
  final fake = servidor ?? servidorFalso();
  final estado = AppEstado(
    preferencias: preferencias,
    criarApi: (url) => servidorForaDoAr
        ? ApiRepositorio(url, cliente: MockClient((_) async => throw http.ClientException('Connection refused')))
        : fake,
    criarDemo: () => DemoRepositorio(relogio: () => agora, aleatorio: Random(5)),
  );
  await tester.pumpWidget(BtdApp(estado: estado));
  await tester.pumpAndSettle();
  return estado;
}

Future<void> tocar(WidgetTester tester, Finder alvo) async {
  if (alvo.evaluate().isEmpty) {
    // Listas longas só constroem o que está perto da tela: rola até o item aparecer.
    final lista = find
        .byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down)
        .hitTestable()
        .first;
    await tester.scrollUntilVisible(alvo, 200, scrollable: lista);
  }
  await tester.ensureVisible(alvo);
  await tester.pumpAndSettle();
  await tester.tap(alvo);
  await tester.pumpAndSettle();
}

Future<void> voltar(WidgetTester tester) => tocar(tester, find.byTooltip('Back').last);

Finder naBarra(String texto) => find.descendant(of: find.byType(AppBar), matching: find.text(texto));

/// Item da barra de navegação inferior.
Finder aba(String rotulo) => find.descendant(of: find.byType(NavigationBar), matching: find.text(rotulo));

/// Login completo pelo formulário (celular → código mostrado em modo demonstração).
Future<void> fazerLogin(WidgetTester tester, String telefone, {String? nome, bool equipe = false}) async {
  if (equipe) await tocar(tester, find.text('Sou da equipe'));
  await tester.enterText(find.byKey(const Key('campo-telefone')), telefone);
  await tocar(tester, find.text('Receber código'));
  final aviso = tester.widget<Text>(find.byKey(const Key('aviso-codigo'))).data!;
  final codigo = RegExp(r'(\d{6})').firstMatch(aviso)!.group(1)!;
  if (nome != null) await tester.enterText(find.byKey(const Key('campo-nome')), nome);
  await tester.enterText(find.byKey(const Key('campo-codigo')), codigo);
  await tocar(tester, find.byKey(const Key('botao-entrar')));
}

void main() {
  testWidgets('APP-N01 conecta ao servidor e abre o login da barbearia (só há uma)', (tester) async {
    final estado = await abrirApp(tester);
    expect(estado.offline, isFalse);
    expect(find.text('Barbearia do Cauã'), findsOneWidget);
    expect(find.text('Entrar para agendar'), findsOneWidget);
    expect(find.byKey(const Key('campo-telefone')), findsOneWidget);
    expect(find.byKey(const Key('aviso-offline')), findsNothing);
  });

  testWidgets('APP-N02 servidor fora do ar: mostra o erro e entra no modo demonstração', (tester) async {
    final estado = await abrirApp(tester, servidorForaDoAr: true);
    expect(find.text('Não foi possível conectar ao servidor'), findsOneWidget);
    expect(find.textContaining('Não foi possível conectar ao servidor (http'), findsOneWidget);
    await tocar(tester, find.text('Usar modo demonstração'));
    expect(estado.offline, isTrue);
    expect(find.byKey(const Key('aviso-offline')), findsOneWidget);
    expect(find.text('Entrar para agendar'), findsOneWidget);
  });

  testWidgets('APP-N03 cliente entra, agenda em 2 passos e o agendamento fica gravado (RF-01, RNF-04)', (tester) async {
    final servidor = servidorFalso();
    await abrirApp(tester, servidor: servidor);
    await fazerLogin(tester, '81988887777', nome: 'Cliente Teste');
    expect(find.text('Olá, Cliente!'), findsOneWidget);
    expect(find.text('Nenhum horário marcado'), findsOneWidget);

    await tocar(tester, aba('Agendar'));
    expect(find.text('Passo 1 de 2'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('servico-3'))); // Corte + barba
    await tocar(tester, find.byKey(const Key('barbeiro-2'))); // Cauã
    await tocar(tester, find.byKey(const Key('dia-1'))); // amanhã
    expect(find.byKey(const Key('hora-10:00')), findsNothing); // ocupado (RF-02)
    await tocar(tester, find.byKey(const Key('hora-09:00')));
    await tocar(tester, find.text('Continuar'));

    expect(find.text('Passo 2 de 2'), findsOneWidget);
    expect(find.text(r'R$ 55,00'), findsOneWidget);
    await tocar(tester, find.text('Confirmar agendamento'));
    expect(find.text('Horário marcado!'), findsOneWidget);

    // Gravado "no servidor": a equipe enxerga o novo cliente na agenda de amanhã.
    final dono = await servidor.pedirCodigo(DemoRepositorio.slugDemo, telefone: '81900000001', tipo: TipoAcesso.funcionario);
    final sessao = await servidor.verificarCodigo(DemoRepositorio.slugDemo,
        telefone: '81900000001', codigo: dono.codigoDemonstracao!, tipo: TipoAcesso.funcionario);
    final agenda = await servidor.agendaDoDia(sessao.token, data: '2026-12-02');
    expect(agenda.any((a) => a.clienteNome == 'Cliente Teste' && a.servicoNome == 'Corte + barba'), isTrue);

    await tocar(tester, find.text('Meus horários'));
    expect(find.text('02/12 às 09:00'), findsOneWidget);
    await tocar(tester, aba('Início'));
    expect(find.text('PRÓXIMO HORÁRIO'), findsOneWidget);
    expect(find.text('09:00'), findsOneWidget);
  });

  testWidgets('APP-N04 o login continua valendo ao reabrir o app', (tester) async {
    final servidor = servidorFalso();
    final primeiro = await abrirApp(tester, servidor: servidor);
    await fazerLogin(tester, '81911110001'); // Marcos já é cliente: não pede nome
    expect(primeiro.cliente!.usuario.nome, 'Marcos Oliveira');

    // "Reabre" o app com as mesmas preferências gravadas e o mesmo servidor.
    final salvas = {for (final k in primeiro.preferencias.getKeys()) k: primeiro.preferencias.get(k)!};
    await tester.pumpWidget(const SizedBox());
    await abrirApp(tester, servidor: servidor, preferenciasIniciais: salvas);
    expect(find.text('Olá, Marcos!'), findsOneWidget); // pula o login
    await tocar(tester, aba('Agendar'));
    expect(find.text('Passo 1 de 2'), findsOneWidget);
  });

  testWidgets('APP-N05 cliente cancela pela lista de horários (RF-12)', (tester) async {
    await abrirApp(tester);
    await fazerLogin(tester, '81911110001');
    await tocar(tester, aba('Horários'));
    final cancelar = find.byKey(const Key('cancelar-13')); // Marcos amanhã 10:00
    expect(cancelar, findsOneWidget);
    await tocar(tester, cancelar);
    await tocar(tester, find.text('Sim, cancelar'));
    expect(find.text('Agendamento cancelado.'), findsOneWidget);
    expect(find.text('Cancelado'), findsOneWidget); // foi para o histórico
    expect(cancelar, findsNothing);
  });

  testWidgets('APP-N06 horário ocupado por outra pessoa no meio do caminho volta para a escolha (E2 do UC-02)',
      (tester) async {
    final servidor = servidorFalso();
    await abrirApp(tester, servidor: servidor);
    await fazerLogin(tester, '81988887777', nome: 'Cliente Teste');
    await tocar(tester, aba('Agendar'));
    await tocar(tester, find.byKey(const Key('servico-1')));
    await tocar(tester, find.byKey(const Key('barbeiro-3')));
    await tocar(tester, find.byKey(const Key('dia-1')));
    await tocar(tester, find.byKey(const Key('hora-09:00')));
    await tocar(tester, find.text('Continuar'));

    // Outro cliente reserva o mesmo horário antes da confirmação.
    final outro = await servidor.pedirCodigo(DemoRepositorio.slugDemo, telefone: '81911110002', tipo: TipoAcesso.cliente);
    final paulo = await servidor.verificarCodigo(DemoRepositorio.slugDemo,
        telefone: '81911110002', codigo: outro.codigoDemonstracao!, tipo: TipoAcesso.cliente);
    await servidor.agendar(paulo.token, barbeiroId: 3, servicoId: 1, inicio: '2026-12-02 09:00');

    await tocar(tester, find.text('Confirmar agendamento'));
    expect(find.textContaining('não está mais disponível'), findsOneWidget);
    expect(find.text('Passo 1 de 2'), findsOneWidget);
    expect(find.byKey(const Key('hora-09:00')), findsNothing); // lista atualizada
  });

  testWidgets('APP-N07 barbeiro vê só a própria agenda e só as abas dele (RF-09, RN-14)', (tester) async {
    await abrirApp(tester);
    await fazerLogin(tester, '81900000002', equipe: true); // Cauã
    expect(naBarra('Cauã Silva · Barbeiro'), findsOneWidget);
    expect(aba('Agenda'), findsOneWidget);
    expect(aba('Fechamento'), findsOneWidget);
    expect(aba('Encaixe'), findsNothing);
    expect(aba('Faltas'), findsNothing);
    expect(find.text('Marcos Oliveira'), findsOneWidget); // 09:00 com o Cauã
    expect(find.text('Gustavo Ramos'), findsNothing); // 15:00 com o Rafael
  });

  testWidgets('APP-N08 dono registra atendimento e vê fechamento e faltas (RF-05, RF-06, RF-10)', (tester) async {
    await abrirApp(tester);
    await fazerLogin(tester, '81900000001', equipe: true); // Ricardo, dono
    expect(find.text('Gustavo Ramos'), findsOneWidget);

    await tocar(tester, find.text('Atendido').first); // Lucas, 10:00
    expect(find.byKey(const Key('campo-valor')), findsOneWidget);
    await tocar(tester, find.text('Registrar'));
    expect(find.text('Atendimento registrado.'), findsOneWidget);
    expect(find.textContaining('comissão R\$ 27,50'), findsOneWidget);

    await tocar(tester, aba('Fechamento'));
    expect(find.text('Fica para a barbearia'), findsOneWidget);
    expect(find.text(r'R$ 90,00'), findsOneWidget);
    expect(find.text(r'R$ 48,50'), findsOneWidget);

    await tocar(tester, aba('Faltas'));
    expect(find.text('Paulo Souza'), findsOneWidget);
    expect(find.text('28,6%'), findsOneWidget);
  });

  testWidgets('APP-N09 atendente faz encaixe e ele aparece na agenda (RF-11)', (tester) async {
    await abrirApp(tester);
    await fazerLogin(tester, '81900000004', equipe: true); // Júlia
    expect(aba('Fechamento'), findsNothing);
    expect(find.text('Atendido'), findsNothing);
    await tocar(tester, aba('Encaixe'));
    await tester.enterText(find.byKey(const Key('encaixe-telefone')), '81977770000');
    await tester.enterText(find.byKey(const Key('encaixe-nome')), 'Cliente da Porta');
    await tester.enterText(find.byKey(const Key('encaixe-hora')), '12:10');
    await tocar(tester, find.text('Encaixar'));
    expect(find.textContaining('Encaixe feito: Cliente da Porta'), findsOneWidget);
    await tocar(tester, aba('Agenda'));
    // A aba Agenda é recriada ao voltar e busca os dados de novo.
    expect(find.text('Cliente da Porta'), findsOneWidget);
    expect(find.textContaining('encaixe'), findsOneWidget);
  });

  testWidgets('APP-N10 dono troca as cores e o app inteiro muda (RF-07)', (tester) async {
    final estado = await abrirApp(tester);
    await fazerLogin(tester, '81900000001', equipe: true);
    await tocar(tester, aba('Aparência'));
    await tocar(tester, find.byKey(const Key('primaria-#14532d')));
    await tocar(tester, find.byKey(const Key('destaque-#0ea5e9')));
    await tocar(tester, find.text('Salvar aparência'));
    expect(find.textContaining('Aparência salva'), findsOneWidget);
    expect(estado.barbearia!.corPrimaria, '#14532d');
    final tema = Theme.of(tester.element(find.byType(NavigationBar)));
    expect(tema.extension<CoresMarca>()!.marca, const Color(0xFF14532D));
    expect(tema.colorScheme.primary, const Color(0xFF0EA5E9));
  });

  testWidgets('APP-N11 sessão vencida no servidor leva de volta ao login', (tester) async {
    final servidor = servidorFalso();
    final estado = await abrirApp(tester, servidor: servidor);
    await fazerLogin(tester, '81911110001');
    await tocar(tester, aba('Horários'));
    await servidor.sair(estado.cliente!.token); // o servidor invalida o token
    await tocar(tester, find.byKey(const Key('cancelar-13')));
    await tocar(tester, find.text('Sim, cancelar'));
    expect(find.text('Entrar para agendar'), findsOneWidget);
    expect(estado.cliente, isNull);
  });

  testWidgets('APP-N12 perfil: servidor e conexão, "Sobre o app" e sair', (tester) async {
    final estado = await abrirApp(tester);
    await fazerLogin(tester, '81911110001');
    await tocar(tester, aba('Perfil'));
    expect(find.text('Marcos Oliveira'), findsOneWidget);
    await tocar(tester, find.text('Servidor e conexão'));
    expect(find.text('Conectado ao servidor'), findsOneWidget);
    expect(find.byKey(const Key('campo-servidor')), findsOneWidget);
    await voltar(tester);
    await tocar(tester, find.text('Sobre o app'));
    for (final nome in ['Diego Henrique', 'Melvin Silva', 'Adriano Augusto']) {
      expect(find.text(nome), findsOneWidget);
    }
    await voltar(tester);
    await tocar(tester, find.text('Sair'));
    expect(find.text('Entrar para agendar'), findsOneWidget);
    expect(estado.cliente, isNull);
  });

  testWidgets('APP-N13 "Por dentro do app": disciplinas, assuntos e diagramas (conteúdo interdisciplinar)',
      (tester) async {
    await abrirApp(tester);
    await tocar(tester, find.text('Por dentro do app')); // já na tela de login
    expect(find.text('Conectado ao servidor'), findsOneWidget);
    expect(find.text('Nuvem e redes'), findsOneWidget);
    expect(find.text('Engenharia de software'), findsOneWidget);
    expect(find.text('Qualidade de software'), findsOneWidget);

    await tocar(tester, find.text('Medir tempo de resposta'));
    expect(find.textContaining('5 pedidos'), findsOneWidget);

    await tocar(tester, find.text('Nuvem e redes'));
    expect(find.text('Redes de Computadores · Cloud Computing'), findsOneWidget);
    expect(find.text('Cliente e servidor'), findsOneWidget);
    await tocar(tester, find.text('Modelos de serviço: IaaS, PaaS e SaaS'));
    expect(find.textContaining('Software como serviço'), findsOneWidget);
    await tocar(tester, find.text('Ver diagrama: Arquitetura do sistema'));
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await voltar(tester);
    await voltar(tester);

    await tocar(tester, find.text('Qualidade de software'));
    expect(find.text('ISO/IEC 25010'), findsOneWidget);
    await voltar(tester);

    await tocar(tester, find.text('Diagramas do projeto'));
    expect(find.byType(Image), findsWidgets);
    await tocar(tester, find.text('Estados do agendamento'));
    expect(naBarra('Estados do agendamento'), findsOneWidget);
  });

  testWidgets('APP-N14 login da equipe: troca para equipe, celulares de teste, menu e sair', (tester) async {
    await abrirApp(tester);
    await tocar(tester, find.text('Sou da equipe'));
    expect(find.text('Entrar na área da equipe'), findsOneWidget);
    await tocar(tester, find.text('Celulares de teste'));
    expect(find.text('(81) 90000-0001'), findsOneWidget);
    await fazerLogin(tester, '81900000003'); // Rafael, já com "Sou da equipe" escolhido
    expect(naBarra('Rafael Costa · Barbeiro'), findsOneWidget);
    await tocar(tester, find.byTooltip('Menu'));
    expect(find.text('Por dentro do app'), findsOneWidget);
    await tocar(tester, find.text('Sair da conta'));
    expect(find.text('Entrar na área da equipe'), findsOneWidget);
  });
}
