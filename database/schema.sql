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
    amount         NUMERIC        NOT NULL CHECK (amount > 0),
    price          NUMERIC(19, 2) NOT NULL CHECK (price > 0)
);

-- STOCK
CREATE TABLE stock
(
    store_id   UUID
        REFERENCES store (store_id),

    product_id UUID
        REFERENCES product (product_id),

    balance    NUMERIC NOT NULL,

    PRIMARY KEY (store_id, product_id)
);

-- RESUPPLY
CREATE TABLE resupply
(
    resupply_id UUID
        PRIMARY KEY                               DEFAULT UUIDV7(),

    store_id    UUID
        REFERENCES store (store_id),

    product_id  UUID
        REFERENCES product (product_id),

    supplier_id UUID
        REFERENCES supplier (supplier_id),

    created_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    amount      NUMERIC                  NOT NULL CHECK (amount > 0)
);


-- Helpers
CREATE FUNCTION fn_get_supplier(supplier_name TEXT)
    RETURNS UUID
    LANGUAGE SQL
    STABLE
AS $$
    SELECT supplier_id FROM supplier WHERE name = supplier_name LIMIT 1;
$$;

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