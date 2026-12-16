-- DROP SCHEMA IF EXISTS paco_store CASCADE;
-- CREATE SCHEMA paco_store;

DROP SCHEMA public CASCADE;
CREATE SCHEMA public;

GRANT ALL ON SCHEMA public TO public;

-- SUPPLIER
CREATE TABLE supplier
(
    supplier_id  UUID PRIMARY KEY DEFAULT UUIDV4(),
    name         TEXT NOT NULL,
    phone_number TEXT NOT NULL,
    email        TEXT NOT NULL
);

-- CUSTOMER
CREATE TABLE customer
(
    customer_id  UUID PRIMARY KEY DEFAULT UUIDV4(),
    name         TEXT NOT NULL,
    phone_number TEXT NOT NULL,
    rfc          TEXT NOT NULL
);

-- STORE
CREATE TABLE store
(
    store_id     UUID PRIMARY KEY DEFAULT UUIDV4(),
    name         TEXT NOT NULL,
    address      TEXT NOT NULL,
    phone_number TEXT NOT NULL,
    email        TEXT NOT NULL
);

-- PRODUCT
CREATE TABLE product
(
    product_id  UUID PRIMARY KEY DEFAULT UUIDV4(),
    sku         TEXT UNIQUE    NOT NULL,
    name        TEXT           NOT NULL,
    supplier_id UUID REFERENCES supplier (supplier_id),
    price       NUMERIC(19, 2) NOT NULL CHECK (price > 0)
);

-- SALE
CREATE TABLE sale
(
    sale_id     UUID
        CONSTRAINT sale_pk
            PRIMARY KEY                           DEFAULT UUIDV7(),

    customer_id UUID REFERENCES customer (customer_id),
    store_id    UUID REFERENCES store (store_id),

    created_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- SALE DETAIL
CREATE TABLE sale_detail
(
    sale_detail_id UUID PRIMARY KEY DEFAULT UUIDV7(),
    sale_id        UUID REFERENCES sale (sale_id),
    product_id     UUID REFERENCES product (product_id),
    amount         NUMERIC        NOT NULL CHECK (amount > 0)
);

-- RESUPPLY
CREATE TABLE resupply
(
    resupply_id UUID PRIMARY KEY                  DEFAULT UUIDV7(),
    store_id    UUID REFERENCES store (store_id),
    product_id  UUID REFERENCES product (product_id),
    supplier_id UUID REFERENCES supplier (supplier_id),
    created_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    amount      NUMERIC                  NOT NULL CHECK (amount > 0)
);


-- Triggers and stuff
CREATE FUNCTION fn_set_resupply_supplier()
    RETURNS TRIGGER
    LANGUAGE PLPGSQL
AS $$
BEGIN
    SELECT supplier_id
    INTO NEW.supplier_id
    FROM product
    WHERE product_id = NEW.product_id;

    IF NEW.supplier_id IS NULL THEN
        RAISE EXCEPTION 'Product % has no supplier assigned', NEW.product_id;
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER tg_set_resupply_supplier
    BEFORE INSERT OR UPDATE OF product_id
    ON resupply
    FOR EACH ROW
EXECUTE FUNCTION fn_set_resupply_supplier();


-- Helpers
CREATE FUNCTION fn_get_supplier(supplier_name TEXT)
    RETURNS UUID
    LANGUAGE SQL
    STABLE
AS
$$
SELECT supplier_id
FROM supplier
WHERE name = supplier_name
LIMIT 1;
$$;

CREATE FUNCTION fn_get_store(store_name TEXT)
    RETURNS UUID
    LANGUAGE SQL
    STABLE
AS
$$
SELECT store_id
FROM store
WHERE name = store_name
LIMIT 1;
$$;

CREATE FUNCTION fn_get_product(product_sku TEXT)
    RETURNS UUID
    LANGUAGE SQL
    STABLE
AS
$$
SELECT product_id
FROM product
WHERE sku = product_sku
LIMIT 1;
$$;

CREATE FUNCTION fn_get_customer(customer_name TEXT)
    RETURNS UUID
    LANGUAGE SQL
    STABLE
AS
$$
SELECT customer_id
FROM customer
WHERE name = customer_name
LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION fn_create_sale(
    p_customer_id UUID,
    p_items JSONB
)
    RETURNS UUID
    LANGUAGE PLPGSQL
AS $$
DECLARE
    v_sale_id UUID;
BEGIN
    -- Create sale header.
    INSERT INTO sale (customer_id)
    VALUES (p_customer_id)
    RETURNING sale_id INTO v_sale_id;

    -- Insert sale details.
    INSERT INTO sale_detail (sale_id, product_id, amount)
    SELECT
        v_sale_id,
        (item->>'product_id')::UUID,
        (item->>'amount')::NUMERIC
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
AS $$
SELECT jsonb_build_object(
               'product_id', fn_get_product(p_sku),
               'amount', p_amount
       );
$$;

-- STORE
INSERT INTO store (name, address, phone_number, email)
VALUES ('Tienda 1', 'Calle falsa #123', '6737320011', 'centro@empresa.com'),
       ('Tienda 2', 'Calle real #456', '673730022', 'principal@empresa.com');

-- SUPPLIERS
INSERT INTO supplier (name, phone_number, email)
VALUES ('TRUPER', '', 'contact@truper.com'),
       ('PRETUL', '', 'contact@pretul.com');

-- PRODUCTS
INSERT INTO product (sku, name, price, supplier_id)
VALUES ('MACH-18X', 'Machete doble filo 18"', 200, FN_GET_SUPPLIER('TRUPER')),
       ('TRU-001', 'Martillo de uña', 185.00, FN_GET_SUPPLIER('TRUPER')),
       ('TRU-002', 'Pinzas de presión', 145.00, FN_GET_SUPPLIER('TRUPER')),
       ('TRU-003', 'Desarmador plano', 65.00, FN_GET_SUPPLIER('TRUPER')),
       ('TRU-004', 'Desarmador Phillips', 70.00, FN_GET_SUPPLIER('TRUPER')),
       ('TRU-005', 'Cinta métrica 5m', 95.00, FN_GET_SUPPLIER('TRUPER')),
       ('TRU-006', 'Nivel de aluminio', 220.00, FN_GET_SUPPLIER('TRUPER')),
       ('TRU-007', 'Llave ajustable', 180.00, FN_GET_SUPPLIER('TRUPER')),
       ('TRU-008', 'Arco para segueta', 130.00, FN_GET_SUPPLIER('TRUPER')),

       ('PRE-001', 'Martillo de bola', 120.00, FN_GET_SUPPLIER('PRETUL')),
       ('PRE-002', 'Pinzas universales', 85.00, FN_GET_SUPPLIER('PRETUL')),
       ('PRE-003', 'Juego de desarmadores', 160.00, FN_GET_SUPPLIER('PRETUL')),
       ('PRE-004', 'Cinta métrica 3m', 55.00, FN_GET_SUPPLIER('PRETUL')),
       ('PRE-005', 'Llave española', 90.00, FN_GET_SUPPLIER('PRETUL')),
       ('PRE-006', 'Cutter metálico', 45.00, FN_GET_SUPPLIER('PRETUL')),
       ('PRE-007', 'Lima para metal', 75.00, FN_GET_SUPPLIER('PRETUL')),
       ('PRE-008', 'Segueta manual', 65.00, FN_GET_SUPPLIER('PRETUL'));

-- CUSTOMERS
INSERT INTO customer (name, phone_number, rfc)
VALUES ('PUBLICO EN GENERAL', '', 'XAXX010101000'),
       ('Juan Perez', '6681421996', '1234567890ashy'),
       ('Paco', '6731234567', 'PACO010101000');