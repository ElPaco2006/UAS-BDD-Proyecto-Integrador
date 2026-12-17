-- STORE
INSERT INTO store (name, address, phone_number, email)
VALUES ('Tienda 1', 'Calle falsa #123', '6737320011', 'centro@empresa.com'),
       ('Tienda 2', 'Calle real #456', '673730022', 'principal@empresa.com');

-- SUPPLIERS
INSERT INTO supplier (name, phone_number, email)
VALUES ('TRUPER', '', 'contact@truper.com'),
       ('PRETUL', '', 'contact@pretul.com'),
       ('Paco-Industries', '', 'paco@elpaco.dev');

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
       ('PRE-008', 'Segueta manual', 65.00, FN_GET_SUPPLIER('PRETUL')),

       ('PRUEBA-INF', 'Producto con mucho stock', 1, fn_get_supplier('Paco-Industries')),
       ('PRUEBA-ZERO', 'Producto sin stock', 1, fn_get_supplier('Paco-Industries'));

-- CUSTOMERS
INSERT INTO customer (name, phone_number, rfc)
VALUES ('PUBLICO EN GENERAL', '', 'XAXX010101000'),
       ('Juan Perez', '6681421996', '1234567890ashy'),
       ('Paco', '6731234567', 'PACO010101000');

-- CASHIER
-- Hardcoded because lazyness
INSERT INTO cashier (store_id, name)
VALUES (1, 'Pacuso'),
       (1, 'Rene'),
       (2, 'Natael'),
       (2, 'Jesús');

INSERT INTO cashier_stuff (salary, email, cashier_id, store_id)
VALUES (20_000, 'rene@gmail.com', 2, 1),
       (12_000, 'natael@gmail.com', 3, 2),
       (15_000, 'jesus@gmail.com', 4, 2);

CREATE PUBLICATION pub_global FOR TABLE store, supplier, product, customer;
CREATE PUBLICATION pub_cashier_1 FOR TABLE cashier WHERE ( store_id = 1 ), cashier_stuff WHERE ( store_id = 1 );
CREATE PUBLICATION pub_cashier_2 FOR TABLE cashier WHERE ( store_id = 2 ), cashier_stuff WHERE ( store_id = 2 );