import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/rotas.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/widgets/componentes.dart';

/// Itens comuns ao perfil do cliente e ao menu da equipe.
/// [aoEscolher] roda antes de navegar (ex.: fechar o menu).
List<Widget> menuDoSistema(BuildContext context, {VoidCallback? aoEscolher}) {
  final estado = EstadoEscopo.of(context);
  final navegador = Navigator.of(context);
  void ir(String rota) {
    aoEscolher?.call();
    navegador.pushNamed(rota);
  }

  return [
    CartaoMenu(
      icone: Icons.auto_awesome_rounded,
      titulo: 'Por dentro do app',
      subtitulo: 'Nuvem, engenharia e qualidade deste sistema',
      aoTocar: () => ir(Rotas.porDentro),
    ),
    CartaoMenu(
      icone: estado.offline ? Icons.cloud_off_rounded : Icons.cloud_done_rounded,
      cor: estado.offline ? Paleta.alerta : Paleta.sucesso,
      titulo: 'Servidor e conexão',
      subtitulo: estado.offline ? 'Modo demonstração' : estado.servidor,
      aoTocar: () => ir(Rotas.configuracoes),
    ),
    if (!estado.offline)
      CartaoMenu(
        icone: Icons.chat_rounded,
        cor: const Color(0xFF25D366),
        titulo: 'Simulador de WhatsApp',
        subtitulo: 'Lembrete 24h antes, resposta SIM e liberação',
        aoTocar: () => ir(Rotas.whatsapp),
      ),
    CartaoMenu(
      icone: Icons.info_outline_rounded,
      cor: Paleta.info,
      titulo: 'Sobre o app',
      subtitulo: 'Equipe e versão',
      aoTocar: () => ir(Rotas.sobre),
    ),
  ];
}
