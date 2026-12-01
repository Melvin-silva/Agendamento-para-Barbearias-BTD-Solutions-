import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/rotas.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/telas/cliente/cliente_tela.dart';
import 'package:btd_barbearia/util/formato.dart';

class SucessoTela extends StatelessWidget {
  const SucessoTela({super.key, required this.agendamento});

  final AgendamentoCliente agendamento;

  void _abrir(BuildContext context, int aba) =>
      Navigator.pushNamedAndRemoveUntil(context, Rotas.cliente, (_) => false, arguments: aba);

  @override
  Widget build(BuildContext context) {
    final a = agendamento;
    final confirmado = a.status == StatusAgendamento.confirmado;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          children: [
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 500),
                curve: Curves.elasticOut,
                builder: (_, escala, filho) => Transform.scale(scale: escala, child: filho),
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Paleta.sucesso.withValues(alpha: 0.12),
                    border: Border.all(color: Paleta.sucesso.withValues(alpha: 0.5), width: 2),
                  ),
                  child: const Icon(Icons.check_rounded, color: Paleta.sucesso, size: 64),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Horário marcado!', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('${a.servico} com ${a.barbeiro}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            Text('${diaSemanaExtenso(a.inicio)}, ${dataCompleta(a.inicio)} às ${hora(a.inicio)}',
                textAlign: TextAlign.center, style: const TextStyle(color: Paleta.textoSecundario)),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                leading: Icon(confirmado ? Icons.verified_rounded : Icons.notifications_active_rounded,
                    color: CoresMarca.de(context).destaque),
                title: Text(confirmado ? 'Já está confirmado' : 'Lembrete pelo WhatsApp',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(confirmado
                    ? 'Faltam 2 horas ou menos: o horário já fica confirmado.'
                    : 'Você recebe um lembrete 24h antes. Responda SIM para confirmar. '
                        'Sem confirmação até 2h antes, o horário é liberado.'),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.event_note_rounded),
              label: const Text('Meus horários'),
              onPressed: () => _abrir(context, AbaCliente.horarios),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              icon: const Icon(Icons.home_rounded),
              label: const Text('Voltar ao início'),
              onPressed: () => _abrir(context, AbaCliente.inicio),
            ),
          ],
        ),
      ),
    );
  }
}
