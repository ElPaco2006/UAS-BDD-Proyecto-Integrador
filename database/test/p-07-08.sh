#!/bin/bash

source ./util.sh

echo "=== Detener nodo de sucursal ==="
CONTAINER="bdd-proyecto-integrador-sucursal-1-1"
DATABASE="bdd_sucursal"
psql -c "SELECT * FROM customer;"
stop_container $CONTAINER

echo "El nodo central funciona sin problemas"
CONTAINER="bdd-proyecto-integrador-central-1"
DATABASE="bdd_central"
psql -c "INSERT INTO customer (name, phone_number, rfc) VALUES ('Nuevo Caido', '1234567890', 'ABC1234567890');"

sleep 5
echo "El otro nodo como si nada"
CONTAINER="bdd-proyecto-integrador-sucursal-2-1"
DATABASE="bdd_sucursal"
psql -c "SELECT * FROM customer;"

echo "=== Restableciendo conexion del nodo de sucursal ==="
CONTAINER="bdd-proyecto-integrador-sucursal-1-1"
start_container $CONTAINER
sleep 5
psql -c "SELECT * FROM customer;"