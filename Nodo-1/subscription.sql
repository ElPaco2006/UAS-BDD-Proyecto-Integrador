
-- CAMBIAR IP's AQUI

CREATE SUBSCRIPTION sub_global
    CONNECTION
        'host=
         port=6000
         dbname=bdd_central
         user=paco
         password=12345'
    PUBLICATION pub_global
    WITH (
        slot_name = 'slot_global_sucursal_1',
        create_slot = true
        );

CREATE SUBSCRIPTION sub_cashier_1
    CONNECTION
        'host=
         port=6000
         dbname=bdd_central
         user=paco
         password=12345'
    PUBLICATION pub_cashier_1;