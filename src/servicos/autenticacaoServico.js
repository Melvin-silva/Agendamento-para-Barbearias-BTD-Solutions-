'use strict';

const crypto = require('node:crypto');
const { ErroNegocio, erros } = require('../erros');
const R = require('../dominio/regras');
const { validarNome } = require('../dominio/validacoes');
const { usuarioPublico } = require('../dominio/apresentacao');
const { normalizarTelefone } = require('../utils/telefone');
const { somarMinutos } = require('../utils/tempo');

const TIPOS = ['CLIENTE', 'FUNCIONARIO'];
const sha256 = (texto) => crypto.createHash('sha256').update(texto).digest('hex');

function validarTipo(tipo) {
  if (!TIPOS.includes(tipo)) throw erros.validacao('Tipo de acesso inválido.');
}

/**
 * RF-08: login por telefone + código de uso único, sem CPF (RD-01).
 * RNF-03 / RNF-05: código válido por 5 minutos, guardado só como hash, com limite de tentativas.
 */
class AutenticacaoServico {
  constructor({ repos, whatsapp, relogio, modoDemonstracao = false }) {
    this.repos = repos;
    this.whatsapp = whatsapp;
    this.relogio = relogio;
    this.modoDemonstracao = modoDemonstracao;
  }

  solicitarCodigo({ barbearia, telefone, tipo }) {
    validarTipo(tipo);
    const numero = normalizarTelefone(telefone);
    if (!numero) throw erros.validacao('Informe um celular válido com DDD.');
    const agora = this.relogio.agora();

    if (this.repos.codigos.contarDesde(barbearia.id, numero, somarMinutos(agora, -60)) >= R.MAX_CODIGOS_POR_HORA) {
      throw new ErroNegocio(429, 'MUITAS_SOLICITACOES', 'Muitos códigos pedidos para este número. Tente de novo em uma hora.');
    }

    const resposta = { mensagem: 'Se o número for da equipe, o código chegará pelo WhatsApp.' };
    if (tipo === 'CLIENTE') {
      resposta.mensagem = 'Enviamos um código pelo WhatsApp.';
      resposta.clienteNovo = !this.repos.clientes.buscarPorTelefone(barbearia.id, numero);
    } else if (!this.repos.funcionarios.buscarAtivoPorTelefone(barbearia.id, numero)) {
      return resposta; // não revela quais telefones são da equipe
    }

    const codigo = String(crypto.randomInt(0, 1_000_000)).padStart(6, '0');
    const sal = crypto.randomBytes(8).toString('hex');
    this.repos.codigos.invalidarAnteriores(barbearia.id, numero, agora);
    this.repos.codigos.inserir({
      barbeariaId: barbearia.id,
      telefone: numero,
      tipo,
      codigoHash: `${sal}:${sha256(sal + codigo)}`,
      expiraEm: somarMinutos(agora, R.VALIDADE_CODIGO_MIN),
      criadoEm: agora,
    });

    try {
      this.whatsapp.enviar(barbearia.id, numero,
        `${barbearia.nome}: seu código de acesso é ${codigo}. Ele vale por ${R.VALIDADE_CODIGO_MIN} minutos. Não compartilhe.`);
    } catch {
      throw new ErroNegocio(503, 'WHATSAPP_INDISPONIVEL', 'Não foi possível enviar o código agora. Tente de novo em instantes.');
    }

    if (this.modoDemonstracao) resposta.codigoDemonstracao = codigo;
    return resposta;
  }

  verificarCodigo({ barbearia, telefone, codigo, tipo, nome }) {
    validarTipo(tipo);
    const numero = normalizarTelefone(telefone);
    if (!numero || typeof codigo !== 'string' || !/^\d{6}$/.test(codigo)) {
      throw erros.validacao('Informe o celular e o código de 6 dígitos.');
    }
    const agora = this.relogio.agora();
    const registro = this.repos.codigos.buscarVigente(barbearia.id, numero, tipo);

    if (!registro || registro.expiraEm <= agora) {
      throw new ErroNegocio(401, 'CODIGO_EXPIRADO', 'Código expirado ou inexistente. Peça um novo código.');
    }
    if (registro.tentativas >= R.MAX_TENTATIVAS_CODIGO) {
      throw new ErroNegocio(429, 'CODIGO_BLOQUEADO', 'Muitas tentativas erradas. Peça um novo código.');
    }
    const [sal, esperado] = registro.codigoHash.split(':');
    const confere = crypto.timingSafeEqual(Buffer.from(sha256(sal + codigo), 'hex'), Buffer.from(esperado, 'hex'));
    if (!confere) {
      this.repos.codigos.registrarTentativa(registro.id);
      throw new ErroNegocio(401, 'CODIGO_INVALIDO', 'Código incorreto. Confira e tente de novo.');
    }

    let usuario;
    if (tipo === 'CLIENTE') {
      usuario = this.repos.clientes.buscarPorTelefone(barbearia.id, numero);
      if (!usuario) {
        // Primeiro acesso: o código só é consumido depois que o nome for informado.
        usuario = this.repos.clientes.inserir({
          barbeariaId: barbearia.id, nome: validarNome(nome), telefone: numero, criadoEm: agora,
        });
      }
    } else {
      usuario = this.repos.funcionarios.buscarAtivoPorTelefone(barbearia.id, numero);
      if (!usuario) throw new ErroNegocio(401, 'CODIGO_INVALIDO', 'Código incorreto. Confira e tente de novo.');
    }

    this.repos.codigos.marcarUsado(registro.id, agora);
    const token = crypto.randomBytes(32).toString('hex');
    const duracao = tipo === 'CLIENTE' ? R.DURACAO_SESSAO_CLIENTE_MIN : R.DURACAO_SESSAO_FUNCIONARIO_MIN;
    this.repos.sessoes.inserir({
      tokenHash: sha256(token), barbeariaId: barbearia.id, tipo, usuarioId: usuario.id, expiraEm: somarMinutos(agora, duracao),
    });
    return { token, usuario: usuarioPublico(tipo, usuario) };
  }

  /** Devolve a sessão válida do token, ou null. */
  obterSessao(token) {
    if (typeof token !== 'string' || !/^[a-f0-9]{64}$/.test(token)) return null;
    const sessao = this.repos.sessoes.buscar(sha256(token));
    if (!sessao || sessao.expiraEm <= this.relogio.agora()) return null;

    if (sessao.tipo === 'CLIENTE') {
      const cliente = this.repos.clientes.buscarPorId(sessao.barbeariaId, sessao.usuarioId);
      return cliente ? { ...sessao, perfil: 'CLIENTE', usuario: cliente } : null;
    }
    const funcionario = this.repos.funcionarios.buscarPorId(sessao.barbeariaId, sessao.usuarioId);
    return funcionario && funcionario.ativo ? { ...sessao, perfil: funcionario.perfil, usuario: funcionario } : null;
  }

  encerrarSessao(token) {
    if (typeof token === 'string') this.repos.sessoes.remover(sha256(token));
  }
}

module.exports = { AutenticacaoServico };
