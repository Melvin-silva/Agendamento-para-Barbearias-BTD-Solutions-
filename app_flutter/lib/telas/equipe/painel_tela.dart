import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/rotas.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/telas/equipe/abas.dart';
import 'package:btd_barbearia/widgets/componentes.dart';
import 'package:btd_barbearia/widgets/menu_sistema.dart';

/// Painel da equipe. As abas dependem do perfil (RN-14):
/// barbeiro vê só o que é dele; atendente faz encaixes mas não vê dinheiro; o dono vê tudo.
class PainelTela extends StatefulWidget {
  const PainelTela({super.key});

  @override
  State<PainelTela> createState() => _PainelTelaState();
}

class _PainelTelaState extends State<PainelTela> {
  int _aba = 0;

  Future<void> _sair() async {
    final navegador = Navigator.of(context);
    await EstadoEscopo.ler(context).sair(TipoAcesso.funcionario);
    navegador.pushNamedAndRemoveUntil(Rotas.login, (_) => false, arguments: TipoAcesso.funcionario);
  }

  void _abrirMenu() => showModalBottomSheet<void>(
        context: context,
        backgroundColor: Paleta.superficie,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (c) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ...menuDoSistema(c, aoEscolher: () => Navigator.pop(c)),
              const SizedBox(height: 4),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                    foregroundColor: Paleta.perigo, side: const BorderSide(color: Paleta.perigo)),
                onPressed: () {
                  Navigator.pop(c);
                  _sair();
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sair da conta'),
              ),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final estado = EstadoEscopo.of(context);
    final sessao = estado.equipe;
    if (sessao == null) {
      return Scaffold(
        body: Center(
          child: FilledButton(
            onPressed: () => Navigator.pushNamedAndRemoveUntil(context, Rotas.login, (_) => false,
                arguments: TipoAcesso.funcionario),
            child: const Text('Entrar'),
          ),
        ),
      );
    }
    final usuario = sessao.usuario;
    final perfil = usuario.perfil;
    final repo = estado.repositorio;

    // As abas dependem só do perfil; o conteúdo usa os dados carregados do servidor.
    final abas = <(NavigationDestination, Widget Function(ContextoPainel))>[
      (
        const NavigationDestination(
            icon: Icon(Icons.today_outlined), selectedIcon: Icon(Icons.today_rounded), label: 'Agenda'),
        (c) => AbaAgenda(contexto: c)
      ),
      if (perfil == Perfil.dono || perfil == Perfil.atendente)
        (
          const NavigationDestination(
              icon: Icon(Icons.add_circle_outline_rounded), selectedIcon: Icon(Icons.add_circle_rounded), label: 'Encaixe'),
          (c) => AbaEncaixe(contexto: c)
        ),
      if (perfil != Perfil.atendente)
        (
          const NavigationDestination(
              icon: Icon(Icons.payments_outlined), selectedIcon: Icon(Icons.payments_rounded), label: 'Fechamento'),
          (c) => AbaFechamento(contexto: c)
        ),
      if (perfil == Perfil.dono)
        (
          const NavigationDestination(
              icon: Icon(Icons.person_off_outlined), selectedIcon: Icon(Icons.person_off_rounded), label: 'Faltas'),
          (c) => AbaFaltas(contexto: c)
        ),
      if (perfil == Perfil.dono)
        (
          const NavigationDestination(
              icon: Icon(Icons.palette_outlined), selectedIcon: Icon(Icons.palette_rounded), label: 'Aparência'),
          (c) => AbaAparencia(contexto: c)
        ),
    ];
    final atual = _aba.clamp(0, abas.length - 1);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(children: [
          AvatarNome(usuario.nome, raio: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${usuario.nome} · ${perfil.nome}',
                  overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              Text(estado.barbearia!.nome, style: const TextStyle(fontSize: 12.5, color: Paleta.textoSecundario)),
            ]),
          ),
        ]),
        actions: [
          IconButton(tooltip: 'Menu', icon: const Icon(Icons.more_horiz_rounded), onPressed: _abrirMenu),
          IconButton(tooltip: 'Sair', icon: const Icon(Icons.logout_rounded), onPressed: _sair),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: atual,
        onDestinationSelected: (i) => setState(() => _aba = i),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [for (final a in abas) a.$1],
      ),
      body: Column(children: [
        const AvisoOffline(),
        Expanded(
          child: Carregar<ContextoPainel>(
            buscar: () async {
              final agora = await repo.agora();
              return ContextoPainel(
                token: sessao.token,
                perfil: perfil,
                usuarioId: usuario.id,
                hoje: agora.substring(0, 10),
                barbeiros: await repo.barbeirosDoPainel(sessao.token),
                servicos: await repo.servicos(estado.barbearia!.slug),
              );
            },
            construir: (context, contexto, _) =>
                KeyedSubtree(key: ValueKey(atual), child: abas[atual].$2(contexto)),
          ),
        ),
      ]),
    );
  }
}
