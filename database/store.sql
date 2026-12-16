-- STOCK
CREATE TABLE stock
(
    store_id   INT
        REFERENCES store (store_id),
    product_id INT
        REFERENCES product (product_id),
    balance    NUMERIC NOT NULL DEFAULT 0 CHECK (balance >= 0),

    PRIMARY KEY (store_id, product_id)
);

CREATE OR REPLACE FUNCTION fn_create_sale(
    p_customer_id INT,
    p_items JSONB
)
    RETURNS UUID
    LANGUAGE PLPGSQL
AS
$$
DECLARE
    v_sale_id UUID;
BEGIN
    -- Create sale header.
    INSERT INTO sale (customer_id)
    VALUES (p_customer_id)
    RETURNING sale_id INTO v_sale_id;

    -- Insert sale details.
    INSERT INTO sale_detail (sale_id, product_id, amount)
    SELECT v_sale_id,
           (item ->> 'product_id')::INT,
           (item ->> 'amount')::NUMERIC
    FROM jsonb_array_elements(p_items) AS item;

    RETURN v_sale_id;
END;
$$;

CREATE FUNCTION fn_sale_item(
    p_sku TEXT,
    p_amount NUMERIC
)
    RETURNS JSONB
    LANGUAGE SQL
    STABLE
AS
$$
SELECT jsonb_build_object(
               'product_id', fn_get_product(p_sku),
               'amount', p_amount
       );
$$;

CREATE OR REPLACE FUNCTION fn_update_stock_balance()
    RETURNS TRIGGER
    LANGUAGE PLPGSQL
AS
$$
DECLARE
    v_store_id   INT;
    v_multiplier NUMERIC;
BEGIN
    v_multiplier := CASE TG_TABLE_NAME
                        WHEN 'resupply' THEN 1
                        WHEN 'sale_detail' THEN -1
        END;

    -- Resolve store.
    IF TG_TABLE_NAME = 'sale_detail' THEN
        SELECT store_id
        INTO STRICT v_store_id
        FROM sale
        WHERE sale_id = COALESCE(NEW.sale_id, OLD.sale_id);
    ELSE
        v_store_id := COALESCE(NEW.store_id, OLD.store_id);
    END IF;

    -- Reverse old movement.
    IF TG_OP IN ('UPDATE', 'DELETE') THEN
        INSERT INTO stock (store_id, product_id, balance)
        VALUES (v_store_id,
                OLD.product_id,
                -OLD.amount * v_multiplier)
        ON CONFLICT (store_id, product_id)
            DO UPDATE SET balance = stock.balance - OLD.amount * v_multiplier;
    END IF;

    -- Apply new movement.
    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        IF v_multiplier = -1 THEN

            UPDATE stock
            SET balance = balance - NEW.amount
            WHERE store_id = v_store_id
              AND product_id = NEW.product_id
              AND balance >= NEW.amount;

            IF NOT FOUND THEN
                RAISE EXCEPTION
                    'Insufficient stock for product % at store %',
                    NEW.product_id,
                    v_store_id;
            END IF;

        ELSE

            INSERT INTO stock (store_id, product_id, balance)
            VALUES (v_store_id,
                    NEW.product_id,
                    NEW.amount)
            ON CONFLICT (store_id, product_id)
                DO UPDATE SET balance = stock.balance + EXCLUDED.balance;

        END IF;
    END IF;

    RETURN CASE
               WHEN TG_OP = 'DELETE' THEN OLD
               ELSE NEW
        END;
END;
$$;


CREATE TRIGGER tg_update_stock_balance_resupply
    AFTER INSERT OR UPDATE OR DELETE
    ON resupply
    FOR EACH ROW
EXECUTE FUNCTION fn_update_stock_balance();

CREATE TRIGGER tg_update_stock_balance_sale
    AFTER INSERT OR UPDATE OR DELETE
    ON sale_detail
    FOR EACH ROW
EXECUTE FUNCTION fn_update_stock_balance();

-- Fragmentación horizontal Implicita (cada sucursal solo tiene sus movimientos, el filtrado es redundante)
CREATE PUBLICATION pub_movements FOR TABLE sale, sale_detail, resupply;