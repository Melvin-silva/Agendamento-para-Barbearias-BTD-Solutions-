// Modelos com o mesmo formato das respostas da API do sistema (docs/09-api.md).

import 'package:btd_barbearia/util/formato.dart';

enum Perfil { cliente, dono, barbeiro, atendente }

Perfil perfilDaApi(String valor) => switch (valor) {
      'CLIENTE' => Perfil.cliente,
      'DONO' => Perfil.dono,
      'BARBEIRO' => Perfil.barbeiro,
      'ATENDENTE' => Perfil.atendente,
      _ => throw FormatException('Perfil desconhecido: $valor'),
    };

extension PerfilTexto on Perfil {
  String get nome => switch (this) {
        Perfil.cliente => 'Cliente',
        Perfil.dono => 'Dono',
        Perfil.barbeiro => 'Barbeiro',
        Perfil.atendente => 'Atendente',
      };
}

enum TipoAcesso { cliente, funcionario }

extension TipoAcessoApi on TipoAcesso {
  String get api => this == TipoAcesso.cliente ? 'CLIENTE' : 'FUNCIONARIO';
}

/// Ciclo de vida do agendamento (modelagem/05-estados-agendamento.puml).
enum StatusAgendamento {
  agendado,
  aguardandoConfirmacao,
  confirmado,
  concluido,
  faltou,
  liberado,
  cancelado,
}

const _statusApi = {
  'AGENDADO': StatusAgendamento.agendado,
  'AGUARDANDO_CONFIRMACAO': StatusAgendamento.aguardandoConfirmacao,
  'CONFIRMADO': StatusAgendamento.confirmado,
  'CONCLUIDO': StatusAgendamento.concluido,
  'FALTOU': StatusAgendamento.faltou,
  'LIBERADO': StatusAgendamento.liberado,
  'CANCELADO': StatusAgendamento.cancelado,
};

StatusAgendamento statusDaApi(String valor) =>
    _statusApi[valor] ?? (throw FormatException('Status desconhecido: $valor'));

extension StatusTexto on StatusAgendamento {
  String get texto => switch (this) {
        StatusAgendamento.agendado => 'Agendado',
        StatusAgendamento.aguardandoConfirmacao => 'Aguardando confirmação',
        StatusAgendamento.confirmado => 'Confirmado',
        StatusAgendamento.concluido => 'Concluído',
        StatusAgendamento.faltou => 'Faltou',
        StatusAgendamento.liberado => 'Liberado',
        StatusAgendamento.cancelado => 'Cancelado',
      };

  /// RN-01: estes status ocupam o horário do barbeiro.
  bool get ocupaHorario =>
      this == StatusAgendamento.agendado ||
      this == StatusAgendamento.aguardandoConfirmacao ||
      this == StatusAgendamento.confirmado ||
      this == StatusAgendamento.concluido;

  /// Ainda pode ser cancelado, concluído ou ter falta registrada.
  bool get ativo =>
      this == StatusAgendamento.agendado ||
      this == StatusAgendamento.aguardandoConfirmacao ||
      this == StatusAgendamento.confirmado;
}

int _int(Object? v) => (v as num).toInt();
double _double(Object? v) => (v as num).toDouble();

class BarbeariaResumo {
  const BarbeariaResumo({required this.nome, required this.slug});
  factory BarbeariaResumo.fromJson(Map<String, dynamic> j) =>
      BarbeariaResumo(nome: j['nome'] as String, slug: j['slug'] as String);

  final String nome;
  final String slug;
}

class Barbearia {
  const Barbearia({
    required this.nome,
    required this.slug,
    required this.corPrimaria,
    required this.corSecundaria,
    required this.abreAs,
    required this.fechaAs,
    this.logoUrl,
  });

  factory Barbearia.fromJson(Map<String, dynamic> j) => Barbearia(
        nome: j['nome'] as String,
        slug: j['slug'] as String,
        logoUrl: j['logoUrl'] as String?,
        corPrimaria: j['corPrimaria'] as String,
        corSecundaria: j['corSecundaria'] as String,
        abreAs: j['abreAs'] as String,
        fechaAs: j['fechaAs'] as String,
      );

  final String nome;
  final String slug;
  final String? logoUrl;
  final String corPrimaria;
  final String corSecundaria;
  final String abreAs;
  final String fechaAs;
}

class Servico {
  const Servico({required this.id, required this.nome, required this.precoCentavos, required this.duracaoMinutos});
  factory Servico.fromJson(Map<String, dynamic> j) => Servico(
        id: _int(j['id']),
        nome: j['nome'] as String,
        precoCentavos: _int(j['precoCentavos']),
        duracaoMinutos: _int(j['duracaoMinutos']),
      );

  final int id;
  final String nome;
  final int precoCentavos;
  final int duracaoMinutos;
}

class Barbeiro {
  const Barbeiro({required this.id, required this.nome});
  factory Barbeiro.fromJson(Map<String, dynamic> j) => Barbeiro(id: _int(j['id']), nome: j['nome'] as String);

  final int id;
  final String nome;
}

class Usuario {
  const Usuario({required this.id, required this.nome, required this.perfil, this.telefone});
  factory Usuario.fromJson(Map<String, dynamic> j) => Usuario(
        id: _int(j['id']),
        nome: j['nome'] as String,
        telefone: j['telefone'] as String?,
        perfil: perfilDaApi(j['perfil'] as String),
      );

  final int id;
  final String nome;
  final String? telefone;
  final Perfil perfil;

  String get primeiroNome => nome.split(' ').first;
}

class Sessao {
  const Sessao({required this.token, required this.usuario});
  final String token;
  final Usuario usuario;
}

class PedidoCodigo {
  const PedidoCodigo({required this.mensagem, this.clienteNovo = false, this.codigoDemonstracao});
  factory PedidoCodigo.fromJson(Map<String, dynamic> j) => PedidoCodigo(
        mensagem: j['mensagem'] as String,
        clienteNovo: j['clienteNovo'] as bool? ?? false,
        codigoDemonstracao: j['codigoDemonstracao'] as String?,
      );

  final String mensagem;
  final bool clienteNovo;

  /// Só vem preenchido quando o servidor está em modo demonstração.
  final String? codigoDemonstracao;
}

/// Agendamento visto pelo cliente.
class AgendamentoCliente {
  const AgendamentoCliente({
    required this.id,
    required this.inicio,
    required this.fim,
    required this.status,
    required this.servico,
    required this.precoCentavos,
    required this.barbeiro,
    required this.barbearia,
  });

  factory AgendamentoCliente.fromJson(Map<String, dynamic> j) => AgendamentoCliente(
        id: _int(j['id']),
        inicio: lerDataHora(j['inicio'] as String),
        fim: lerDataHora(j['fim'] as String),
        status: statusDaApi(j['status'] as String),
        servico: j['servico'] as String,
        precoCentavos: _int(j['precoCentavos']),
        barbeiro: j['barbeiro'] as String,
        barbearia: j['barbearia'] as String,
      );

  final int id;
  final DateTime inicio;
  final DateTime fim;
  final StatusAgendamento status;
  final String servico;
  final int precoCentavos;
  final String barbeiro;
  final String barbearia;
}

/// Agendamento visto pela equipe.
class AgendamentoEquipe {
  const AgendamentoEquipe({
    required this.id,
    required this.inicio,
    required this.fim,
    required this.status,
    required this.origem,
    required this.barbeiroId,
    required this.barbeiro,
    required this.clienteNome,
    required this.clienteTelefone,
    required this.servicoNome,
    required this.precoCentavos,
    this.valorCobradoCentavos,
    this.valorComissaoCentavos,
  });

  factory AgendamentoEquipe.fromJson(Map<String, dynamic> j) {
    final cliente = j['cliente'] as Map<String, dynamic>;
    final servico = j['servico'] as Map<String, dynamic>;
    final atendimento = j['atendimento'] as Map<String, dynamic>?;
    return AgendamentoEquipe(
      id: _int(j['id']),
      inicio: lerDataHora(j['inicio'] as String),
      fim: lerDataHora(j['fim'] as String),
      status: statusDaApi(j['status'] as String),
      origem: j['origem'] as String,
      barbeiroId: _int(j['barbeiroId']),
      barbeiro: j['barbeiro'] as String,
      clienteNome: cliente['nome'] as String,
      clienteTelefone: cliente['telefone'] as String,
      servicoNome: servico['nome'] as String,
      precoCentavos: _int(servico['precoCentavos']),
      valorCobradoCentavos: atendimento == null ? null : _int(atendimento['valorCobradoCentavos']),
      valorComissaoCentavos: atendimento == null ? null : _int(atendimento['valorComissaoCentavos']),
    );
  }

  final int id;
  final DateTime inicio;
  final DateTime fim;
  final StatusAgendamento status;
  final String origem;
  final int barbeiroId;
  final String barbeiro;
  final String clienteNome;
  final String clienteTelefone;
  final String servicoNome;
  final int precoCentavos;
  final int? valorCobradoCentavos;
  final int? valorComissaoCentavos;
}

class ItemFechamento {
  const ItemFechamento({
    required this.inicio,
    required this.cliente,
    required this.servico,
    required this.valorCobradoCentavos,
    required this.percentualComissao,
    required this.valorComissaoCentavos,
  });

  factory ItemFechamento.fromJson(Map<String, dynamic> j) => ItemFechamento(
        inicio: lerDataHora(j['inicio'] as String),
        cliente: j['cliente'] as String,
        servico: j['servico'] as String,
        valorCobradoCentavos: _int(j['valorCobradoCentavos']),
        percentualComissao: _double(j['percentualComissao']),
        valorComissaoCentavos: _int(j['valorComissaoCentavos']),
      );

  final DateTime inicio;
  final String cliente;
  final String servico;
  final int valorCobradoCentavos;
  final double percentualComissao;
  final int valorComissaoCentavos;
}

class LinhaFechamento {
  const LinhaFechamento({
    required this.barbeiro,
    required this.quantidade,
    required this.totalCobradoCentavos,
    required this.totalComissaoCentavos,
    required this.atendimentos,
  });

  factory LinhaFechamento.fromJson(Map<String, dynamic> j) => LinhaFechamento(
        barbeiro: j['barbeiro'] as String,
        quantidade: _int(j['quantidade']),
        totalCobradoCentavos: _int(j['totalCobradoCentavos']),
        totalComissaoCentavos: _int(j['totalComissaoCentavos']),
        atendimentos: [
          for (final a in j['atendimentos'] as List) ItemFechamento.fromJson(a as Map<String, dynamic>),
        ],
      );

  final String barbeiro;
  final int quantidade;
  final int totalCobradoCentavos;
  final int totalComissaoCentavos;
  final List<ItemFechamento> atendimentos;
}

/// RF-06: fechamento do dia.
class Fechamento {
  const Fechamento({
    required this.data,
    required this.barbeiros,
    required this.quantidade,
    required this.totalCobradoCentavos,
    required this.totalComissaoCentavos,
    required this.totalBarbeariaCentavos,
  });

  factory Fechamento.fromJson(Map<String, dynamic> j) {
    final t = j['totais'] as Map<String, dynamic>;
    return Fechamento(
      data: j['data'] as String,
      barbeiros: [for (final b in j['barbeiros'] as List) LinhaFechamento.fromJson(b as Map<String, dynamic>)],
      quantidade: _int(t['quantidade']),
      totalCobradoCentavos: _int(t['totalCobradoCentavos']),
      totalComissaoCentavos: _int(t['totalComissaoCentavos']),
      totalBarbeariaCentavos: _int(t['totalBarbeariaCentavos']),
    );
  }

  final String data;
  final List<LinhaFechamento> barbeiros;
  final int quantidade;
  final int totalCobradoCentavos;
  final int totalComissaoCentavos;
  final int totalBarbeariaCentavos;
}

class TaxaFaltas {
  const TaxaFaltas({required this.faltas, required this.comparecimentos, required this.percentual});
  factory TaxaFaltas.fromJson(Map<String, dynamic> j) => TaxaFaltas(
        faltas: _int(j['faltas']),
        comparecimentos: _int(j['comparecimentos']),
        percentual: _double(j['taxaFaltasPercentual']),
      );

  final int faltas;
  final int comparecimentos;
  final double percentual;
}

class FaltasCliente {
  const FaltasCliente({
    required this.nome,
    required this.telefone,
    required this.totalAgendamentos,
    required this.faltas,
    required this.atendimentosConcluidos,
    this.ultimaFalta,
  });

  factory FaltasCliente.fromJson(Map<String, dynamic> j) => FaltasCliente(
        nome: j['nome'] as String,
        telefone: j['telefone'] as String,
        totalAgendamentos: _int(j['totalAgendamentos']),
        faltas: _int(j['faltas']),
        atendimentosConcluidos: _int(j['atendimentosConcluidos']),
        ultimaFalta: j['ultimaFalta'] == null ? null : lerDataHora(j['ultimaFalta'] as String),
      );

  final String nome;
  final String telefone;
  final int totalAgendamentos;
  final int faltas;
  final int atendimentosConcluidos;
  final DateTime? ultimaFalta;
}

/// RF-10: histórico de faltas.
class HistoricoFaltas {
  const HistoricoFaltas({
    required this.geral,
    required this.horarioNobre,
    required this.metaPercentual,
    required this.clientes,
  });

  factory HistoricoFaltas.fromJson(Map<String, dynamic> j) {
    final ind = j['indicador'] as Map<String, dynamic>;
    return HistoricoFaltas(
      geral: TaxaFaltas.fromJson(ind['geral'] as Map<String, dynamic>),
      horarioNobre: TaxaFaltas.fromJson(ind['horarioNobre'] as Map<String, dynamic>),
      metaPercentual: _double(ind['metaPercentual']),
      clientes: [for (final c in j['clientes'] as List) FaltasCliente.fromJson(c as Map<String, dynamic>)],
    );
  }

  final TaxaFaltas geral;
  final TaxaFaltas horarioNobre;
  final double metaPercentual;
  final List<FaltasCliente> clientes;
}
