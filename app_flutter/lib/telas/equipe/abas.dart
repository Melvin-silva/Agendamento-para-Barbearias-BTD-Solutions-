// Abas do painel da equipe. Todas leem e gravam pelo Repositorio (servidor ou modo offline).

import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/dados/modelos.dart';
import 'package:btd_barbearia/dados/repositorio.dart';
import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/util/formato.dart';
import 'package:btd_barbearia/widgets/componentes.dart';

/// Dados comuns às abas, carregados uma vez ao abrir o painel.
class ContextoPainel {
  const ContextoPainel({
    required this.token,
    required this.perfil,
    required this.usuarioId,
    required this.hoje,
    required this.barbeiros,
    required this.servicos,
  });

  final String token;
  final Perfil perfil;
  final int usuarioId;

  /// 'AAAA-MM-DD' segundo o relógio do servidor.
  final String hoje;
  final List<Barbeiro> barbeiros;
  final List<Servico> servicos;
}

Future<bool> _confirmar(BuildContext context, String titulo, String texto) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(titulo),
        content: Text(texto),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Não')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sim')),
        ],
      ),
    ) ??
    false;

// ================================================================ Agenda (RF-09, RF-05, RF-13)
class AbaAgenda extends StatefulWidget {
  const AbaAgenda({super.key, required this.contexto});
  final ContextoPainel contexto;

  @override
  State<AbaAgenda> createState() => _AbaAgendaState();
}

class _AbaAgendaState extends State<AbaAgenda> {
  int _dia = 0;
  int? _filtro;
  int _versao = 0;

  ContextoPainel get c => widget.contexto;
  bool get _ehBarbeiro => c.perfil == Perfil.barbeiro;

  Future<void> _registrarAtendimento(AgendamentoEquipe a) async {
    final estado = EstadoEscopo.ler(context);
    final mensageiro = ScaffoldMessenger.of(context);
    final campo = TextEditingController(text: reais(a.precoCentavos).replaceAll(r'R$ ', ''));
    final valor = await showDialog<int>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text('Atendimento de ${a.clienteNome}'),
        content: TextField(
          key: const Key('campo-valor'),
          controller: campo,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Valor cobrado (R\$)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(d, lerReais(campo.text) ?? -1), child: const Text('Registrar')),
        ],
      ),
    );
    if (valor == null) return;
    if (valor < 0) {
      mensageiro.showSnackBar(const SnackBar(content: Text('Valor inválido.')));
      return;
    }
    try {
      await estado.repositorio.registrarAtendimento(c.token, a.id, valorCobradoCentavos: valor);
      mensageiro.showSnackBar(const SnackBar(content: Text('Atendimento registrado.')));
      if (mounted) setState(() => _versao++);
    } catch (e) {
      if (mounted) await avisarErro(context, e, sessao: TipoAcesso.funcionario);
    }
  }

  Future<void> _registrarFalta(AgendamentoEquipe a) async {
    final estado = EstadoEscopo.ler(context);
    final mensageiro = ScaffoldMessenger.of(context);
    if (!await _confirmar(context, 'Registrar falta?', '${a.clienteNome} às ${hora(a.inicio)}.')) return;
    try {
      await estado.repositorio.registrarFalta(c.token, a.id);
      mensageiro.showSnackBar(const SnackBar(content: Text('Falta registrada.')));
      if (mounted) setState(() => _versao++);
    } catch (e) {
      if (mounted) await avisarErro(context, e, sessao: TipoAcesso.funcionario);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = EstadoEscopo.ler(context).repositorio;
    final data = somarDias(c.hoje, _dia);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SeletorDia(selecionado: _dia, aoMudar: (d) => setState(() => _dia = d)),
          if (!_ehBarbeiro) ...[
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              ChoiceChip(label: const Text('Todos'), selected: _filtro == null, onSelected: (_) => setState(() => _filtro = null)),
              for (final b in c.barbeiros)
                ChoiceChip(
                  label: Text(b.nome.split(' ').first),
                  selected: _filtro == b.id,
                  onSelected: (_) => setState(() => _filtro = b.id),
                ),
            ]),
          ],
        ]),
      ),
      Expanded(
        child: Carregar<(List<AgendamentoEquipe>, DateTime)>(
          key: ValueKey('$data-$_filtro-$_versao'),
          buscar: () async => (
            await repo.agendaDoDia(c.token, data: data, barbeiroId: _ehBarbeiro ? null : _filtro),
            lerDataHora(await repo.agora()),
          ),
          construir: (context, dados, recarregar) {
            final (lista, agora) = dados;
            return RefreshIndicator(
              onRefresh: recarregar,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Agenda de ${dataCompleta(lerData(data))} (${diaSemanaExtenso(lerData(data))})',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  if (lista.isEmpty) const Vazio('Nenhum agendamento neste dia.'),
                  for (final a in lista) _cartao(a, agora),
                ],
              ),
            );
          },
        ),
      ),
    ]);
  }

  Widget _cartao(AgendamentoEquipe a, DateTime agora) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text('${hora(a.inicio)}–${hora(a.fim)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              SeloStatus(a.status),
            ]),
            const SizedBox(height: 4),
            Text(a.clienteNome, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(a.clienteTelefone, style: const TextStyle(color: Paleta.textoSecundario)),
            Text('${a.servicoNome}${_ehBarbeiro ? '' : ' com ${a.barbeiro}'}${a.origem == 'ENCAIXE' ? ' · encaixe' : ''}'),
            if (a.valorCobradoCentavos != null && c.perfil != Perfil.atendente)
              Text('Cobrado ${reais(a.valorCobradoCentavos!)} · comissão ${reais(a.valorComissaoCentavos!)}',
                  style: const TextStyle(color: Paleta.textoSecundario)),
            if (a.status.ativo && !a.inicio.isAfter(agora))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(spacing: 8, children: [
                  if (c.perfil != Perfil.atendente)
                    FilledButton.tonal(onPressed: () => _registrarAtendimento(a), child: const Text('Atendido')),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                    onPressed: () => _registrarFalta(a),
                    child: const Text('Faltou'),
                  ),
                ]),
              ),
          ]),
        ),
      );
}

// ============================================================================ Encaixe (RF-11)
class AbaEncaixe extends StatefulWidget {
  const AbaEncaixe({super.key, required this.contexto});
  final ContextoPainel contexto;

  @override
  State<AbaEncaixe> createState() => _AbaEncaixeState();
}

class _AbaEncaixeState extends State<AbaEncaixe> {
  final _telefone = TextEditingController();
  final _nome = TextEditingController();
  final _hora = TextEditingController();
  late int _barbeiroId = widget.contexto.barbeiros.first.id;
  late int _servicoId = widget.contexto.servicos.first.id;
  int _dia = 0;
  bool _enviando = false;
  String? _erro;

  @override
  void dispose() {
    _telefone.dispose();
    _nome.dispose();
    _hora.dispose();
    super.dispose();
  }

  Future<void> _encaixar() async {
    final estado = EstadoEscopo.ler(context);
    final mensageiro = ScaffoldMessenger.of(context);
    final horaDigitada = _hora.text.trim();
    if (!RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(horaDigitada)) {
      setState(() => _erro = 'Informe a hora no formato HH:MM (ex.: 14:10).');
      return;
    }
    setState(() {
      _enviando = true;
      _erro = null;
    });
    try {
      final a = await estado.repositorio.encaixar(
        widget.contexto.token,
        telefone: _telefone.text,
        nome: _nome.text,
        barbeiroId: _barbeiroId,
        servicoId: _servicoId,
        inicio: '${somarDias(widget.contexto.hoje, _dia)} $horaDigitada',
      );
      mensageiro.showSnackBar(SnackBar(
        content: Text('Encaixe feito: ${a.clienteNome} com ${a.barbeiro} em ${dataCurta(a.inicio)} às ${hora(a.inicio)}.'),
      ));
      _telefone.clear();
      _nome.clear();
      _hora.clear();
    } on ErroApi catch (e) {
      if (mounted) {
        if (e.naoAutenticado) {
          await avisarErro(context, e, sessao: TipoAcesso.funcionario);
        } else {
          setState(() => _erro = e.mensagem);
        }
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.contexto;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Para clientes que ligaram ou chegaram na porta. O horário já fica confirmado.'),
        const SizedBox(height: 16),
        TextField(
          key: const Key('encaixe-telefone'),
          controller: _telefone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Celular do cliente', prefixIcon: Icon(Icons.phone)),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('encaixe-nome'),
          controller: _nome,
          decoration: const InputDecoration(labelText: 'Nome (se for a primeira vez)', prefixIcon: Icon(Icons.person)),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          isExpanded: true,
          initialValue: _barbeiroId,
          decoration: const InputDecoration(labelText: 'Barbeiro'),
          items: [for (final b in c.barbeiros) DropdownMenuItem(value: b.id, child: Text(b.nome, overflow: TextOverflow.ellipsis))],
          onChanged: (v) => setState(() => _barbeiroId = v!),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          isExpanded: true,
          initialValue: _servicoId,
          decoration: const InputDecoration(labelText: 'Serviço'),
          items: [
            for (final s in c.servicos)
              DropdownMenuItem(value: s.id, child: Text('${s.nome} (${s.duracaoMinutos} min · ${reais(s.precoCentavos)})', overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (v) => setState(() => _servicoId = v!),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (var i = 0; i < 7; i++)
            ChoiceChip(
              label: Text(i == 0 ? 'Hoje' : '${diaSemana(lerData(somarDias(c.hoje, i)))} ${dataCurta(lerData(somarDias(c.hoje, i)))}'),
              selected: _dia == i,
              onSelected: (_) => setState(() => _dia = i),
            ),
        ]),
        const SizedBox(height: 12),
        TextField(
          key: const Key('encaixe-hora'),
          controller: _hora,
          keyboardType: TextInputType.datetime,
          decoration: const InputDecoration(labelText: 'Hora (HH:MM)', hintText: '14:10', prefixIcon: Icon(Icons.schedule)),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: _enviando ? null : _encaixar, child: const Text('Encaixar')),
        if (_erro != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(_erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
      ],
    );
  }
}

// ======================================================================== Fechamento (RF-06)
class AbaFechamento extends StatefulWidget {
  const AbaFechamento({super.key, required this.contexto});
  final ContextoPainel contexto;

  @override
  State<AbaFechamento> createState() => _AbaFechamentoState();
}

class _AbaFechamentoState extends State<AbaFechamento> {
  int _dia = 0;

  @override
  Widget build(BuildContext context) {
    final c = widget.contexto;
    final ehBarbeiro = c.perfil == Perfil.barbeiro;
    final data = somarDias(c.hoje, _dia);
    final repo = EstadoEscopo.ler(context).repositorio;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: SizedBox(
          width: double.infinity,
          child: SeletorDia(selecionado: _dia, aoMudar: (d) => setState(() => _dia = d), incluirAmanha: false),
        ),
      ),
      Expanded(
        child: Carregar<Fechamento>(
          key: ValueKey(data),
          buscar: () => repo.fechamento(c.token, data: data),
          construir: (context, f, recarregar) => RefreshIndicator(
            onRefresh: recarregar,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TituloSecao('Fechamento de ${dataCompleta(lerData(data))}'),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.6,
                  children: [
                    Indicador(icone: Icons.content_cut_rounded, rotulo: 'Atendimentos', valor: '${f.quantidade}'),
                    Indicador(icone: Icons.payments_rounded, rotulo: 'Total cobrado', valor: reais(f.totalCobradoCentavos)),
                    Indicador(icone: Icons.percent_rounded, rotulo: ehBarbeiro ? 'Sua comissão' : 'Comissões', valor: reais(f.totalComissaoCentavos)),
                    if (!ehBarbeiro) Indicador(icone: Icons.storefront_rounded, rotulo: 'Fica para a barbearia', valor: reais(f.totalBarbeariaCentavos)),
                  ],
                ),
                if (f.barbeiros.isEmpty) const Vazio('Nenhum atendimento concluído neste dia.'),
                for (final linha in f.barbeiros)
                  Card(
                    child: ExpansionTile(
                      initiallyExpanded: true,
                      title: Text(linha.barbeiro, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${linha.quantidade} atendimento(s) · ${reais(linha.totalCobradoCentavos)} · '
                          'comissão ${reais(linha.totalComissaoCentavos)}'),
                      children: [
                        for (final a in linha.atendimentos)
                          ListTile(
                            dense: true,
                            leading: Text(hora(a.inicio)),
                            title: Text('${a.cliente} · ${a.servico}'),
                            trailing: Text('${reais(a.valorCobradoCentavos)}\n${reais(a.valorComissaoCentavos)}',
                                textAlign: TextAlign.right),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ]);
  }
}

// ============================================================================ Faltas (RF-10)
class AbaFaltas extends StatelessWidget {
  const AbaFaltas({super.key, required this.contexto});
  final ContextoPainel contexto;

  @override
  Widget build(BuildContext context) {
    final repo = EstadoEscopo.ler(context).repositorio;
    return Carregar<HistoricoFaltas>(
      buscar: () => repo.historicoDeFaltas(contexto.token),
      construir: (context, h, recarregar) => RefreshIndicator(
        onRefresh: recarregar,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(children: [
              Expanded(child: Indicador(rotulo: 'Faltas (60 dias)', valor: percentual(h.geral.percentual))),
              Expanded(child: Indicador(rotulo: 'Sex 17h–20h e sáb', valor: percentual(h.horarioNobre.percentual))),
              Expanded(child: Indicador(rotulo: 'Meta', valor: 'até ${h.metaPercentual.toStringAsFixed(0)}%')),
            ]),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Só para consulta: nenhum cliente é bloqueado automaticamente (RN-12).',
                  style: TextStyle(color: Paleta.textoSecundario)),
            ),
            if (h.clientes.isEmpty) const Vazio('Ainda não há agendamentos.'),
            for (final cl in h.clientes)
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: (cl.faltas > 0 ? Paleta.perigo : Paleta.sucesso).withValues(alpha: 0.18),
                    foregroundColor: cl.faltas > 0 ? Paleta.perigo : Paleta.sucesso,
                    child: Text('${cl.faltas}'),
                  ),
                  title: Text(cl.nome),
                  subtitle: Text('${cl.telefone}\n${cl.faltas} falta(s) · ${cl.atendimentosConcluidos} atendimento(s) · '
                      '${cl.totalAgendamentos} agendamento(s)'
                      '${cl.ultimaFalta == null ? '' : ' · última falta em ${dataCurta(cl.ultimaFalta!)}'}'),
                  isThreeLine: true,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ======================================================================== Aparência (RF-07)
const _primarias = ['#1f2937', '#14532d', '#1e3a8a', '#7c2d12', '#581c87', '#9f1239'];
const _destaques = ['#c9a227', '#d97706', '#ca8a04', '#0ea5e9', '#16a34a', '#e11d48', '#f97316'];

class AbaAparencia extends StatefulWidget {
  const AbaAparencia({super.key, required this.contexto});
  final ContextoPainel contexto;

  @override
  State<AbaAparencia> createState() => _AbaAparenciaState();
}

class _AbaAparenciaState extends State<AbaAparencia> {
  late final Barbearia _atual = EstadoEscopo.ler(context).barbearia!;
  late String _primaria = _atual.corPrimaria;
  late String _destaque = _atual.corSecundaria;
  late final _logo = TextEditingController(text: _atual.logoUrl ?? '');
  bool _salvando = false;
  String? _erro;

  @override
  void dispose() {
    _logo.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    final estado = EstadoEscopo.ler(context);
    final mensageiro = ScaffoldMessenger.of(context);
    setState(() {
      _salvando = true;
      _erro = null;
    });
    try {
      final nova = await estado.repositorio.salvarAparencia(widget.contexto.token,
          logoUrl: _logo.text.trim(), corPrimaria: _primaria, corSecundaria: _destaque);
      estado.atualizarBarbearia(nova);
      mensageiro.showSnackBar(const SnackBar(content: Text('Aparência salva. Os clientes já veem as novas cores.')));
    } on ErroApi catch (e) {
      if (mounted) setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Widget _paleta(List<String> cores, String atual, ValueChanged<String> aoEscolher, String prefixoChave) => Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final cor in cores)
            Semantics(
              label: 'Cor $cor',
              button: true,
              selected: cor == atual,
              child: InkWell(
              key: Key('$prefixoChave-$cor'),
              onTap: () => aoEscolher(cor),
              customBorder: const CircleBorder(),
              child: CircleAvatar(
                radius: 22,
                backgroundColor: corDeHex(cor, Colors.grey),
                child: cor == atual ? const Icon(Icons.check, color: Colors.white) : null,
              ),
            ),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final primaria = corDeHex(_primaria, corPrimariaPadrao);
    final destaque = corDeHex(_destaque, corDestaquePadrao);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const TituloSecao('Cor principal'),
        _paleta(_primarias, _primaria, (c) => setState(() => _primaria = c), 'primaria'),
        const TituloSecao('Cor de destaque'),
        _paleta(_destaques, _destaque, (c) => setState(() => _destaque = c), 'destaque'),
        const SizedBox(height: 16),
        TextField(
          controller: _logo,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(labelText: 'Endereço do logo (https://…, opcional)', prefixIcon: Icon(Icons.image)),
        ),
        const TituloSecao('Prévia'),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: primaria, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            Expanded(
              child: Text(_atual.nome,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: destaque, borderRadius: BorderRadius.circular(999)),
              child: const Text('Horário', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: _salvando ? null : _salvar, child: const Text('Salvar aparência')),
        if (_erro != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(_erro!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
      ],
    );
  }
}
