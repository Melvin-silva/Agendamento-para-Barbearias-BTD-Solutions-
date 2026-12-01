'use strict';

const { erros } = require('../erros');
const R = require('../dominio/regras');
const { ehCorHex, contraste } = require('../utils/cores');

/** Aceita só https:// ou caminho local (/img/...). Bloqueia javascript:, data: etc. (RNF-05) */
function validarLogo(logoUrl) {
  if (logoUrl == null || logoUrl === '') return null;
  if (typeof logoUrl !== 'string' || logoUrl.length > 500) throw erros.validacao('Endereço do logo inválido.');
  if (/^\/[\w\-./]+$/.test(logoUrl) && !logoUrl.includes('..')) return logoUrl;
  let url;
  try { url = new URL(logoUrl); } catch { throw erros.validacao('Endereço do logo inválido.'); }
  if (url.protocol !== 'https:') throw erros.validacao('O logo precisa ser um endereço https://.');
  return url.href;
}

/** RF-07: identidade visual da barbearia nas telas do cliente. */
class BarbeariaServico {
  constructor({ repos }) {
    this.repos = repos;
  }

  listar() {
    return this.repos.barbearias.listar().map(({ nome, slug }) => ({ nome, slug }));
  }

  obterPorSlug(slug) {
    const barbearia = typeof slug === 'string' && this.repos.barbearias.buscarPorSlug(slug);
    if (!barbearia) throw erros.naoEncontrado('Barbearia não encontrada.');
    return barbearia;
  }

  obterPorId(id) {
    const barbearia = this.repos.barbearias.buscarPorId(id);
    if (!barbearia) throw erros.naoEncontrado('Barbearia não encontrada.');
    return barbearia;
  }

  configurarVisual({ barbeariaId, logoUrl, corPrimaria, corSecundaria }) {
    if (!ehCorHex(corPrimaria) || !ehCorHex(corSecundaria)) {
      throw erros.validacao('As cores devem estar no formato #RRGGBB.');
    }
    // RN-16: o texto branco sobre a cor primária precisa ser legível (WCAG AA).
    if (contraste(corPrimaria, '#ffffff') < R.CONTRASTE_MINIMO) {
      throw erros.regra('CONTRASTE_INSUFICIENTE',
        'A cor primária é clara demais: o texto branco ficaria ilegível. Escolha um tom mais escuro.');
    }
    return this.repos.barbearias.atualizarVisual(barbeariaId, {
      logoUrl: validarLogo(logoUrl),
      corPrimaria: corPrimaria.toLowerCase(),
      corSecundaria: corSecundaria.toLowerCase(),
    });
  }
}

module.exports = { BarbeariaServico };
