#!/bin/bash

source ./util.sh
CONTAINER="bdd-proyecto-integrador-central-1"
DATABASE="bdd_central"

psql -c "SELECT * FROM sale;"

# Añadir nueva venta
CONTAINER="bdd-proyecto-integrador-sucursal-1-1"
DATABASE="bdd_sucursal"

psql -c "
  SELECT fn_create_sale(
    fn_get_customer('Juan Perez'),
    jsonb_build_array(
      fn_sale_item('PRUEBA-INF', 1)
    )
  );
"

CONTAINER="bdd-proyecto-integrador-central-1"
DATABASE="bdd_central"
echo "Esperando sincronización"
sleep 5;
psql -c "SELECT * FROM sale;"