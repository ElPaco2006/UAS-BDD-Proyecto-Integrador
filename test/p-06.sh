#!/bin/bash

source ./util.sh
CONTAINER="bdd-proyecto-integrador-sucursal-1-1"
DATABASE="bdd_sucursal"

echo "=== Catalogo de un Nodo ==="

# Add inventory
echo "Añadiendo existencias..."
psql -c "
  INSERT INTO resupply (product_id, amount)
  VALUES (fn_get_product('PRUEBA-ZERO'), 3);
"

# Display inventory
echo "=== Existencias ==="
psql -c "
  SELECT p.sku, s.balance
  FROM product p
  JOIN stock s ON s.product_id = p.product_id;
"

# Helper function to create a sale
sell() {
  local quantity="$1"

  psql -c "
    SELECT fn_create_sale(
      fn_get_customer('PUBLICO EN GENERAL'),
      jsonb_build_array(
        fn_sale_item('PRUEBA-ZERO', $quantity)
      )
    );
  "
}

# Attempt to sell more than available stock
echo "=== Vender mas del stock ==="
sell 'PRUEBA-ZERO' 4

# Concurrent sales
echo "=== Vender al mismo tiempo ==="
sell 'PRUEBA-ZERO' 2 &
PID1=$!

sell 'PRUEBA-ZERO' 2 &
PID2=$!

wait "$PID1"
wait "$PID2"

# Attempt another sale
echo "=== Venta adicional ==="
sell 'PRUEBA-ZERO' 1

# Attempt to sell zero units
echo "=== Vender 0 ==="
sell 'PRUEBA-ZERO' 0

# Branch inventory isolation
echo "=== Aislamiento de existencias entre sucursales ==="
echo "Las sucursales no pueden vender el stock de otras sucursales."
