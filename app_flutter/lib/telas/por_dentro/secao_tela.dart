import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/conteudo/por_dentro.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/telas/por_dentro/diagramas_tela.dart';
import 'package:btd_barbearia/widgets/componentes.dart';

/// Uma disciplina: números em destaque e os assuntos em cartões que abrem e fecham.
class SecaoTela extends StatelessWidget {
  const SecaoTela({super.key, required this.secao});

  final Secao secao;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(secao.titulo)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [secao.cor.withValues(alpha: 0.28), Paleta.cartao],
              ),
              border: Border.all(color: secao.cor.withValues(alpha: 0.35)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(secao.icone, color: secao.cor, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(secao.disciplina,
                      style: TextStyle(color: secao.cor, fontWeight: FontWeight.w700, fontSize: 13)),
                ),
              ]),
              const SizedBox(height: 12),
              Text(secao.introducao, style: const TextStyle(fontSize: 15, height: 1.4)),
            ]),
          ),
          const SizedBox(height: 14),
          Row(children: [
            for (var i = 0; i < secao.numeros.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                  decoration: BoxDecoration(
                    color: Paleta.cartao,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Paleta.borda),
                  ),
                  child: Column(children: [
                    FittedBox(
                      child: Text(secao.numeros[i].$1,
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: secao.cor)),
                    ),
                    const SizedBox(height: 2),
                    Text(secao.numeros[i].$2,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Paleta.textoSecundario, fontSize: 11.5)),
                  ]),
                ),
              ),
            ],
          ]),
          const TituloSecao('Assuntos'),
          for (final (i, t) in secao.topicos.indexed) _CartaoTopico(topico: t, cor: secao.cor, aberto: i == 0),
        ],
      ),
    );
  }
}

class _CartaoTopico extends StatelessWidget {
  const _CartaoTopico({required this.topico, required this.cor, required this.aberto});

  final Topico topico;
  final Color cor;
  final bool aberto;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          initiallyExpanded: aberto,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          leading: IconeRedondo(topico.icone, cor: cor, tamanho: 40),
          title: Text(topico.titulo, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(topico.resumo, style: const TextStyle(color: Paleta.textoSecundario, fontSize: 13)),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          children: [
            for (final (rotulo, texto) in topico.itens)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6, right: 10),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
                  ),
                  Expanded(
                    child: Text.rich(TextSpan(children: [
                      TextSpan(text: '$rotulo  ', style: const TextStyle(fontWeight: FontWeight.w700)),
                      TextSpan(text: texto, style: const TextStyle(color: Color(0xFFD4D4D8))),
                    ])),
                  ),
                ]),
              ),
            if (topico.diagrama != null) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                onPressed: () => abrirDiagrama(context, topico.diagrama!),
                icon: const Icon(Icons.image_rounded),
                label: Text('Ver diagrama: ${topico.diagrama!.titulo}'),
              ),
            ],
          ],
        ),
      );
}
