import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/telas/cliente/cliente_tela.dart';
import 'package:btd_barbearia/util/formato.dart';
import 'package:btd_barbearia/widgets/componentes.dart';

const _meses = ['JAN', 'FEV', 'MAR', 'ABR', 'MAI', 'JUN', 'JUL', 'AGO', 'SET', 'OUT', 'NOV', 'DEZ'];

/// Agendamentos do cliente, vindos do servidor, com cancelamento (RF-12).
class HorariosAba extends StatefulWidget {
  const HorariosAba({super.key});

  @override
  State<HorariosAba> createState() => _HorariosAbaState();
}

class _HorariosAbaState extends State<HorariosAba> {
  int _versao = 0;

  Future<void> _cancelar(AgendamentoCliente a) async {
    final estado = EstadoEscopo.ler(context);
    final mensageiro = ScaffoldMessenger.of(context);
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Cancelar agendamento?'),
        content: Text('${a.servico} em ${dataCurta(a.inicio)} às ${hora(a.inicio)}.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Não')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44), backgroundColor: Paleta.perigo),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Sim, cancelar'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;
    try {
      await estado.repositorio.cancelar(estado.cliente!.token, a.id);
      mensageiro.showSnackBar(const SnackBar(content: Text('Agendamento cancelado.')));
      if (mounted) setState(() => _versao++);
    } catch (e) {
      if (mounted) await avisarErro(context, e, sessao: TipoAcesso.cliente);
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = EstadoEscopo.of(context);
    final cliente = estado.cliente!;
    return Column(children: [
      CabecalhoAba(
        'Meus horários',
        acao: IconButton.filledTonal(
          tooltip: 'Novo agendamento',
          onPressed: () => ClienteTela.irPara(context, AbaCliente.agendar),
          icon: const Icon(Icons.add_rounded),
        ),
      ),
      Expanded(
        child: Carregar<(List<AgendamentoCliente>, String)>(
          key: ValueKey(_versao),
          buscar: () async => (
            await estado.repositorio.meusAgendamentos(cliente.token),
            await estado.repositorio.agora(),
          ),
          construir: (context, dados, recarregar) {
            final (lista, agoraTexto) = dados;
            final agora = lerDataHora(agoraTexto);
            bool futuro(AgendamentoCliente a) => a.status.ativo && a.inicio.isAfter(agora);
            final proximos = lista.where(futuro).toList()..sort((a, b) => a.inicio.compareTo(b.inicio));
            final historico = lista.where((a) => !futuro(a)).toList()..sort((a, b) => b.inicio.compareTo(a.inicio));
            return RefreshIndicator(
              onRefresh: recarregar,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  if (lista.isEmpty)
                    const Vazio('Você ainda não tem agendamentos.')
                  else ...[
                    const TituloSecao('Próximos'),
                    if (proximos.isEmpty) const Vazio('Nenhum horário marcado.'),
                    for (final a in proximos) _cartao(a, podeCancelar: true),
                    if (historico.isNotEmpty) ...[
                      const TituloSecao('Histórico'),
                      for (final a in historico) _cartao(a, podeCancelar: false),
                    ],
                  ],
                ],
              ),
            );
          },
        ),
      ),
    ]);
  }

  Widget _cartao(AgendamentoCliente a, {required bool podeCancelar}) {
    final destaque = CoresMarca.de(context).destaque;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 58,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: podeCancelar ? destaque.withValues(alpha: 0.14) : const Color(0xFF2A2A30),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(children: [
                Text(doisDigitos(a.inicio.day),
                    style: TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w800, color: podeCancelar ? destaque : Paleta.texto)),
                Text(_meses[a.inicio.month - 1],
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Paleta.textoSecundario)),
              ]),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(
                    child: Text('${dataCurta(a.inicio)} às ${hora(a.inicio)}',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  ),
                  Text(reais(a.precoCentavos), style: const TextStyle(fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 2),
                Text('${a.servico} com ${a.barbeiro}', style: const TextStyle(color: Paleta.textoSecundario)),
                const SizedBox(height: 8),
                SeloStatus(a.status),
              ]),
            ),
          ]),
          if (podeCancelar)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: Key('cancelar-${a.id}'),
                style: TextButton.styleFrom(foregroundColor: Paleta.perigo),
                icon: const Icon(Icons.close_rounded, size: 18),
                label: const Text('Cancelar'),
                onPressed: () => _cancelar(a),
              ),
            ),
        ]),
      ),
    );
  }
}
