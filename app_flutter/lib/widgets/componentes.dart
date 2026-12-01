// Componentes visuais reutilizados pelas telas.

import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/dados/repositorio.dart';
import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/rotas.dart';
import 'package:btd_barbearia/tema.dart';

/// Carrega dados de forma assíncrona: mostra progresso, erro com "Tentar de novo" ou o conteúdo.
/// Para buscar de novo quando um filtro muda, troque a `key`.
class Carregar<T> extends StatefulWidget {
  const Carregar({super.key, required this.buscar, required this.construir});

  final Future<T> Function() buscar;
  final Widget Function(BuildContext context, T dados, Future<void> Function() recarregar) construir;

  @override
  State<Carregar<T>> createState() => _CarregarState<T>();
}

class _CarregarState<T> extends State<Carregar<T>> {
  late Future<T> _futuro = widget.buscar();

  Future<void> _recarregar() async {
    final futuro = widget.buscar();
    setState(() => _futuro = futuro);
    try {
      await futuro;
    } catch (_) {
      // o erro aparece na tela pelo FutureBuilder
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
        future: _futuro,
        builder: (context, s) {
          if (s.connectionState != ConnectionState.done) {
            return const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()));
          }
          if (s.hasError) return ErroComTentarDeNovo(mensagem: mensagemDeErro(s.error!), aoTentar: _recarregar);
          return widget.construir(context, s.data as T, _recarregar);
        },
      );
}

class ErroComTentarDeNovo extends StatelessWidget {
  const ErroComTentarDeNovo({super.key, required this.mensagem, required this.aoTentar});

  final String mensagem;
  final VoidCallback aoTentar;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.wifi_off_rounded, size: 48, color: Paleta.perigo),
            const SizedBox(height: 12),
            Text(mensagem, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
              onPressed: aoTentar,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar de novo'),
            ),
          ]),
        ),
      );
}

/// Mostra o erro numa mensagem. Se o login venceu (401), sai e volta para a tela de login.
Future<void> avisarErro(BuildContext context, Object erro, {TipoAcesso? sessao}) async {
  final mensageiro = ScaffoldMessenger.of(context);
  final navegador = Navigator.of(context);
  final estado = EstadoEscopo.ler(context);
  mensageiro.showSnackBar(SnackBar(content: Text(mensagemDeErro(erro))));
  if (sessao != null && erro is ErroApi && erro.naoAutenticado) {
    await estado.sair(sessao);
    navegador.pushNamedAndRemoveUntil(Rotas.login, (_) => false, arguments: sessao);
  }
}

/// Logo do app: tesoura dourada num círculo.
class LogoBtd extends StatelessWidget {
  const LogoBtd({super.key, this.tamanho = 72, this.logoUrl});

  final double tamanho;
  final String? logoUrl;

  @override
  Widget build(BuildContext context) {
    final destaque = CoresMarca.de(context).destaque;
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(destaque, Colors.white, 0.25)!, destaque, Color.lerp(destaque, Colors.black, 0.35)!],
        ),
        boxShadow: [BoxShadow(color: destaque.withValues(alpha: 0.35), blurRadius: 24, spreadRadius: 1)],
      ),
      child: ClipOval(
        child: logoUrl == null
            ? Icon(Icons.content_cut_rounded, size: tamanho * 0.5, color: textoSobre(destaque))
            : Image.network(
                logoUrl!,
                fit: BoxFit.cover,
                // se o logo não carregar, fica a tesoura
                errorBuilder: (_, _, _) =>
                    Icon(Icons.content_cut_rounded, size: tamanho * 0.5, color: textoSobre(destaque)),
              ),
      ),
    );
  }
}

/// Cartão com o degradê da cor da barbearia (cabeçalhos).
class CartaoMarca extends StatelessWidget {
  const CartaoMarca({super.key, required this.child, this.padding = const EdgeInsets.all(20)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final cores = CoresMarca.de(context);
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        gradient: cores.degrade,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: child,
    );
  }
}

/// Faixa que avisa que o app está no modo demonstração (sem servidor).
class AvisoOffline extends StatelessWidget {
  const AvisoOffline({super.key});

  @override
  Widget build(BuildContext context) {
    if (!EstadoEscopo.of(context).offline) return const SizedBox.shrink();
    return Container(
      key: const Key('aviso-offline'),
      width: double.infinity,
      color: Paleta.alerta.withValues(alpha: 0.12),
      padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
      child: Row(children: [
        const Icon(Icons.cloud_off_rounded, size: 18, color: Paleta.alerta),
        const SizedBox(width: 8),
        const Expanded(
          child: Text('Modo demonstração: sem servidor. Os dados ficam só neste aparelho.',
              style: TextStyle(color: Paleta.alerta, fontSize: 12.5)),
        ),
        TextButton(
          onPressed: () => Navigator.pushNamed(context, Rotas.configuracoes),
          child: const Text('Conectar', style: TextStyle(color: Paleta.alerta)),
        ),
      ]),
    );
  }
}

/// Cartão clicável usado nos menus.
class CartaoMenu extends StatelessWidget {
  const CartaoMenu({
    super.key,
    required this.icone,
    required this.titulo,
    required this.subtitulo,
    required this.aoTocar,
    this.cor,
  });

  final IconData icone;
  final String titulo;
  final String subtitulo;
  final VoidCallback aoTocar;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    final c = cor ?? CoresMarca.de(context).destaque;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            IconeRedondo(icone, cor: c),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 2),
                Text(subtitulo, style: const TextStyle(color: Paleta.textoSecundario, fontSize: 13)),
              ]),
            ),
            const Icon(Icons.chevron_right_rounded, color: Paleta.textoSecundario),
          ]),
        ),
      ),
    );
  }
}

/// Ícone dentro de um quadrado arredondado com fundo translúcido.
class IconeRedondo extends StatelessWidget {
  const IconeRedondo(this.icone, {super.key, this.cor, this.tamanho = 44});

  final IconData icone;
  final Color? cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final c = cor ?? CoresMarca.de(context).destaque;
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(color: c.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(tamanho * 0.32)),
      child: Icon(icone, color: c, size: tamanho * 0.52),
    );
  }
}

/// Selo colorido com o status do agendamento.
class SeloStatus extends StatelessWidget {
  const SeloStatus(this.status, {super.key});

  final StatusAgendamento status;

  @override
  Widget build(BuildContext context) {
    final cor = switch (status) {
      StatusAgendamento.agendado => Paleta.info,
      StatusAgendamento.aguardandoConfirmacao => Paleta.alerta,
      StatusAgendamento.confirmado || StatusAgendamento.concluido => Paleta.sucesso,
      StatusAgendamento.faltou => Paleta.perigo,
      StatusAgendamento.liberado || StatusAgendamento.cancelado => Paleta.textoSecundario,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cor.withValues(alpha: 0.4)),
      ),
      child: Text(status.texto, style: TextStyle(color: cor, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

/// Indicação "Passo X de N" do agendamento (RNF-04).
class IndicadorPasso extends StatelessWidget {
  const IndicadorPasso({super.key, required this.passo, required this.texto, this.total = 2});

  final int passo;
  final int total;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final destaque = CoresMarca.de(context).destaque;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          for (var i = 1; i <= total; i++)
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 5,
                margin: const EdgeInsets.only(right: 6),
                decoration: BoxDecoration(
                  color: i <= passo ? destaque : Paleta.borda,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 10),
        Text('Passo $passo de $total',
            style: TextStyle(color: destaque, fontWeight: FontWeight.w700, fontSize: 13, letterSpacing: 0.3)),
        const SizedBox(height: 2),
        Text(texto, style: Theme.of(context).textTheme.titleLarge),
      ]),
    );
  }
}

class TituloSecao extends StatelessWidget {
  const TituloSecao(this.texto, {super.key, this.acao});

  final String texto;
  final Widget? acao;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Row(children: [
          Expanded(
            child: Text(texto.toUpperCase(),
                style: const TextStyle(
                    color: Paleta.textoSecundario, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
          ),
          ?acao,
        ]),
      );
}

/// Cartão pequeno com um número em destaque.
class Indicador extends StatelessWidget {
  const Indicador({super.key, required this.rotulo, required this.valor, this.icone});

  final String rotulo;
  final String valor;
  final IconData? icone;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              if (icone != null) ...[
                Icon(icone, size: 16, color: CoresMarca.de(context).destaque),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(rotulo, style: const TextStyle(color: Paleta.textoSecundario, fontSize: 12.5)),
              ),
            ]),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(valor, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            ),
          ]),
        ),
      );
}

class Vazio extends StatelessWidget {
  const Vazio(this.texto, {super.key, this.icone = Icons.event_busy_rounded});

  final String texto;
  final IconData icone;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        child: Column(children: [
          Icon(icone, size: 40, color: Paleta.borda),
          const SizedBox(height: 10),
          Text(texto, textAlign: TextAlign.center, style: const TextStyle(color: Paleta.textoSecundario)),
        ]),
      );
}

/// Ontem / Hoje / Amanhã (deslocamento em dias a partir de hoje).
class SeletorDia extends StatelessWidget {
  const SeletorDia({super.key, required this.selecionado, required this.aoMudar, this.incluirAmanha = true});

  final int selecionado;
  final ValueChanged<int> aoMudar;
  final bool incluirAmanha;

  @override
  Widget build(BuildContext context) {
    final opcoes = [(-1, 'Ontem'), (0, 'Hoje'), if (incluirAmanha) (1, 'Amanhã')];
    return SegmentedButton<int>(
      showSelectedIcon: false,
      segments: [for (final (valor, texto) in opcoes) ButtonSegment(value: valor, label: Text(texto))],
      selected: {selecionado},
      onSelectionChanged: (s) => aoMudar(s.first),
    );
  }
}

/// Avatar com a inicial do nome.
class AvatarNome extends StatelessWidget {
  const AvatarNome(this.nome, {super.key, this.raio = 22, this.selecionado = false});

  final String nome;
  final double raio;
  final bool selecionado;

  @override
  Widget build(BuildContext context) {
    final destaque = CoresMarca.de(context).destaque;
    return CircleAvatar(
      radius: raio,
      backgroundColor: selecionado ? destaque : const Color(0xFF2A2A30),
      child: Text(
        nome.isEmpty ? '?' : nome.characters.first.toUpperCase(),
        style: TextStyle(
          fontSize: raio * 0.8,
          fontWeight: FontWeight.w800,
          color: selecionado ? textoSobre(destaque) : Paleta.texto,
        ),
      ),
    );
  }
}
