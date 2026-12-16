-- STOCK
CREATE TABLE stock
(
    store_id   UUID
        REFERENCES store (store_id),
    product_id UUID
        REFERENCES product (product_id),
    balance    NUMERIC NOT NULL DEFAULT 0 CHECK (balance >= 0)
);


CREATE FUNCTION fn_update_stock_balance()
    RETURNS TRIGGER
    LANGUAGE PLPGSQL
AS
$$
DECLARE
    stock_multiplier NUMERIC;
BEGIN
    -- RESUPPLY increases stock.
    -- SALE_DETAIL decreases stock.
    stock_multiplier := CASE TG_TABLE_NAME
                            WHEN 'resupply' THEN 1
                            WHEN 'sale_detail' THEN -1
        END;

    IF TG_OP = 'INSERT' THEN

        INSERT INTO stock (store_id, product_id, balance)
        VALUES (NEW.store_id, NEW.product_id, NEW.amount * stock_multiplier)
        ON CONFLICT (store_id, product_id)
            DO UPDATE SET balance = stock.balance + EXCLUDED.balance;

        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN

        UPDATE stock
        SET balance = balance - (OLD.amount * stock_multiplier)
        WHERE store_id = OLD.store_id
          AND product_id = OLD.product_id;

        RETURN OLD;

    ELSIF TG_OP = 'UPDATE' THEN

        -- Reverse the old operation.
        UPDATE stock
        SET balance = balance - (OLD.amount * stock_multiplier)
        WHERE store_id = OLD.store_id
          AND product_id = OLD.product_id;

        -- Apply the new operation.
        INSERT INTO stock (store_id, product_id, balance)
        VALUES (NEW.store_id, NEW.product_id, NEW.amount * stock_multiplier)
        ON CONFLICT (store_id, product_id)
            DO UPDATE SET balance = stock.balance + EXCLUDED.balance;
        RETURN NEW;

    END IF;

    RETURN NULL;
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
