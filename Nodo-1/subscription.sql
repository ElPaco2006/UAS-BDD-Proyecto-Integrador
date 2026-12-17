CREATE SUBSCRIPTION sub_global
    CONNECTION
        'host=central
         port=5432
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
        'host=central
         port=5432
         dbname=bdd_central
         user=paco
         password=12345'
    PUBLICATION pub_cashier_1;