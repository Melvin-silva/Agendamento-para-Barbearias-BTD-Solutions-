'use strict';

/** Erro esperado pelas regras de negócio. Vira uma resposta HTTP com mensagem clara. */
class ErroNegocio extends Error {
  constructor(status, codigo, mensagem) {
    super(mensagem);
    this.name = 'ErroNegocio';
    this.status = status;
    this.codigo = codigo;
  }
}

const erros = {
  validacao: (mensagem) => new ErroNegocio(400, 'DADOS_INVALIDOS', mensagem),
  naoAutenticado: (mensagem = 'Faça login para continuar.') => new ErroNegocio(401, 'NAO_AUTENTICADO', mensagem),
  proibido: (mensagem = 'Você não tem permissão para esta ação.') => new ErroNegocio(403, 'SEM_PERMISSAO', mensagem),
  naoEncontrado: (mensagem = 'Registro não encontrado.') => new ErroNegocio(404, 'NAO_ENCONTRADO', mensagem),
  conflito: (codigo, mensagem) => new ErroNegocio(409, codigo, mensagem),
  regra: (codigo, mensagem) => new ErroNegocio(422, codigo, mensagem),
};

module.exports = { ErroNegocio, erros };
