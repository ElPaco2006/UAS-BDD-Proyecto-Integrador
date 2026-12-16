ALTER TABLE sale
    ALTER COLUMN store_id SET DEFAULT FN_GET_STORE('Tienda 1');
ALTER TABLE stock
    ALTER COLUMN store_id SET DEFAULT FN_GET_STORE('Tienda 1');
ALTER TABLE resupply
    ALTER COLUMN store_id SET DEFAULT FN_GET_STORE('Tienda 1');

INSERT INTO resupply (product_id, amount)
VALUES (fn_get_product('MACH-18X'), 2),
       (fn_get_product('TRU-001'), 4),
       (fn_get_product('TRU-002'), 8),
       (fn_get_product('TRU-003'), 3),
       (fn_get_product('PRE-001'), 1),
        (fn_get_product('PRUEBA-INF'), 999);

-- SELECT fn_create_sale(
--                fn_get_customer('Paco'),
--                jsonb_build_array(
--                        fn_sale_item('MACH-18X', 1),
--                        fn_sale_item('TRU-001', 2),
--                        fn_sale_item('TRU-002', 3)
--                )
--        );
--
-- SELECT fn_create_sale(
--                fn_get_customer('Juan Perez'),
--                jsonb_build_array(
--                        fn_sale_item('TRU-002', 1)
--                )
--        );
--
-- SELECT fn_create_sale(
--                fn_get_customer('PUBLICO EN GENERAL'),
--                jsonb_build_array(
--                        fn_sale_item('PRE-001', 1)
--                )
--        );