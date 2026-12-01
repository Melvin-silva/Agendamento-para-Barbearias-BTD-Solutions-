import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/rotas.dart';
import 'package:btd_barbearia/telas/cliente/agendar_aba.dart';
import 'package:btd_barbearia/telas/cliente/horarios_aba.dart';
import 'package:btd_barbearia/telas/cliente/inicio_aba.dart';
import 'package:btd_barbearia/telas/cliente/perfil_aba.dart';
import 'package:btd_barbearia/widgets/componentes.dart';

/// Abas da área do cliente (barra de navegação inferior).
abstract final class AbaCliente {
  static const inicio = 0;
  static const agendar = 1;
  static const horarios = 2;
  static const perfil = 3;
}

/// Área do cliente: Início, Agendar, Meus horários e Perfil.
/// O argumento da rota (int) escolhe a aba que abre primeiro.
class ClienteTela extends StatefulWidget {
  const ClienteTela({super.key});

  /// Troca de aba a partir de qualquer tela dentro da área do cliente.
  static void irPara(BuildContext context, int aba, {Servico? servico}) =>
      context.findAncestorStateOfType<_ClienteTelaState>()?._ir(aba, servico: servico);

  @override
  State<ClienteTela> createState() => _ClienteTelaState();
}

class _ClienteTelaState extends State<ClienteTela> {
  int? _aba;
  Servico? _servicoEscolhido;

  int get aba => _aba ?? (ModalRoute.of(context)?.settings.arguments as int? ?? AbaCliente.inicio);

  void _ir(int aba, {Servico? servico}) => setState(() {
        _aba = aba;
        _servicoEscolhido = servico;
      });

  @override
  Widget build(BuildContext context) {
    final estado = EstadoEscopo.of(context);
    if (estado.cliente == null || estado.barbearia == null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: FilledButton(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(context, Rotas.login, (_) => false),
              child: const Text('Entrar'),
            ),
          ),
        ),
      );
    }

    final paginas = [
      const InicioAba(),
      AgendarAba(key: ValueKey(_servicoEscolhido?.id), servicoInicial: _servicoEscolhido),
      const HorariosAba(),
      const PerfilAba(),
    ];
    return Scaffold(
      body: Column(children: [
        const AvisoOffline(),
        Expanded(child: SafeArea(bottom: false, child: paginas[aba])),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: aba,
        onDestinationSelected: _ir,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Início'),
          NavigationDestination(
              icon: Icon(Icons.add_circle_outline_rounded), selectedIcon: Icon(Icons.add_circle_rounded), label: 'Agendar'),
          NavigationDestination(
              icon: Icon(Icons.event_note_outlined), selectedIcon: Icon(Icons.event_note_rounded), label: 'Horários'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Perfil'),
        ],
      ),
    );
  }
}

/// Título grande no topo de cada aba.
class CabecalhoAba extends StatelessWidget {
  const CabecalhoAba(this.titulo, {super.key, this.subtitulo, this.acao});

  final String titulo;
  final String? subtitulo;
  final Widget? acao;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titulo, style: Theme.of(context).textTheme.headlineSmall),
              if (subtitulo != null)
                Text(subtitulo!, style: const TextStyle(color: Color(0xFFA1A1AA))),
            ]),
          ),
          ?acao,
        ]),
      );
}
