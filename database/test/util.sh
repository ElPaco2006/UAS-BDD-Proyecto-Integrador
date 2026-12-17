
psql() {
  docker exec -i "$CONTAINER" \
    psql -U paco -d "$DATABASE" -P pager=off "$@"
}

sell() {
  local sku="$1"
  local quantity="$2"

  psql -c "
    SELECT fn_create_sale(
      fn_get_customer('PUBLICO EN GENERAL'),
      jsonb_build_array(
        fn_sale_item($sku, $quantity)
      )
    );
  "
}