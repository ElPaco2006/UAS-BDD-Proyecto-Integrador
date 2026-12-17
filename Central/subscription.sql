
-- CAMBIAR IP's AQUI

CREATE SUBSCRIPTION sub_sucursal_1
    CONNECTION
        'host=
         port=6001
         dbname=bdd_sucursal
         user=paco
         password=12345'
    PUBLICATION pub_movements;

CREATE SUBSCRIPTION sub_sucursal_2
    CONNECTION
        'host=
         port=6002
         dbname=bdd_sucursal
         user=paco
         password=12345'
    PUBLICATION pub_movements;