import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/dados/repositorio.dart';
import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/telas/cliente/sucesso_tela.dart';
import 'package:btd_barbearia/util/formato.dart';
import 'package:btd_barbearia/widgets/componentes.dart';

/// Passo 2 de 2 — revisar e confirmar. A confirmação grava no servidor.
class ConfirmarTela extends StatefulWidget {
  const ConfirmarTela({super.key, required this.servico, required this.barbeiro, required this.inicio});

  final Servico servico;
  final Barbeiro barbeiro;

  /// 'AAAA-MM-DD HH:MM'
  final String inicio;

  @override
  State<ConfirmarTela> createState() => _ConfirmarTelaState();
}

class _ConfirmarTelaState extends State<ConfirmarTela> {
  bool _enviando = false;

  Future<void> _confirmar() async {
    final estado = EstadoEscopo.ler(context);
    final navegador = Navigator.of(context);
    final mensageiro = ScaffoldMessenger.of(context);
    setState(() => _enviando = true);
    try {
      final agendamento = await estado.repositorio.agendar(
        estado.cliente!.token,
        barbeiroId: widget.barbeiro.id,
        servicoId: widget.servico.id,
        inicio: widget.inicio,
      );
      navegador.pushReplacement(MaterialPageRoute(builder: (_) => SucessoTela(agendamento: agendamento)));
    } on ErroApi catch (e) {
      if (e.codigo == 'HORARIO_OCUPADO') {
        // Fluxo de exceção E2 do UC-02: alguém reservou antes; volta com a lista atualizada.
        mensageiro.showSnackBar(SnackBar(content: Text(e.mensagem)));
        navegador.pop(true);
        return;
      }
      if (mounted) {
        setState(() => _enviando = false);
        await avisarErro(context, e, sessao: TipoAcesso.cliente);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final inicio = lerDataHora(widget.inicio);
    final destaque = CoresMarca.de(context).destaque;
    final linhas = [
      (Icons.content_cut_rounded, 'Serviço', widget.servico.nome),
      (Icons.person_rounded, 'Barbeiro', widget.barbeiro.nome),
      (Icons.calendar_today_rounded, 'Dia', '${dataCompleta(inicio)} · ${diaSemanaExtenso(inicio)}'),
      (Icons.schedule_rounded, 'Horário', '${hora(inicio)} (${widget.servico.duracaoMinutos} min)'),
    ];
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          const IndicadorPasso(passo: 2, texto: 'Confirme seu agendamento'),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(children: [
                for (final (icone, rotulo, valor) in linhas)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      IconeRedondo(icone, tamanho: 38),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(rotulo, style: const TextStyle(color: Paleta.textoSecundario, fontSize: 12.5)),
                          Text(valor, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                        ]),
                      ),
                    ]),
                  ),
                const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider()),
                Row(children: [
                  const Expanded(child: Text('Valor', style: TextStyle(fontSize: 16))),
                  Text(reais(widget.servico.precoCentavos),
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: destaque)),
                ]),
              ]),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.chat_rounded, color: Paleta.sucesso),
              title: Text('Lembrete pelo WhatsApp', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('24h antes você recebe um lembrete. Responda SIM para confirmar.'),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _enviando ? null : _confirmar,
            child: _enviando
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Confirmar agendamento'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(onPressed: _enviando ? null : () => Navigator.pop(context), child: const Text('Voltar')),
        ],
      ),
    );
  }
}
