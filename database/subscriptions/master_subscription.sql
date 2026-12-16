CREATE SUBSCRIPTION sub_sales_1
    CONNECTION
        'host=sucursal-1
         port=5432
         dbname=bdd_sucursal
         user=paco
         password=12345'
    PUBLICATION pub_sales;

CREATE SUBSCRIPTION sub_sales_2
    CONNECTION
        'host=sucursal-2
         port=5432
         dbname=bdd_sucursal
         user=paco
         password=12345'
    PUBLICATION pub_sales;