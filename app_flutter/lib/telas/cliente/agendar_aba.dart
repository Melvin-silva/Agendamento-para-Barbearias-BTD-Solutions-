import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/telas/cliente/confirmar_tela.dart';
import 'package:btd_barbearia/util/formato.dart';
import 'package:btd_barbearia/widgets/componentes.dart';

/// Passo 1 de 2 — serviço, barbeiro, dia e horário livre, vindos do servidor (RF-01, RF-02).
class AgendarAba extends StatelessWidget {
  const AgendarAba({super.key, this.servicoInicial});

  final Servico? servicoInicial;

  @override
  Widget build(BuildContext context) {
    final estado = EstadoEscopo.of(context);
    final slug = estado.barbearia!.slug;
    final repo = estado.repositorio;
    return Carregar<(List<Servico>, List<Barbeiro>, String)>(
      buscar: () async => (await repo.servicos(slug), await repo.barbeiros(slug), await repo.agora()),
      construir: (context, dados, _) => _Escolha(
        servicos: dados.$1,
        barbeiros: dados.$2,
        hoje: dados.$3.substring(0, 10),
        servicoInicial: servicoInicial,
      ),
    );
  }
}

class _Escolha extends StatefulWidget {
  const _Escolha({required this.servicos, required this.barbeiros, required this.hoje, this.servicoInicial});

  final List<Servico> servicos;
  final List<Barbeiro> barbeiros;
  final String hoje;
  final Servico? servicoInicial;

  @override
  State<_Escolha> createState() => _EscolhaState();
}

class _EscolhaState extends State<_Escolha> {
  late Servico? _servico =
      widget.servicos.where((s) => s.id == widget.servicoInicial?.id).firstOrNull;
  Barbeiro? _barbeiro;
  int _dia = 0;
  String? _horario;
  int _versao = 0; // muda para recarregar os horários (ex.: depois de um conflito)

  late final List<String> _dias = [for (var i = 0; i < 7; i++) somarDias(widget.hoje, i)];

  void _alterar(VoidCallback mudanca) => setState(() {
        mudanca();
        _horario = null;
      });

  Future<void> _continuar() async {
    final recarregar = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ConfirmarTela(servico: _servico!, barbeiro: _barbeiro!, inicio: '${_dias[_dia]} $_horario'),
      ),
    );
    // Fluxo de exceção E2 do UC-02: o horário foi ocupado por outra pessoa.
    if (recarregar == true && mounted) {
      setState(() {
        _horario = null;
        _versao++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = EstadoEscopo.of(context);
    final destaque = CoresMarca.de(context).destaque;
    final pronto = _servico != null && _barbeiro != null;
    return Column(children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          children: [
            const IndicadorPasso(passo: 1, texto: 'Escolha seu horário'),
            const TituloSecao('Serviço'),
            for (final s in widget.servicos)
              _Opcao(
                chave: Key('servico-${s.id}'),
                selecionado: _servico?.id == s.id,
                aoTocar: () => _alterar(() => _servico = s),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.nome, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                      Text('${s.duracaoMinutos} min', style: const TextStyle(color: Paleta.textoSecundario)),
                    ]),
                  ),
                  Text(reais(s.precoCentavos), style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(width: 10),
                  Icon(
                    _servico?.id == s.id ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                    color: _servico?.id == s.id ? destaque : Paleta.borda,
                  ),
                ]),
              ),
            const TituloSecao('Barbeiro'),
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: widget.barbeiros.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (_, i) {
                  final b = widget.barbeiros[i];
                  final sel = _barbeiro?.id == b.id;
                  return InkWell(
                    key: Key('barbeiro-${b.id}'),
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _alterar(() => _barbeiro = b),
                    child: SizedBox(
                      width: 76,
                      child: Column(children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: sel ? destaque : Colors.transparent, width: 2),
                          ),
                          child: AvatarNome(b.nome, raio: 26, selecionado: sel),
                        ),
                        const SizedBox(height: 6),
                        Text(b.nome.split(' ').first,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: FontWeight.w600, color: sel ? destaque : Paleta.texto)),
                      ]),
                    ),
                  );
                },
              ),
            ),
            const TituloSecao('Dia'),
            SizedBox(
              height: 74,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _dias.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final d = lerData(_dias[i]);
                  final sel = _dia == i;
                  return InkWell(
                    key: Key('dia-$i'),
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _alterar(() => _dia = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 60,
                      decoration: BoxDecoration(
                        color: sel ? destaque : Paleta.cartao,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: sel ? destaque : Paleta.borda),
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(i == 0 ? 'Hoje' : diaSemana(d),
                            style: TextStyle(
                                fontSize: 12,
                                color: sel ? textoSobre(destaque) : Paleta.textoSecundario,
                                fontWeight: FontWeight.w600)),
                        Text(doisDigitos(d.day),
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: sel ? textoSobre(destaque) : Paleta.texto)),
                      ]),
                    ),
                  );
                },
              ),
            ),
            const TituloSecao('Horário'),
            if (!pronto)
              const Vazio('Escolha o serviço e o barbeiro para ver os horários livres.',
                  icone: Icons.touch_app_rounded)
            else
              Carregar<List<String>>(
                key: ValueKey('${_servico!.id}-${_barbeiro!.id}-$_dia-$_versao'),
                buscar: () => estado.repositorio.horariosLivres(estado.barbearia!.slug,
                    barbeiroId: _barbeiro!.id, servicoId: _servico!.id, data: _dias[_dia]),
                construir: (context, livres, _) => livres.isEmpty
                    ? const Vazio('Nenhum horário livre neste dia. Tente outro barbeiro ou outro dia.')
                    : Wrap(spacing: 8, runSpacing: 8, children: [
                        for (final h in livres)
                          ChoiceChip(
                            key: Key('hora-$h'),
                            showCheckmark: false,
                            label: SizedBox(width: 52, child: Text(h, textAlign: TextAlign.center)),
                            selected: _horario == h,
                            onSelected: (_) => setState(() => _horario = h),
                          ),
                      ]),
              ),
          ],
        ),
      ),
      Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: const BoxDecoration(
          color: Paleta.fundo,
          border: Border(top: BorderSide(color: Paleta.borda)),
        ),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(_servico == null ? 'Nenhum serviço' : _servico!.nome,
                  overflow: TextOverflow.ellipsis, style: const TextStyle(color: Paleta.textoSecundario, fontSize: 13)),
              Text(_servico == null ? '—' : reais(_servico!.precoCentavos),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ]),
          ),
          SizedBox(
            width: 170,
            child: FilledButton(onPressed: _horario == null ? null : _continuar, child: const Text('Continuar')),
          ),
        ]),
      ),
    ]);
  }
}

/// Cartão selecionável (borda na cor de destaque quando escolhido).
class _Opcao extends StatelessWidget {
  const _Opcao({required this.chave, required this.selecionado, required this.aoTocar, required this.child});

  final Key chave;
  final bool selecionado;
  final VoidCallback aoTocar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final destaque = CoresMarca.de(context).destaque;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selecionado ? destaque.withValues(alpha: 0.1) : Paleta.cartao,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selecionado ? destaque : Paleta.borda, width: selecionado ? 1.5 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: chave,
          onTap: aoTocar,
          child: Padding(padding: const EdgeInsets.all(14), child: child),
        ),
      ),
    );
  }
}
