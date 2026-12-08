-- =========================================
-- WMS Almoxarifado - Criação das tabelas
-- Banco: PostgreSQL
-- =========================================

-- 1. Usuários (operadores)
CREATE TABLE usuario (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    matricula VARCHAR(20) NOT NULL UNIQUE
);

-- 2. Produtos
CREATE TABLE produto (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    descricao VARCHAR(150) NOT NULL,
    estoque_minimo INTEGER NOT NULL DEFAULT 0
);

-- 3. Locais (Almoxarifado, Produção)
CREATE TABLE local (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE
);

-- 4. Endereços (posições na prateleira)
CREATE TABLE endereco (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    local_id INTEGER NOT NULL REFERENCES local(id)
);

-- 5. UC (Unidade de Carga)
CREATE TABLE uc (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    produto_id INTEGER NOT NULL REFERENCES produto(id),
    endereco_id INTEGER NOT NULL REFERENCES endereco(id),
    quantidade INTEGER NOT NULL CHECK (quantidade >= 0)
);

-- 6. Motivos de ajuste
CREATE TABLE motivo_ajuste (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(5) NOT NULL UNIQUE,
    descricao VARCHAR(100) NOT NULL
);

-- 7. OD (Ordem de Depósito)
CREATE TABLE ordem_deposito (
    id SERIAL PRIMARY KEY,
    uc_id INTEGER NOT NULL REFERENCES uc(id),
    endereco_id INTEGER NOT NULL REFERENCES endereco(id),
    usuario_id INTEGER REFERENCES usuario(id),
    status VARCHAR(20) NOT NULL DEFAULT 'pendente'
        CHECK (status IN ('pendente', 'confirmada')),
    data TIMESTAMP NOT NULL DEFAULT NOW()
);

-- 8. OP (Ordem de Produção)
CREATE TABLE ordem_producao (
    id SERIAL PRIMARY KEY,
    numero VARCHAR(20) NOT NULL UNIQUE,
    status VARCHAR(20) NOT NULL DEFAULT 'aberta'
        CHECK (status IN ('aberta', 'em_separacao', 'concluida')),
    data TIMESTAMP NOT NULL DEFAULT NOW()
);

-- 9. Itens da OP
CREATE TABLE item_op (
    id SERIAL PRIMARY KEY,
    op_id INTEGER NOT NULL REFERENCES ordem_producao(id),
    produto_id INTEGER NOT NULL REFERENCES produto(id),
    qtd_pedida INTEGER NOT NULL CHECK (qtd_pedida > 0),
    qtd_separada INTEGER NOT NULL DEFAULT 0 CHECK (qtd_separada >= 0)
);

-- 10. Ressuprimento
CREATE TABLE ressuprimento (
    id SERIAL PRIMARY KEY,
    produto_id INTEGER NOT NULL REFERENCES produto(id),
    previsao_chegada DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'em_transito'
        CHECK (status IN ('em_transito', 'atrasado', 'recebido'))
);

-- 11. Inventário
CREATE TABLE inventario (
    id SERIAL PRIMARY KEY,
    endereco_id INTEGER NOT NULL REFERENCES endereco(id),
    produto_id INTEGER NOT NULL REFERENCES produto(id),
    qtd_sistema INTEGER NOT NULL,
    qtd_fisica INTEGER,
    usuario_id INTEGER REFERENCES usuario(id),
    status VARCHAR(20) NOT NULL DEFAULT 'pendente'
        CHECK (status IN ('pendente', 'concluido'))
);

-- 12. Movimentação (histórico)
CREATE TABLE movimentacao (
    id SERIAL PRIMARY KEY,
    tipo VARCHAR(20) NOT NULL
        CHECK (tipo IN ('entrada', 'transferencia', 'ajuste')),
    uc_id INTEGER NOT NULL REFERENCES uc(id),
    quantidade INTEGER NOT NULL,
    endereco_origem_id INTEGER REFERENCES endereco(id),
    endereco_destino_id INTEGER REFERENCES endereco(id),
    motivo_id INTEGER REFERENCES motivo_ajuste(id),
    usuario_id INTEGER NOT NULL REFERENCES usuario(id),
    data TIMESTAMP NOT NULL DEFAULT NOW()
);
