import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/rotas.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/widgets/componentes.dart';

/// Várias barbearias usam o mesmo sistema (RNF-10): o cliente escolhe a sua.
class EscolherBarbeariaTela extends StatelessWidget {
  const EscolherBarbeariaTela({super.key});

  Future<void> _escolher(BuildContext context, String slug) async {
    try {
      await EstadoEscopo.ler(context).escolherBarbearia(slug);
      if (context.mounted) irParaInicio(context);
    } catch (e) {
      if (context.mounted) await avisarErro(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = EstadoEscopo.of(context);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Servidor e conexão',
            icon: const Icon(Icons.dns_rounded),
            onPressed: () => Navigator.pushNamed(context, Rotas.configuracoes),
          ),
        ],
      ),
      body: Column(children: [
        const AvisoOffline(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            children: [
              const LogoBtd(tamanho: 56),
              const SizedBox(height: 20),
              const Text('Escolha a barbearia',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
              const SizedBox(height: 4),
              const Text('Todas usam o sistema BTD. Você pode trocar depois no seu perfil.',
                  style: TextStyle(color: Paleta.textoSecundario)),
              const SizedBox(height: 24),
              if (estado.barbearias.isEmpty) const Vazio('Nenhuma barbearia cadastrada no servidor.'),
              for (final b in estado.barbearias)
                CartaoMenu(
                  icone: Icons.storefront_rounded,
                  titulo: b.nome,
                  subtitulo: 'Agendar horário e área da equipe',
                  aoTocar: () => _escolher(context, b.slug),
                ),
            ],
          ),
        ),
      ]),
    );
  }
}
