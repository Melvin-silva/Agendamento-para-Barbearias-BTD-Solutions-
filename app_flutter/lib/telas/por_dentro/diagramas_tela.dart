import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/conteudo/por_dentro.dart';
import 'package:btd_barbearia/tema.dart';

void abrirDiagrama(BuildContext context, Diagrama d) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => DiagramaTela(diagrama: d)));

/// Galeria com os diagramas UML do projeto.
class DiagramasTela extends StatelessWidget {
  const DiagramasTela({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Diagramas do projeto')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          for (final d in todosOsDiagramas)
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => abrirDiagrama(context, d),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Container(
                    height: 150,
                    color: Colors.white,
                    padding: const EdgeInsets.all(10),
                    child: Image.asset(d.caminho, fit: BoxFit.contain),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(d.titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                      const SizedBox(height: 2),
                      Text(d.descricao, style: const TextStyle(color: Paleta.textoSecundario, fontSize: 13)),
                    ]),
                  ),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

/// Um diagrama em tela cheia, com zoom por pinça.
class DiagramaTela extends StatelessWidget {
  const DiagramaTela({super.key, required this.diagrama});

  final Diagrama diagrama;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(diagrama.titulo)),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(diagrama.descricao, style: const TextStyle(color: Paleta.textoSecundario)),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            clipBehavior: Clip.antiAlias,
            child: InteractiveViewer(
              maxScale: 5,
              child: Center(child: Image.asset(diagrama.caminho, fit: BoxFit.contain)),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.pinch_rounded, size: 16, color: Paleta.textoSecundario),
            SizedBox(width: 6),
            Text('Use dois dedos para ampliar', style: TextStyle(color: Paleta.textoSecundario, fontSize: 12.5)),
          ]),
        ),
      ]),
    );
  }
}
