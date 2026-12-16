
psql() {
  docker exec -i "$CONTAINER" psql -U paco -d "$DATABASE" "$@"
}