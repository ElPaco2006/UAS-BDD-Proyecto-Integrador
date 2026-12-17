#!/bin/bash

source ./util.sh

echo "=== Detener nodo central ==="
CONTAINER="bdd-proyecto-integrador-central-1"
DATABASE="bdd_central"
psql -c "SELECT * FROM sale;"
stop_container $CONTAINER

echo "Las sucursales pueden seguir operando"
CONTAINER="bdd-proyecto-integrador-sucursal-1-1"
DATABASE="bdd_sucursal"
sell "PRUEBA-INF" 10
sell "PRUEBA-INF" 2
sell "PRUEBA-INF" 4


echo "=== Restableciendo conexion del nodo de sucursal ==="
CONTAINER="bdd-proyecto-integrador-central-1"
DATABASE="bdd_central"
start_container $CONTAINER
sleep 5
psql -c "SELECT * FROM sale;"