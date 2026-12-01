'use strict';

/**
 * Adaptador de WhatsApp. Nesta versão acadêmica as mensagens não saem de verdade:
 * ficam gravadas na tabela mensagem_whatsapp e aparecem no simulador de WhatsApp do app (rotas /api/demo/whatsapp).
 * Para usar a API oficial, basta outra classe com os mesmos métodos (RNF-13 / RES-03).
 *
 * Contrato do adaptador:
 *   enviar(barbeariaId, telefone, texto)          -> lança erro se o envio falhar
 *   registrarRecebida(barbeariaId, telefone, texto)
 */
class WhatsAppSimulado {
  constructor({ repos, relogio }) {
    this.repos = repos;
    this.relogio = relogio;
  }

  enviar(barbeariaId, telefone, texto) {
    this.repos.mensagens.inserir({ barbeariaId, telefone, direcao: 'ENVIADA', texto, criadoEm: this.relogio.agora() });
  }

  registrarRecebida(barbeariaId, telefone, texto) {
    this.repos.mensagens.inserir({ barbeariaId, telefone, direcao: 'RECEBIDA', texto, criadoEm: this.relogio.agora() });
  }

  conversa(barbeariaId, telefone) {
    return this.repos.mensagens.listarConversa(barbeariaId, telefone);
  }
}

module.exports = { WhatsAppSimulado };
