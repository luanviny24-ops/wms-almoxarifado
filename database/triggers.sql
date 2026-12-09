-- =========================================
-- WMS Almoxarifado - Triggers
-- =========================================

-- TRIGGER DE RESSUPRIMENTO (RF07 + RN03)
-- Quando o saldo de um produto fica abaixo do mínimo,
-- cria um ressuprimento automaticamente (sem duplicar).

CREATE OR REPLACE FUNCTION fn_verifica_ressuprimento()
RETURNS TRIGGER AS $$
DECLARE
    v_saldo_total INTEGER;
    v_minimo INTEGER;
BEGIN
    -- soma o saldo de todas as UCs do produto
    SELECT SUM(quantidade) INTO v_saldo_total
    FROM uc
    WHERE produto_id = NEW.produto_id;

    -- pega o estoque mínimo do produto
    SELECT estoque_minimo INTO v_minimo
    FROM produto
    WHERE id = NEW.produto_id;

    -- se o saldo ficou abaixo do mínimo...
    IF v_saldo_total < v_minimo THEN
        -- ...e ainda não existe ressuprimento aberto (RN03)
        IF NOT EXISTS (
            SELECT 1 FROM ressuprimento
            WHERE produto_id = NEW.produto_id
              AND status <> 'recebido'
        ) THEN
            INSERT INTO ressuprimento (produto_id)
            VALUES (NEW.produto_id);
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verifica_ressuprimento
AFTER INSERT OR UPDATE OF quantidade ON uc
FOR EACH ROW
EXECUTE FUNCTION fn_verifica_ressuprimento();


-- =========================================
-- TESTES
-- =========================================

-- Teste 1: saldo da placa vai de 50 para 10 (mínimo 20)
-- Esperado: cria 1 ressuprimento
UPDATE uc SET quantidade = quantidade - 40 WHERE codigo = 'UC-0002';
SELECT * FROM ressuprimento;

-- Teste 2: saldo vai para 5 (continua abaixo)
-- Esperado: NÃO cria outro (RN03)
UPDATE uc SET quantidade = quantidade - 5 WHERE codigo = 'UC-0002';
SELECT * FROM ressuprimento;
