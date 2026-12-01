import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/rotas.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/telas/abertura_tela.dart';
import 'package:btd_barbearia/telas/cliente/cliente_tela.dart';
import 'package:btd_barbearia/telas/configuracoes_tela.dart';
import 'package:btd_barbearia/telas/equipe/painel_tela.dart';
import 'package:btd_barbearia/telas/escolher_barbearia_tela.dart';
import 'package:btd_barbearia/telas/login_tela.dart';
import 'package:btd_barbearia/telas/por_dentro/por_dentro_tela.dart';
import 'package:btd_barbearia/telas/sobre_tela.dart';
import 'package:btd_barbearia/telas/whatsapp_tela.dart';

class BtdApp extends StatelessWidget {
  const BtdApp({super.key, required this.estado});

  final AppEstado estado;

  @override
  Widget build(BuildContext context) {
    return EstadoEscopo(
      estado: estado,
      child: Builder(
        // O tema segue as cores da barbearia aberta (RF-07).
        builder: (context) => MaterialApp(
          title: 'BTD Barbearia',
          debugShowCheckedModeBanner: false,
          theme: criarTema(EstadoEscopo.of(context).barbearia),
          themeMode: ThemeMode.dark,
          initialRoute: Rotas.abertura,
          routes: {
            Rotas.abertura: (_) => const AberturaTela(),
            Rotas.escolherBarbearia: (_) => const EscolherBarbeariaTela(),
            Rotas.login: (_) => const LoginTela(),
            Rotas.cliente: (_) => const ClienteTela(),
            Rotas.painel: (_) => const PainelTela(),
            Rotas.porDentro: (_) => const PorDentroTela(),
            Rotas.configuracoes: (_) => const ConfiguracoesTela(),
            Rotas.sobre: (_) => const SobreTela(),
            Rotas.whatsapp: (_) => const WhatsAppTela(),
          },
        ),
      ),
    );
  }
}
