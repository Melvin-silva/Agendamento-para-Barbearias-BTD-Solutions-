import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/dados/simulador_whatsapp.dart';
import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/util/formato.dart';
import 'package:btd_barbearia/widgets/componentes.dart';

const _verdeWhats = Color(0xFF25D366);

/// Simulador de WhatsApp (servidor em modo demonstração): conversa de um contato,
/// resposta ao lembrete (RF-03) e relógio adiantado para ver a liberação (RF-04).
class WhatsAppTela extends StatefulWidget {
  const WhatsAppTela({super.key});

  @override
  State<WhatsAppTela> createState() => _WhatsAppTelaState();
}

class _WhatsAppTelaState extends State<WhatsAppTela> {
  final _texto = TextEditingController();
  List<ContatoDemo>? _contatos;
  String? _telefone;
  List<MensagemWhatsApp> _mensagens = const [];
  RelogioDemo? _relogio;
  String? _aviso;
  String? _erro;
  bool _ocupado = false;

  SimuladorWhatsApp? get _sim => EstadoEscopo.ler(context).repositorio.simulador;
  String get _slug => EstadoEscopo.ler(context).barbearia!.slug;

  @override
  void initState() {
    super.initState();
    Future.microtask(_carregar);
  }

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  Future<void> _executar(Future<void> Function(SimuladorWhatsApp sim) acao) async {
    final sim = _sim;
    if (sim == null) return;
    setState(() => _ocupado = true);
    try {
      await acao(sim);
    } catch (e) {
      if (mounted) setState(() => _erro = motivoSimuladorIndisponivel(e));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _carregar() => _executar((sim) async {
        final estado = EstadoEscopo.ler(context);
        final contatos = await sim.contatos(_slug);
        // Começa pela conversa de quem está logado, se houver.
        String digitos(String? t) => (t ?? '').replaceAll(RegExp(r'\D'), '');
        final meu = digitos(estado.cliente?.usuario.telefone ?? estado.equipe?.usuario.telefone);
        // O servidor pode guardar o número com o código do país (55): compara pelo final.
        final proprio = contatos
            .where((c) => meu.length >= 10 && (digitos(c.telefone).endsWith(meu) || meu.endsWith(digitos(c.telefone))))
            .firstOrNull;
        final inicial = proprio?.telefone ?? (contatos.isEmpty ? null : contatos.first.telefone);
        final relogio = await sim.relogio();
        setState(() {
          _contatos = contatos;
          _telefone = inicial;
          _relogio = relogio;
        });
        await _atualizarConversa();
      });

  Future<void> _atualizarConversa() async {
    final sim = _sim;
    final tel = _telefone;
    if (sim == null || tel == null) return;
    final mensagens = await sim.conversa(_slug, tel);
    if (mounted) setState(() => _mensagens = mensagens);
  }

  Future<void> _responder(String texto) => _executar((sim) async {
        if (texto.trim().isEmpty || _telefone == null) return;
        await sim.responder(_slug, _telefone!, texto);
        _texto.clear();
        await _atualizarConversa();
      });

  Future<void> _avancar(int minutos) => _executar((sim) async {
        final r = await sim.avancar(minutos);
        setState(() => _relogio = r);
      });

  Future<void> _reiniciar() => _executar((sim) async {
        final r = await sim.reiniciarRelogio();
        setState(() => _relogio = r);
      });

  Future<void> _rodarRotinas() => _executar((sim) async {
        final r = await sim.executarRotinas();
        setState(() => _aviso =
            'Lembretes enviados: ${r.lembretesEnviados} · falhas: ${r.falhas} · horários liberados: ${r.liberados}');
        await _atualizarConversa();
      });

  @override
  Widget build(BuildContext context) {
    final estado = EstadoEscopo.of(context);
    final destaque = CoresMarca.de(context).destaque;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulador de WhatsApp'),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _ocupado ? null : () => _executar((_) => _atualizarConversa()),
          ),
        ],
      ),
      body: estado.offline || estado.repositorio.simulador == null
          ? const Vazio('O simulador precisa do servidor. No modo demonstração offline não há mensagens.',
              icone: Icons.cloud_off_rounded)
          : _erro != null && _contatos == null
              ? Vazio(_erro!, icone: Icons.chat_bubble_outline_rounded)
              : _contatos == null
                  ? const Center(child: CircularProgressIndicator())
                  : Column(children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          DropdownButtonFormField<String>(
                            key: const Key('whats-contato'),
                            initialValue: _telefone,
                            isExpanded: true,
                            decoration: const InputDecoration(labelText: 'Conversa com', prefixIcon: Icon(Icons.person_rounded)),
                            items: [
                              for (final c in _contatos!)
                                DropdownMenuItem(
                                  value: c.telefone,
                                  child: Text('${c.nome} · ${c.telefoneFormatado}', overflow: TextOverflow.ellipsis),
                                ),
                            ],
                            onChanged: (t) {
                              setState(() => _telefone = t);
                              _executar((_) => _atualizarConversa());
                            },
                          ),
                          const SizedBox(height: 10),
                          _CartaoRelogio(
                            relogio: _relogio,
                            ocupado: _ocupado,
                            aoAvancar: _avancar,
                            aoReiniciar: _reiniciar,
                            aoRodar: _rodarRotinas,
                          ),
                          if (_aviso != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(_aviso!, key: const Key('whats-aviso'), style: TextStyle(color: destaque)),
                            ),
                          if (_erro != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(_erro!, style: const TextStyle(color: Paleta.perigo)),
                            ),
                        ]),
                      ),
                      Expanded(
                        child: Container(
                          color: const Color(0xFF0B141A),
                          child: _mensagens.isEmpty
                              ? const Vazio('Nenhuma mensagem para este número.', icone: Icons.chat_bubble_outline_rounded)
                              : ListView(
                                  reverse: true,
                                  padding: const EdgeInsets.all(12),
                                  children: [for (final m in _mensagens.reversed) _Bolha(m)],
                                ),
                        ),
                      ),
                      SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                          child: Column(children: [
                            Row(children: [
                              Expanded(
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(42)),
                                  onPressed: _ocupado ? null : () => _responder('SIM'),
                                  child: const Text('Responder SIM'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(42)),
                                  onPressed: _ocupado ? null : () => _responder('NÃO'),
                                  child: const Text('Responder NÃO'),
                                ),
                              ),
                            ]),
                            const SizedBox(height: 8),
                            Row(children: [
                              Expanded(
                                child: TextField(
                                  key: const Key('whats-texto'),
                                  controller: _texto,
                                  decoration: const InputDecoration(hintText: 'Mensagem do cliente', isDense: true),
                                  onSubmitted: _responder,
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton.filled(
                                tooltip: 'Enviar',
                                style: IconButton.styleFrom(backgroundColor: _verdeWhats, foregroundColor: Colors.black),
                                onPressed: _ocupado ? null : () => _responder(_texto.text),
                                icon: const Icon(Icons.send_rounded),
                              ),
                            ]),
                          ]),
                        ),
                      ),
                    ]),
    );
  }
}

class _CartaoRelogio extends StatelessWidget {
  const _CartaoRelogio({
    required this.relogio,
    required this.ocupado,
    required this.aoAvancar,
    required this.aoReiniciar,
    required this.aoRodar,
  });

  final RelogioDemo? relogio;
  final bool ocupado;
  final ValueChanged<int> aoAvancar;
  final VoidCallback aoReiniciar;
  final VoidCallback aoRodar;

  @override
  Widget build(BuildContext context) {
    final r = relogio;
    final horas = r == null ? 0 : r.deslocamentoMinutos / 60;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(Icons.schedule_rounded, size: 18, color: Paleta.textoSecundario),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                r == null
                    ? 'Relógio do servidor'
                    : 'Relógio do servidor: ${dataCurta(lerDataHora(r.agora))} ${hora(lerDataHora(r.agora))}'
                        '${r.deslocamentoMinutos == 0 ? '' : ' (adiantado ${horas.toStringAsFixed(horas == horas.roundToDouble() ? 0 : 1)} h)'}',
                key: const Key('whats-relogio'),
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            ActionChip(label: const Text('+1 h'), onPressed: ocupado ? null : () => aoAvancar(60)),
            ActionChip(label: const Text('+22 h'), onPressed: ocupado ? null : () => aoAvancar(22 * 60)),
            ActionChip(label: const Text('Horário real'), onPressed: ocupado ? null : aoReiniciar),
            ActionChip(
              avatar: const Icon(Icons.play_arrow_rounded, size: 18),
              label: const Text('Rodar lembretes'),
              onPressed: ocupado ? null : aoRodar,
            ),
          ]),
        ]),
      ),
    );
  }
}

class _Bolha extends StatelessWidget {
  const _Bolha(this.m);

  final MensagemWhatsApp m;

  @override
  Widget build(BuildContext context) {
    final sistema = m.enviadaPeloSistema;
    final quando = lerDataHora(m.criadaEm);
    return Align(
      alignment: sistema ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
        decoration: BoxDecoration(
          color: sistema ? const Color(0xFF202C33) : const Color(0xFF005C4B),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Align(alignment: Alignment.centerLeft, child: Text(m.texto, style: const TextStyle(color: Colors.white))),
          const SizedBox(height: 2),
          Text('${dataCurta(quando)} ${hora(quando)}', style: const TextStyle(color: Colors.white54, fontSize: 11)),
        ]),
      ),
    );
  }
}
