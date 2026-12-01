import 'package:flutter/widgets.dart';

import 'package:btd_barbearia/estado.dart';

/// Nomes das rotas (navegação por nome).
abstract final class Rotas {
  static const abertura = '/';
  static const escolherBarbearia = '/barbearias';
  static const login = '/entrar';
  static const cliente = '/cliente';
  static const painel = '/equipe';
  static const porDentro = '/por-dentro';
  static const configuracoes = '/configuracoes';
  static const sobre = '/sobre';
  static const whatsapp = '/whatsapp';
}

/// Para onde ir depois de conectar ou trocar de barbearia:
/// escolher a barbearia → login → área do cliente ou painel da equipe.
String destinoInicial(AppEstado estado) {
  if (estado.barbearia == null) return Rotas.escolherBarbearia;
  if (estado.cliente != null) return Rotas.cliente;
  if (estado.equipe != null) return Rotas.painel;
  return Rotas.login;
}

/// Limpa a pilha de telas e abre o destino certo para o estado atual.
void irParaInicio(BuildContext context) {
  final estado = EstadoEscopo.ler(context);
  Navigator.of(context).pushNamedAndRemoveUntil(destinoInicial(estado), (_) => false);
}
