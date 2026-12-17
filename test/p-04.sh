#!/bin/bash

source ./util.sh
CONTAINER="bdd-proyecto-integrador-central-1"
DATABASE="bdd_central"

echo "Lista de productos"
psql -c "SELECT * FROM product;"
psql -c "INSERT INTO product (sku, name, price, supplier_id)
VALUES ('PRUEBA-NUEVO', 'Producto nuevo', 67, fn_get_supplier('Paco-Industries'));"
echo "Lista de productos + Nuevo producto"
psql -c "SELECT * FROM product;"

sleep 5;
echo "Catalogo de un Nodo"
CONTAINER="bdd-proyecto-integrador-sucursal-1-1"
DATABASE="bdd_sucursal"
psql -c "SELECT * FROM product;"

# Borrar para poder ejecutar nuevamente
CONTAINER="bdd-proyecto-integrador-central-1"
DATABASE="bdd_central"
psql -c "DELETE FROM product WHERE sku='PRUEBA-NUEVO'"