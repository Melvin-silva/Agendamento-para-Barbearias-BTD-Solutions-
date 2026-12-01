import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/rotas.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/telas/login_widget.dart';
import 'package:btd_barbearia/widgets/componentes.dart';

/// Tela de login: cliente ou equipe, com celular e código (RF-08). Sem CPF e sem senha (RD-01, D-06).
/// Pode receber o tipo de acesso inicial como argumento da rota.
class LoginTela extends StatefulWidget {
  const LoginTela({super.key});

  @override
  State<LoginTela> createState() => _LoginTelaState();
}

class _LoginTelaState extends State<LoginTela> {
  TipoAcesso? _tipo;

  TipoAcesso get tipo =>
      _tipo ?? (ModalRoute.of(context)?.settings.arguments as TipoAcesso? ?? TipoAcesso.cliente);

  void _aoEntrar(Sessao _) => Navigator.pushNamedAndRemoveUntil(
      context, tipo == TipoAcesso.cliente ? Rotas.cliente : Rotas.painel, (_) => false);

  Future<void> _trocarBarbearia() async {
    final navegador = Navigator.of(context);
    await EstadoEscopo.ler(context).trocarBarbearia();
    navegador.pushNamedAndRemoveUntil(Rotas.escolherBarbearia, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final estado = EstadoEscopo.of(context);
    final barbearia = estado.barbearia;
    if (barbearia == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final ehCliente = tipo == TipoAcesso.cliente;

    return Scaffold(
      body: Column(children: [
        const AvisoOffline(),
        Expanded(
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                CartaoMarca(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      LogoBtd(tamanho: 56, logoUrl: barbearia.logoUrl),
                      const Spacer(),
                      if (estado.barbearias.length > 1)
                        TextButton.icon(
                          style: TextButton.styleFrom(foregroundColor: Colors.white70),
                          onPressed: _trocarBarbearia,
                          icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                          label: const Text('Trocar'),
                        ),
                    ]),
                    const SizedBox(height: 18),
                    Text(barbearia.nome,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.schedule_rounded, size: 16, color: Colors.white70),
                      const SizedBox(width: 6),
                      Text('Aberto das ${barbearia.abreAs} às ${barbearia.fechaAs}',
                          style: const TextStyle(color: Colors.white70)),
                    ]),
                  ]),
                ),
                const SizedBox(height: 28),
                Text(ehCliente ? 'Entrar para agendar' : 'Entrar na área da equipe',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(
                  ehCliente
                      ? 'Sem cadastro e sem senha: só o seu celular. Enviamos um código pelo WhatsApp.'
                      : 'Dono, barbeiro ou atendente: entre com o celular cadastrado na barbearia.',
                  style: const TextStyle(color: Paleta.textoSecundario),
                ),
                const SizedBox(height: 20),
                SegmentedButton<TipoAcesso>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                        value: TipoAcesso.cliente, icon: Icon(Icons.person_rounded), label: Text('Sou cliente')),
                    ButtonSegment(
                        value: TipoAcesso.funcionario, icon: Icon(Icons.badge_rounded), label: Text('Sou da equipe')),
                  ],
                  selected: {tipo},
                  onSelectionChanged: (s) => setState(() => _tipo = s.first),
                ),
                const SizedBox(height: 20),
                FormularioLogin(key: ValueKey(tipo), tipo: tipo, aoEntrar: _aoEntrar),
                const SizedBox(height: 16),
                _CelularesDeTeste(ehCliente: ehCliente),
                const SizedBox(height: 8),
                Wrap(alignment: WrapAlignment.center, children: [
                  TextButton.icon(
                    onPressed: () => Navigator.pushNamed(context, Rotas.porDentro),
                    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: const Text('Por dentro do app'),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: Paleta.textoSecundario),
                    onPressed: () => Navigator.pushNamed(context, Rotas.configuracoes),
                    icon: const Icon(Icons.dns_rounded, size: 18),
                    label: const Text('Servidor'),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

/// Lista dos celulares dos dados de demonstração, para testar o app.
class _CelularesDeTeste extends StatelessWidget {
  const _CelularesDeTeste({required this.ehCliente});

  final bool ehCliente;

  @override
  Widget build(BuildContext context) {
    final linhas = ehCliente
        ? const [
            ('Cliente novo', 'qualquer celular'),
            ('Marcos Oliveira', '(81) 91111-0001'),
          ]
        : const [
            ('Dono · Ricardo Lima', '(81) 90000-0001'),
            ('Barbeiro · Cauã Silva', '(81) 90000-0002'),
            ('Barbeiro · Rafael Costa', '(81) 90000-0003'),
            ('Atendente · Júlia Santos', '(81) 90000-0004'),
          ];
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.science_rounded),
        title: const Text('Celulares de teste', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          for (final (quem, numero) in linhas)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Expanded(child: Text(quem, style: const TextStyle(color: Paleta.textoSecundario))),
                Text(numero, style: const TextStyle(fontWeight: FontWeight.w600)),
              ]),
            ),
        ],
      ),
    );
  }
}
