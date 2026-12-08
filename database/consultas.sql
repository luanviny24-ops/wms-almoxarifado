-- =========================================
-- PASSO 6: DADOS DE TESTE
-- ⚠️ JÁ EXECUTADO! Não rode de novo
-- (vai dar erro de código repetido)
-- =========================================

-- Usuários
INSERT INTO usuario (nome, matricula) VALUES
('Luan Vinicius', '1001'),
('Ana Souza', '1002');

-- Locais
INSERT INTO local (nome) VALUES
('Almoxarifado'),
('Produção');

-- Produtos
INSERT INTO produto (codigo, descricao, estoque_minimo) VALUES
('PRD-001', 'Parafuso M3', 100),
('PRD-002', 'Placa eletrônica', 20),
('PRD-003', 'Cabo de rede 2m', 50);

-- Endereços (local_id 1 = Almoxarifado, 2 = Produção)
INSERT INTO endereco (codigo, local_id) VALUES
('001-015-05', 1),
('001-015-06', 1),
('002-003-01', 1),
('PROD-LINHA-01', 2);

-- Motivos de ajuste
INSERT INTO motivo_ajuste (codigo, descricao) VALUES
('01', 'Perda'),
('02', 'Erro de lançamento'),
('03', 'Avaria');

-- UCs (saldo em cada endereço)
INSERT INTO uc (codigo, produto_id, endereco_id, quantidade) VALUES
('UC-0001', 1, 1, 500),
('UC-0002', 2, 2, 50),
('UC-0003', 3, 3, 30);


-- =========================================
-- PASSO 7: ONDE ESTÁ CADA PRODUTO (RF05)
-- =========================================
SELECT p.codigo AS produto,
       p.descricao,
       e.codigo AS endereco,
       l.nome AS local,
       u.codigo AS uc,
       u.quantidade AS saldo
FROM produto p, uc u, endereco e, local l
WHERE u.produto_id = p.id
  AND u.endereco_id = e.id
  AND e.local_id = l.id
ORDER BY p.codigo;


-- =========================================
-- PASSO 8: PRODUTOS ABAIXO DO MÍNIMO (RF07)
-- =========================================
SELECT p.codigo AS produto,
       p.descricao,
       p.estoque_minimo,
       SUM(u.quantidade) AS saldo_total
FROM produto p, uc u
WHERE u.produto_id = p.id
GROUP BY p.id, p.codigo, p.descricao, p.estoque_minimo
HAVING SUM(u.quantidade) < p.estoque_minimo;


-- =========================================
-- PASSO 9: TESTE DA REGRA RN01
-- (deve dar ERRO: saldo não pode ficar negativo)
-- =========================================
UPDATE uc
SET quantidade = quantidade - 600
WHERE codigo = 'UC-0001';
