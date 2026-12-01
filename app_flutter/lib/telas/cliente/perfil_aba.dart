import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/rotas.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/telas/cliente/cliente_tela.dart';
import 'package:btd_barbearia/util/formato.dart';
import 'package:btd_barbearia/widgets/componentes.dart';
import 'package:btd_barbearia/widgets/menu_sistema.dart';

/// Perfil do cliente: dados, atalhos do app e sair.
class PerfilAba extends StatelessWidget {
  const PerfilAba({super.key});

  Future<void> _sair(BuildContext context) async {
    final navegador = Navigator.of(context);
    await EstadoEscopo.ler(context).sair(TipoAcesso.cliente);
    navegador.pushNamedAndRemoveUntil(Rotas.login, (_) => false);
  }

  Future<void> _trocarBarbearia(BuildContext context) async {
    final navegador = Navigator.of(context);
    await EstadoEscopo.ler(context).trocarBarbearia();
    navegador.pushNamedAndRemoveUntil(Rotas.escolherBarbearia, (_) => false);
  }

  void _areaDaEquipe(BuildContext context) {
    final estado = EstadoEscopo.ler(context);
    if (estado.equipe != null) {
      Navigator.pushNamed(context, Rotas.painel);
    } else {
      Navigator.pushNamed(context, Rotas.login, arguments: TipoAcesso.funcionario);
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = EstadoEscopo.of(context);
    final usuario = estado.cliente!.usuario;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        const CabecalhoAba('Perfil'),
        CartaoMarca(
          child: Row(children: [
            AvatarNome(usuario.nome, raio: 30),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(usuario.nome,
                    style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                if (usuario.telefone != null)
                  Text(telefoneFormatado(usuario.telefone!), style: const TextStyle(color: Colors.white70)),
                Text('Cliente · ${estado.barbearia!.nome}', style: const TextStyle(color: Colors.white70)),
              ]),
            ),
          ]),
        ),
        const TituloSecao('Atalhos'),
        CartaoMenu(
          icone: Icons.event_note_rounded,
          titulo: 'Meus horários',
          subtitulo: 'Próximos e histórico',
          aoTocar: () => ClienteTela.irPara(context, AbaCliente.horarios),
        ),
        CartaoMenu(
          icone: Icons.badge_rounded,
          titulo: 'Área da equipe',
          subtitulo: 'Para dono, barbeiros e atendente',
          aoTocar: () => _areaDaEquipe(context),
        ),
        const TituloSecao('Sobre o sistema'),
        ...menuDoSistema(context),
        if (estado.barbearias.length > 1)
          CartaoMenu(
            icone: Icons.swap_horiz_rounded,
            titulo: 'Trocar de barbearia',
            subtitulo: 'Outras barbearias que usam o BTD',
            aoTocar: () => _trocarBarbearia(context),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: Paleta.perigo, side: const BorderSide(color: Paleta.perigo)),
          onPressed: () => _sair(context),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Sair'),
        ),
      ],
    );
  }
}
