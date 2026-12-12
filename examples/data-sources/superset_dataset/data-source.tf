data "superset_database" "warehouse" {
  database_name = "analytics"
}

data "superset_dataset" "event_counts" {
  database_id = data.superset_database.warehouse.id
  schema      = "analytics"
  table_name  = "event_counts"
}

output "event_counts_sql" {
  value = data.superset_dataset.event_counts.sql
}
