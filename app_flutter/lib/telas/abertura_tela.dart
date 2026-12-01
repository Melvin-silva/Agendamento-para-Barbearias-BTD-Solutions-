import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/dados/repositorio.dart';
import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/rotas.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/widgets/componentes.dart';

/// Abertura: conecta ao servidor. Se não conseguir, oferece tentar de novo,
/// trocar o endereço ou usar o modo demonstração (offline).
class AberturaTela extends StatefulWidget {
  const AberturaTela({super.key});

  @override
  State<AberturaTela> createState() => _AberturaTelaState();
}

class _AberturaTelaState extends State<AberturaTela> {
  String? _erro;
  bool _conectando = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_conectar);
  }

  Future<void> _conectar() async {
    setState(() {
      _conectando = true;
      _erro = null;
    });
    try {
      await EstadoEscopo.ler(context).conectar();
      if (mounted) irParaInicio(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _conectando = false;
          _erro = mensagemDeErro(e);
        });
      }
    }
  }

  Future<void> _modoDemonstracao() async {
    await EstadoEscopo.ler(context).usarModoDemonstracao();
    if (mounted) irParaInicio(context);
  }

  @override
  Widget build(BuildContext context) {
    final estado = EstadoEscopo.of(context);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.1,
            colors: [Color(0xFF26221A), Paleta.fundo],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const LogoBtd(tamanho: 96),
                  const SizedBox(height: 24),
                  const Text('BTD Barbearia',
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                  const SizedBox(height: 6),
                  const Text('Seu horário marcado em poucos toques',
                      style: TextStyle(color: Paleta.textoSecundario, fontSize: 15)),
                  const SizedBox(height: 40),
                  if (_conectando) ...[
                    const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3)),
                    const SizedBox(height: 14),
                    Text('Conectando a ${estado.servidor}…',
                        style: const TextStyle(color: Paleta.textoSecundario, fontSize: 13)),
                  ] else
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          const Row(children: [
                            IconeRedondo(Icons.cloud_off_rounded, cor: Paleta.perigo),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text('Não foi possível conectar ao servidor',
                                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                            ),
                          ]),
                          const SizedBox(height: 12),
                          Text(_erro ?? '', style: const TextStyle(color: Paleta.textoSecundario)),
                          const SizedBox(height: 20),
                          FilledButton.icon(
                            onPressed: _conectar,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Tentar de novo'),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: _modoDemonstracao,
                            icon: const Icon(Icons.play_circle_outline_rounded),
                            label: const Text('Usar modo demonstração'),
                          ),
                          const SizedBox(height: 4),
                          TextButton.icon(
                            onPressed: () => Navigator.pushNamed(context, Rotas.configuracoes),
                            icon: const Icon(Icons.dns_rounded, size: 18),
                            label: const Text('Alterar endereço do servidor'),
                          ),
                        ]),
                      ),
                    ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
