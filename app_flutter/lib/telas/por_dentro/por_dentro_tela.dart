import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/conteudo/por_dentro.dart';
import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/telas/por_dentro/diagramas_tela.dart';
import 'package:btd_barbearia/telas/por_dentro/secao_tela.dart';
import 'package:btd_barbearia/widgets/componentes.dart';

/// "Por dentro do app": como este sistema usa Cloud Computing e Engenharia e Qualidade de Software.
class PorDentroTela extends StatelessWidget {
  const PorDentroTela({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Por dentro do app')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          const CartaoMarca(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 32),
              SizedBox(height: 12),
              Text('Como o BTD Barbearia funciona',
                  style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
              SizedBox(height: 6),
              Text('Da rede e da nuvem até os testes: o que está por trás de cada toque neste app.',
                  style: TextStyle(color: Colors.white70)),
            ]),
          ),
          const SizedBox(height: 16),
          const _ConexaoAoVivo(),
          const TituloSecao('Disciplinas integradas'),
          for (final s in todasAsSecoes)
            _CartaoSecao(
              secao: s,
              aoTocar: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SecaoTela(secao: s))),
            ),
          const TituloSecao('Modelagem'),
          CartaoMenu(
            icone: Icons.account_tree_rounded,
            cor: const Color(0xFFF472B6),
            titulo: 'Diagramas do projeto',
            subtitulo: '${todosOsDiagramas.length} diagramas UML: casos de uso, estados, sequência, dados…',
            aoTocar: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DiagramasTela())),
          ),
        ],
      ),
    );
  }
}

class _CartaoSecao extends StatelessWidget {
  const _CartaoSecao({required this.secao, required this.aoTocar});

  final Secao secao;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              IconeRedondo(secao.icone, cor: secao.cor, tamanho: 52),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(secao.titulo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                  const SizedBox(height: 2),
                  Text(secao.disciplina, style: TextStyle(color: secao.cor, fontSize: 12.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('${secao.topicos.length} assuntos',
                      style: const TextStyle(color: Paleta.textoSecundario, fontSize: 12.5)),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: Paleta.textoSecundario),
            ]),
          ),
        ),
      );
}

/// Mostra a conexão real deste aparelho com o servidor e mede o tempo de resposta (latência).
class _ConexaoAoVivo extends StatefulWidget {
  const _ConexaoAoVivo();

  @override
  State<_ConexaoAoVivo> createState() => _ConexaoAoVivoState();
}

class _ConexaoAoVivoState extends State<_ConexaoAoVivo> {
  List<int>? _medidas;
  bool _medindo = false;
  String? _erro;

  Future<void> _medir() async {
    final repo = EstadoEscopo.ler(context).repositorio;
    setState(() {
      _medindo = true;
      _erro = null;
    });
    final medidas = <int>[];
    try {
      for (var i = 0; i < 5; i++) {
        final relogio = Stopwatch()..start();
        await repo.agora();
        medidas.add(relogio.elapsedMilliseconds);
      }
      if (mounted) setState(() => _medidas = medidas);
    } catch (_) {
      if (mounted) setState(() => _erro = 'O servidor não respondeu.');
    } finally {
      if (mounted) setState(() => _medindo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = EstadoEscopo.of(context);
    final offline = estado.offline;
    final medidas = _medidas;
    final media = medidas == null ? null : medidas.reduce((a, b) => a + b) / medidas.length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            IconeRedondo(offline ? Icons.cloud_off_rounded : Icons.cloud_done_rounded,
                cor: offline ? Paleta.alerta : Paleta.sucesso),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Este aparelho agora', style: TextStyle(color: Paleta.textoSecundario, fontSize: 12.5)),
                Text(offline ? 'Modo demonstração (sem rede)' : 'Conectado ao servidor',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          _linha('Servidor', offline ? 'nenhum: dados neste aparelho' : estado.servidor),
          _linha('Protocolo', offline ? '—' : estado.servidor.startsWith('https') ? 'HTTPS (cifrado)' : 'HTTP'),
          _linha('Barbearia', estado.barbearia?.nome ?? '—'),
          if (media != null)
            _linha('Latência média', '${media.toStringAsFixed(0)} ms (${medidas!.length} pedidos)', destaque: true),
          if (_erro != null) _linha('Resultado', _erro!),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
            onPressed: _medindo ? null : _medir,
            icon: _medindo
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.speed_rounded),
            label: const Text('Medir tempo de resposta'),
          ),
        ]),
      ),
    );
  }

  Widget _linha(String rotulo, String valor, {bool destaque = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 120, child: Text(rotulo, style: const TextStyle(color: Paleta.textoSecundario))),
          Expanded(
            child: Text(valor,
                style: TextStyle(
                    fontWeight: FontWeight.w600, color: destaque ? CoresMarca.de(context).destaque : Paleta.texto)),
          ),
        ]),
      );
}
