import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/rotas.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/telas/cliente/cliente_tela.dart';
import 'package:btd_barbearia/util/formato.dart';
import 'package:btd_barbearia/widgets/componentes.dart';

typedef _DadosInicio = (List<AgendamentoCliente>, String, List<Servico>, List<Barbeiro>);

/// Início do cliente: próximo horário, atalhos, serviços com preço e a equipe.
class InicioAba extends StatelessWidget {
  const InicioAba({super.key});

  @override
  Widget build(BuildContext context) {
    final estado = EstadoEscopo.of(context);
    final cliente = estado.cliente!;
    final barbearia = estado.barbearia!;
    final repo = estado.repositorio;

    return Carregar<_DadosInicio>(
      buscar: () async => (
        await repo.meusAgendamentos(cliente.token),
        await repo.agora(),
        await repo.servicos(barbearia.slug),
        await repo.barbeiros(barbearia.slug),
      ),
      construir: (context, dados, recarregar) {
        final (agendamentos, agoraTexto, servicos, barbeiros) = dados;
        final agora = lerDataHora(agoraTexto);
        final proximos = agendamentos.where((a) => a.status.ativo && a.inicio.isAfter(agora)).toList()
          ..sort((a, b) => a.inicio.compareTo(b.inicio));

        return RefreshIndicator(
          onRefresh: recarregar,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(barbearia.nome, style: const TextStyle(color: Paleta.textoSecundario)),
                    const SizedBox(height: 2),
                    Text('Olá, ${cliente.usuario.primeiroNome}!', style: Theme.of(context).textTheme.headlineSmall),
                  ]),
                ),
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => ClienteTela.irPara(context, AbaCliente.perfil),
                  child: AvatarNome(cliente.usuario.nome),
                ),
              ]),
              const SizedBox(height: 20),
              _ProximoHorario(proximo: proximos.isEmpty ? null : proximos.first),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: _Atalho(
                    icone: Icons.add_circle_rounded,
                    texto: 'Agendar horário',
                    aoTocar: () => ClienteTela.irPara(context, AbaCliente.agendar),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Atalho(
                    icone: Icons.event_note_rounded,
                    texto: 'Meus horários',
                    aoTocar: () => ClienteTela.irPara(context, AbaCliente.horarios),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Atalho(
                    icone: Icons.auto_awesome_rounded,
                    texto: 'Por dentro do app',
                    aoTocar: () => Navigator.pushNamed(context, Rotas.porDentro),
                  ),
                ),
              ]),
              const TituloSecao('Serviços'),
              for (final s in servicos)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => ClienteTela.irPara(context, AbaCliente.agendar, servico: s),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(children: [
                        IconeRedondo(_iconeDoServico(s.nome)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(s.nome, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                            Text('${s.duracaoMinutos} min', style: const TextStyle(color: Paleta.textoSecundario)),
                          ]),
                        ),
                        Text(reais(s.precoCentavos),
                            style: TextStyle(fontWeight: FontWeight.w800, color: CoresMarca.de(context).destaque)),
                      ]),
                    ),
                  ),
                ),
              const TituloSecao('Nossa equipe'),
              SizedBox(
                height: 92,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: barbeiros.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 18),
                  itemBuilder: (_, i) => Column(children: [
                    AvatarNome(barbeiros[i].nome, raio: 28),
                    const SizedBox(height: 8),
                    Text(barbeiros[i].nome.split(' ').first, style: const TextStyle(fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.schedule_rounded),
                  title: const Text('Horário de funcionamento'),
                  subtitle: Text('Todos os dias, das ${barbearia.abreAs} às ${barbearia.fechaAs}'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

IconData _iconeDoServico(String nome) {
  final n = nome.toLowerCase();
  if (n.contains('barba') && n.contains('corte')) return Icons.face_retouching_natural_rounded;
  if (n.contains('barba')) return Icons.face_rounded;
  return Icons.content_cut_rounded;
}

class _ProximoHorario extends StatelessWidget {
  const _ProximoHorario({required this.proximo});

  final AgendamentoCliente? proximo;

  @override
  Widget build(BuildContext context) {
    final a = proximo;
    return CartaoMarca(
      child: a == null
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('PRÓXIMO HORÁRIO',
                  style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
              const SizedBox(height: 8),
              const Text('Nenhum horário marcado',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Escolha serviço, barbeiro e horário em poucos toques.', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => ClienteTela.irPara(context, AbaCliente.agendar),
                  child: const Text('Agendar agora'),
                ),
              ),
            ])
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Expanded(
                  child: Text('PRÓXIMO HORÁRIO',
                      style: TextStyle(
                          color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                ),
                SeloStatus(a.status),
              ]),
              const SizedBox(height: 10),
              Text('${diaSemanaExtenso(a.inicio)}, ${dataCurta(a.inicio)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 15)),
              Text(hora(a.inicio),
                  style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w800, height: 1.1)),
              const SizedBox(height: 6),
              Text('${a.servico} com ${a.barbeiro}', style: const TextStyle(color: Colors.white, fontSize: 15)),
              const SizedBox(height: 14),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white38),
                  minimumSize: const Size.fromHeight(46),
                ),
                onPressed: () => ClienteTela.irPara(context, AbaCliente.horarios),
                child: const Text('Ver meus horários'),
              ),
            ]),
    );
  }
}

class _Atalho extends StatelessWidget {
  const _Atalho({required this.icone, required this.texto, required this.aoTocar});

  final IconData icone;
  final String texto;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: Column(children: [
              IconeRedondo(icone),
              const SizedBox(height: 10),
              Text(texto,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            ]),
          ),
        ),
      );
}
