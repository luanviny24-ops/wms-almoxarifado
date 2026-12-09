-- =========================================
-- WMS Almoxarifado - Funções
-- =========================================

-- FUNÇÃO DE TRANSFERÊNCIA (RF13 + RF14 + RN02 + RN04)
-- Transfere saldo de uma UC para outro endereço,
-- igual ao coletor: UC, destino, quantidade e matrícula.

CREATE OR REPLACE FUNCTION fn_transferir(
    p_uc_codigo VARCHAR,
    p_destino_codigo VARCHAR,
    p_quantidade INTEGER,
    p_matricula VARCHAR
)
RETURNS VARCHAR AS $$
DECLARE
    v_uc uc%ROWTYPE;
    v_destino_id INTEGER;
    v_usuario_id INTEGER;
    v_uc_destino_id INTEGER;
BEGIN
    -- 1) Procura a UC de origem
    SELECT * INTO v_uc FROM uc WHERE codigo = p_uc_codigo;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'UC % não encontrada', p_uc_codigo;
    END IF;

    -- 2) Procura o endereço de destino
    SELECT id INTO v_destino_id FROM endereco WHERE codigo = p_destino_codigo;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Endereço % não encontrado', p_destino_codigo;
    END IF;

    -- 3) Procura o usuário (RN02: precisa de responsável)
    SELECT id INTO v_usuario_id FROM usuario WHERE matricula = p_matricula;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Usuário % não encontrado', p_matricula;
    END IF;

    -- 4) Validações
    IF v_destino_id = v_uc.endereco_id THEN
        RAISE EXCEPTION 'Origem e destino são iguais';
    END IF;

    IF p_quantidade <= 0 THEN
        RAISE EXCEPTION 'Quantidade deve ser maior que zero';
    END IF;

    -- RN04: não pode transferir mais que o saldo
    IF p_quantidade > v_uc.quantidade THEN
        RAISE EXCEPTION 'Saldo insuficiente: UC % tem %, pediu %',
            p_uc_codigo, v_uc.quantidade, p_quantidade;
    END IF;

    -- 5) Tira o saldo da origem
    UPDATE uc SET quantidade = quantidade - p_quantidade
    WHERE id = v_uc.id;

    -- 6) Coloca no destino: soma numa UC que já existe ou cria uma nova
    SELECT id INTO v_uc_destino_id FROM uc
    WHERE produto_id = v_uc.produto_id
      AND endereco_id = v_destino_id
    LIMIT 1;

    IF v_uc_destino_id IS NULL THEN
        INSERT INTO uc (codigo, produto_id, endereco_id, quantidade)
        VALUES (
            'UC-' || LPAD((SELECT COALESCE(MAX(id), 0) + 1 FROM uc)::TEXT, 4, '0'),
            v_uc.produto_id, v_destino_id, p_quantidade
        );
    ELSE
        UPDATE uc SET quantidade = quantidade + p_quantidade
        WHERE id = v_uc_destino_id;
    END IF;

    -- 7) Registra no histórico (RF14)
    INSERT INTO movimentacao (tipo, uc_id, quantidade,
                              endereco_origem_id, endereco_destino_id, usuario_id)
    VALUES ('transferencia', v_uc.id, p_quantidade,
            v_uc.endereco_id, v_destino_id, v_usuario_id);

    RETURN 'Transferência OK: ' || p_quantidade || ' unidades de '
           || p_uc_codigo || ' para ' || p_destino_codigo;
END;
$$ LANGUAGE plpgsql;


-- =========================================
-- TESTES
-- =========================================

-- Teste 1: transfere 20 parafusos para a produção
-- Esperado: UC-0001 fica com 480 e cria UC-0004 com 20
SELECT fn_transferir('UC-0001', 'PROD-LINHA-01', 20, '1001');

-- Histórico de movimentações (RF14)
SELECT m.data, m.tipo, uc.codigo AS uc, m.quantidade,
       eo.codigo AS origem, ed.codigo AS destino,
       us.nome AS responsavel
FROM movimentacao m, uc, endereco eo, endereco ed, usuario us
WHERE m.uc_id = uc.id
  AND m.endereco_origem_id = eo.id
  AND m.endereco_destino_id = ed.id
  AND m.usuario_id = us.id
ORDER BY m.data DESC;

-- Teste 2: tenta transferir mais que o saldo
-- Esperado: ERRO "Saldo insuficiente" (RN04)
SELECT fn_transferir('UC-0001', 'PROD-LINHA-01', 1000, '1001');
