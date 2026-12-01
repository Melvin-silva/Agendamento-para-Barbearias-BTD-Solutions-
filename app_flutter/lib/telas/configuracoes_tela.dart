import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/dados/repositorio.dart';
import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/rotas.dart';

/// Endereço do servidor e troca entre modo conectado e modo demonstração.
class ConfiguracoesTela extends StatefulWidget {
  const ConfiguracoesTela({super.key});

  @override
  State<ConfiguracoesTela> createState() => _ConfiguracoesTelaState();
}

class _ConfiguracoesTelaState extends State<ConfiguracoesTela> {
  late final _endereco = TextEditingController(text: EstadoEscopo.ler(context).servidor);
  bool _ocupado = false;
  String? _erro;

  @override
  void dispose() {
    _endereco.dispose();
    super.dispose();
  }

  Future<void> _executar(Future<void> Function(AppEstado estado) acao) async {
    final estado = EstadoEscopo.ler(context);
    final navegador = Navigator.of(context);
    setState(() {
      _ocupado = true;
      _erro = null;
    });
    try {
      await acao(estado);
      navegador.pushNamedAndRemoveUntil(
          estado.barbearia != null ? destinoInicial(estado) : Rotas.escolherBarbearia, (_) => false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _ocupado = false;
          _erro = mensagemDeErro(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = EstadoEscopo.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Servidor e conexão')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: Icon(estado.offline ? Icons.cloud_off : Icons.cloud_done),
              title: Text(!estado.conectado
                  ? 'Desconectado'
                  : estado.offline
                      ? 'Modo demonstração (sem servidor)'
                      : 'Conectado ao servidor'),
              subtitle: Text(estado.offline ? 'Os dados ficam só neste aparelho.' : estado.servidor),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('campo-servidor'),
            controller: _endereco,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'Endereço do servidor',
              hintText: 'http://localhost:3000',
              prefixIcon: Icon(Icons.dns),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'No computador: http://localhost:3000 · no emulador Android: http://10.0.2.2:3000 · '
            'no celular: o IP do computador na mesma rede Wi-Fi, ex.: http://192.168.0.10:3000',
            style: TextStyle(fontSize: 12, color: Color(0xFFA1A1AA)),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _ocupado ? null : () => _executar((e) => e.conectar(novoServidor: _endereco.text)),
            icon: const Icon(Icons.link),
            label: const Text('Conectar'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _ocupado ? null : () => _executar((e) => e.usarModoDemonstracao()),
            icon: const Icon(Icons.cloud_off),
            label: const Text('Usar modo demonstração'),
          ),
          if (_ocupado) const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
          if (_erro != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
        ],
      ),
    );
  }
}
