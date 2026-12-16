CREATE SUBSCRIPTION sub_global
    CONNECTION
        'host=central
         port=5432
         dbname=bdd_central
         user=paco
         password=12345'
    PUBLICATION pub_global;