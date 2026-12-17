
-- CAMBIAR IP's AQUI

CREATE SUBSCRIPTION sub_sucursal_1
    CONNECTION
        'host=192.168.100.64
         port=6001
         dbname=bdd_sucursal
         user=paco
         password=12345'
    PUBLICATION pub_movements;

-- CREATE SUBSCRIPTION sub_sucursal_2
--     CONNECTION
--         'host=sucursal-2
--          port=5432
--          dbname=bdd_sucursal
--          user=paco
--          password=12345'
--     PUBLICATION pub_movements;