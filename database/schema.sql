-- DROP SCHEMA IF EXISTS paco_store CASCADE;
-- CREATE SCHEMA paco_store;

DROP SCHEMA public CASCADE;
CREATE SCHEMA public;

GRANT ALL ON SCHEMA public TO public;

-- SUPPLIER
CREATE TABLE supplier
(
    supplier_id  SERIAL PRIMARY KEY,
    name         TEXT NOT NULL,
    phone_number TEXT NOT NULL,
    email        TEXT NOT NULL
);

-- CUSTOMER
CREATE TABLE customer
(
    customer_id  SERIAL PRIMARY KEY,
    name         TEXT NOT NULL,
    phone_number TEXT NOT NULL,
    rfc          TEXT NOT NULL
);

-- STORE
CREATE TABLE store
(
    store_id     SERIAL PRIMARY KEY,
    name         TEXT NOT NULL,
    address      TEXT NOT NULL,
    phone_number TEXT NOT NULL,
    email        TEXT NOT NULL
);

-- PRODUCT
CREATE TABLE product
(
    product_id  SERIAL PRIMARY KEY,
    sku         TEXT UNIQUE    NOT NULL,
    name        TEXT           NOT NULL,
    supplier_id INT REFERENCES supplier (supplier_id),
    price       NUMERIC(19, 2) NOT NULL CHECK (price > 0)
);

-- Cashier
CREATE TABLE cashier
(
    cashier_id SERIAL PRIMARY KEY,
    store_id   INT REFERENCES store (store_id),
    name       TEXT NOT NULL,
    UNIQUE (cashier_id, store_id)
);

CREATE TABLE cashier_stuff
(
    cashier_id INT PRIMARY KEY REFERENCES cashier ON UPDATE CASCADE ON DELETE CASCADE,
    store_id   INT REFERENCES store (store_id), -- This is just for the assigment, it is broken af
    salary     NUMERIC(19, 2) CHECK ( salary >= 0 ),
    email      TEXT NOT NULL,

    FOREIGN KEY (cashier_id, store_id)
        REFERENCES cashier (cashier_id, store_id)
);

-- SALE
CREATE TABLE sale
(
    sale_id     UUID
        CONSTRAINT sale_pk
            PRIMARY KEY                                      DEFAULT UUIDV7(),

    customer_id INT REFERENCES customer (customer_id),
    store_id    INT REFERENCES store (store_id),
    cashier_id  INT REFERENCES cashier (cashier_id) NULL,

    created_at  TIMESTAMP WITH TIME ZONE            NOT NULL DEFAULT NOW()
);

-- SALE DETAIL
CREATE TABLE sale_detail
(
    sale_detail_id UUID PRIMARY KEY DEFAULT UUIDV7(),
    sale_id        UUID REFERENCES sale (sale_id),
    product_id     INT REFERENCES product (product_id),
    amount         NUMERIC NOT NULL CHECK (amount > 0)
);

-- RESUPPLY
CREATE TABLE resupply
(
    resupply_id UUID PRIMARY KEY                  DEFAULT UUIDV7(),
    store_id    INT REFERENCES store (store_id),
    product_id  INT REFERENCES product (product_id),
    supplier_id INT REFERENCES supplier (supplier_id),
    created_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    amount      NUMERIC                  NOT NULL CHECK (amount > 0)
);

-- Triggers and stuff
CREATE FUNCTION fn_set_resupply_supplier()
    RETURNS TRIGGER
    LANGUAGE PLPGSQL
AS
$$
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

CREATE OR REPLACE FUNCTION fn_check_sale_has_details()
    RETURNS TRIGGER
    LANGUAGE PLPGSQL
AS
$$
BEGIN
    IF NOT EXISTS (SELECT 1
                   FROM sale_detail
                   WHERE sale_id = NEW.sale_id) THEN
        RAISE EXCEPTION 'Sale % must have at least one detail', NEW.sale_id;
    END IF;

    RETURN NEW;
END;
$$;

CREATE CONSTRAINT TRIGGER tg_sale_requires_details
    AFTER INSERT OR UPDATE
    ON sale
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW
EXECUTE FUNCTION fn_check_sale_has_details();

-- Helpers
CREATE FUNCTION fn_get_supplier(supplier_name TEXT)
    RETURNS INT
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
    RETURNS INT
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
    RETURNS INT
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
    RETURNS INT
    LANGUAGE SQL
    STABLE
AS
$$
SELECT customer_id
FROM customer
WHERE name = customer_name
LIMIT 1;
$$;