ALTER TABLE sale
    ALTER COLUMN store_id SET DEFAULT FN_GET_STORE('Tienda 2');
ALTER TABLE stock
    ALTER COLUMN store_id SET DEFAULT FN_GET_STORE('Tienda 2');
ALTER TABLE resupply
    ALTER COLUMN store_id SET DEFAULT FN_GET_STORE('Tienda 2');

INSERT INTO resupply (product_id, amount)
VALUES
    (fn_get_product('MACH-18X'), 20),
    (fn_get_product('TRU-001'), 30),
    (fn_get_product('TRU-002'), 25),
    (fn_get_product('TRU-003'), 40),
    (fn_get_product('TRU-004'), 30),
    (fn_get_product('TRU-005'), 20),
    (fn_get_product('TRU-006'), 15),
    (fn_get_product('TRU-007'), 20),
    (fn_get_product('TRU-008'), 15),
    (fn_get_product('PRE-001'), 25),
    (fn_get_product('PRE-002'), 30),
    (fn_get_product('PRE-003'), 20),
    (fn_get_product('PRE-004'), 25),
    (fn_get_product('PRE-005'), 20),
    (fn_get_product('PRE-006'), 30),
    (fn_get_product('PRE-007'), 15),
    (fn_get_product('PRE-008'), 20),
    (fn_get_product('PRUEBA-INF'), 999);;

-- Sale 1: Paco (Tienda 2)
SELECT fn_create_sale(
               fn_get_customer('Paco'),
               jsonb_build_array(
                       fn_sale_item('MACH-18X', 1),
                       fn_sale_item('TRU-001', 2),
                       fn_sale_item('TRU-002', 3)
               )
       );

-- Sale 2: Juan Perez (Tienda 2)
SELECT fn_create_sale(
               fn_get_customer('Juan Perez'),
               jsonb_build_array(
                       fn_sale_item('TRU-002', 1),
                       fn_sale_item('TRU-003', 2),
                       fn_sale_item('TRU-005', 1)
               )
       );

-- Sale 3: Publico en general (Tienda 2)
SELECT fn_create_sale(
               fn_get_customer('PUBLICO EN GENERAL'),
               jsonb_build_array(
                       fn_sale_item('PRE-001', 1)
               )
       );

-- Sale 4: Paco (Tienda 2)
SELECT fn_create_sale(
               fn_get_customer('Paco'),
               jsonb_build_array(
                       fn_sale_item('PRE-002', 2),
                       fn_sale_item('PRE-003', 1),
                       fn_sale_item('PRE-004', 3)
               )
       );

-- Sale 5: Juan Perez (Tienda 2)
SELECT fn_create_sale(
               fn_get_customer('Juan Perez'),
               jsonb_build_array(
                       fn_sale_item('TRU-006', 1),
                       fn_sale_item('TRU-007', 1),
                       fn_sale_item('PRE-005', 2)
               )
       );

-- Sale 6: Publico en general (Tienda 2)
SELECT fn_create_sale(
               fn_get_customer('PUBLICO EN GENERAL'),
               jsonb_build_array(
                       fn_sale_item('PRE-006', 2),
                       fn_sale_item('PRE-007', 1),
                       fn_sale_item('PRE-008', 2)
               )
       );
