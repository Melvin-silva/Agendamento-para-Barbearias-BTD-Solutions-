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
            child: Column(children: [
              ListTile(
                leading: Icon(estado.offline ? Icons.cloud_off : Icons.cloud_done),
                title: Text(!estado.conectado
                    ? 'Desconectado'
                    : estado.offline
                        ? 'Modo demonstração (sem servidor)'
                        : 'Conectado ao servidor'),
                subtitle: Text(estado.offline ? 'Os dados ficam só neste aparelho.' : estado.servidor),
              ),
              if (estado.conectado && !estado.offline) const _TesteDeConexao(),
            ]),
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

/// Testa a conexão com o servidor: faz 5 pedidos e mostra o tempo de resposta e o protocolo.
class _TesteDeConexao extends StatefulWidget {
  const _TesteDeConexao();

  @override
  State<_TesteDeConexao> createState() => _TesteDeConexaoState();
}

class _TesteDeConexaoState extends State<_TesteDeConexao> {
  List<int>? _medidas;
  bool _testando = false;
  String? _erro;

  Future<void> _testar() async {
    final repo = EstadoEscopo.ler(context).repositorio;
    setState(() {
      _testando = true;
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
    } catch (e) {
      if (mounted) setState(() => _erro = mensagemDeErro(e));
    } finally {
      if (mounted) setState(() => _testando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final servidor = EstadoEscopo.of(context).servidor;
    final medidas = _medidas;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (medidas != null) ...[
          _linha('Tempo de resposta', '${(medidas.reduce((a, b) => a + b) / medidas.length).toStringAsFixed(0)} ms '
              '(média de ${medidas.length} pedidos)'),
          _linha('Protocolo', servidor.startsWith('https') ? 'HTTPS (cifrado)' : 'HTTP'),
          const SizedBox(height: 8),
        ],
        if (_erro != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(_erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        OutlinedButton.icon(
          onPressed: _testando ? null : _testar,
          icon: _testando
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.speed),
          label: const Text('Testar conexão'),
        ),
      ]),
    );
  }

  Widget _linha(String rotulo, String valor) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 140, child: Text(rotulo, style: const TextStyle(color: Color(0xFFA1A1AA)))),
          Expanded(child: Text(valor, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );
}
