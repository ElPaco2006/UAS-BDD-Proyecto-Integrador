#!/bin/bash

source ./util.sh

echo "====== Reconstruir fragmentación vertical (Nodo 1) ======"
CONTAINER="bdd-proyecto-integrador-sucursal-1-1"
DATABASE="bdd_sucursal"
psql -c "SELECT * FROM cashier c LEFT JOIN cashier_stuff cs ON c.cashier_id = cs.cashier_id;"

echo "====== Reconstruir fragmentación vertical (Nodo 2) ======"
CONTAINER="bdd-proyecto-integrador-sucursal-2-1"
DATABASE="bdd_sucursal"
psql -c "SELECT * FROM cashier c LEFT JOIN cashier_stuff cs ON c.cashier_id = cs.cashier_id;"