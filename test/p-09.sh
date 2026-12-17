#!/bin/bash

source ./util.sh
CONTAINER="bdd-proyecto-integrador-sucursal-1-1"
DATABASE="bdd_sucursal"

echo "====== Vender sin stock suficiente ======"
sell 'PRUEBA-ZERO' 1000

echo "====== Vender producto inexistente ======"
sell 'PRUEBA-INEXISTENTE' 1

echo "====== Vender un producto cero veces ======"
sell 'TRU-001' 0

echo "====== No vender nada ======"
psql -c "INSERT INTO sale (customer_id) VALUES (fn_get_customer('PUBLICO EN GENERAL'))"