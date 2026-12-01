import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/dados/regras.dart';
import 'package:btd_barbearia/dados/repositorio.dart';
import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/tema.dart';

/// Formulário de login em duas etapas: celular → código de 6 dígitos (RF-08).
/// Usado pelo cliente e pela equipe. Sem CPF (RD-01).
class FormularioLogin extends StatefulWidget {
  const FormularioLogin({super.key, required this.tipo, required this.aoEntrar});

  final TipoAcesso tipo;
  final void Function(Sessao sessao) aoEntrar;

  @override
  State<FormularioLogin> createState() => _FormularioLoginState();
}

class _FormularioLoginState extends State<FormularioLogin> {
  final _telefone = TextEditingController();
  final _nome = TextEditingController();
  final _codigo = TextEditingController();
  PedidoCodigo? _pedido;
  bool _ocupado = false;
  String? _erro;

  @override
  void dispose() {
    _telefone.dispose();
    _nome.dispose();
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _executar(Future<void> Function() acao) async {
    setState(() {
      _ocupado = true;
      _erro = null;
    });
    try {
      await acao();
    } catch (e) {
      if (mounted) setState(() => _erro = mensagemDeErro(e));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  void _pedirCodigo() {
    if (!telefoneValido(_telefone.text)) {
      setState(() => _erro = 'Informe um celular válido com DDD.');
      return;
    }
    final estado = EstadoEscopo.ler(context);
    _executar(() async {
      final pedido = await estado.repositorio
          .pedirCodigo(estado.barbearia!.slug, telefone: _telefone.text, tipo: widget.tipo);
      if (mounted) setState(() => _pedido = pedido);
    });
  }

  void _entrar() {
    final estado = EstadoEscopo.ler(context);
    _executar(() async {
      final sessao = await estado.repositorio.verificarCodigo(
        estado.barbearia!.slug,
        telefone: _telefone.text,
        codigo: _codigo.text.trim(),
        tipo: widget.tipo,
        nome: _pedido!.clienteNovo ? _nome.text : null,
      );
      await estado.entrar(widget.tipo, sessao);
      widget.aoEntrar(sessao);
    });
  }

  void _trocarNumero() => setState(() {
        _pedido = null;
        _codigo.clear();
        _erro = null;
      });

  @override
  Widget build(BuildContext context) {
    final pedido = _pedido;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(
        key: const Key('campo-telefone'),
        controller: _telefone,
        enabled: pedido == null && !_ocupado,
        keyboardType: TextInputType.phone,
        decoration: const InputDecoration(
          labelText: 'Celular (WhatsApp)',
          hintText: '(81) 99999-9999',
          prefixIcon: Icon(Icons.phone_iphone_rounded),
        ),
        onSubmitted: (_) => _pedirCodigo(),
      ),
      const SizedBox(height: 16),
      if (pedido == null)
        FilledButton.icon(
          onPressed: _ocupado ? null : _pedirCodigo,
          icon: const Icon(Icons.sms_rounded),
          label: const Text('Receber código'),
        )
      else ...[
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: CoresMarca.de(context).destaque.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: CoresMarca.de(context).destaque.withValues(alpha: 0.4)),
          ),
          child: Text(
            pedido.codigoDemonstracao == null
                ? pedido.mensagem
                : '${pedido.mensagem} Modo demonstração: o código é ${pedido.codigoDemonstracao}.',
            key: const Key('aviso-codigo'),
          ),
        ),
        const SizedBox(height: 16),
        if (pedido.clienteNovo) ...[
          TextField(
            key: const Key('campo-nome'),
            controller: _nome,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Seu nome', prefixIcon: Icon(Icons.person_rounded)),
          ),
          const SizedBox(height: 16),
        ],
        TextField(
          key: const Key('campo-codigo'),
          controller: _codigo,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: const InputDecoration(
            labelText: 'Código de 6 dígitos',
            prefixIcon: Icon(Icons.lock_rounded),
            counterText: '',
          ),
          onSubmitted: (_) => _entrar(),
        ),
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('botao-entrar'),
          onPressed: _ocupado ? null : _entrar,
          child: const Text('Entrar'),
        ),
        const SizedBox(height: 4),
        TextButton(onPressed: _ocupado ? null : _trocarNumero, child: const Text('Trocar número / pedir outro código')),
      ],
      if (_ocupado) const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator())),
      if (_erro != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(_erro!, key: const Key('erro-login'), style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ),
    ]);
  }
}
