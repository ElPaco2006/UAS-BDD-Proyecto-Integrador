#!/bin/bash

source ./util.sh
CONTAINER="bdd-proyecto-integrador-sucursal-1-1"
DATABASE="bdd_sucursal"

# Display existing sales
psql -c "SELECT * FROM sale;"

# Create a new sale
psql -c "
  SELECT fn_create_sale(
    fn_get_customer('Paco'),
    jsonb_build_array(
      fn_sale_item('MACH-18X', 1),
      fn_sale_item('TRU-001', 2),
      fn_sale_item('TRU-002', 3)
    )
  );
"

# Display updated sales
psql -c "SELECT * FROM sale;"
