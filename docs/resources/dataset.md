---
page_title: "superset_dataset Resource - superset"
subcategory: ""
description: |-
  Manages a physical or virtual Superset dataset.
---

# superset_dataset (Resource)

Manages a physical or virtual Superset dataset. For a physical dataset, set `table_name` to an existing table and omit `sql`. For a virtual dataset, choose a `table_name` to display in Superset and set `sql` to the query.

When `columns` or `metrics` are configured, they are authoritative and replace the corresponding collection in Superset. Omit either attribute to leave that collection unmanaged by Terraform.

Terraform clears previously configured values such as `description` when you remove them. Removing an optional field inside a managed `columns` or `metrics` item also clears that field on the next apply.

## Example Usage

```terraform
resource "superset_database" "warehouse" {
  database_name  = "analytics"
  sqlalchemy_uri = "postgresql+psycopg2://analytics:analytics@warehouse:5432/analytics"
}

resource "superset_dataset" "events" {
  database_id           = superset_database.warehouse.id
  schema                = "analytics"
  table_name            = "events"
  description           = "Warehouse events dataset"
  main_dttm_col         = "created_at"
  filter_select_enabled = true

  columns = [
    {
      column_name  = "id"
      verbose_name = "Event ID"
      filterable   = true
      groupby      = true
      is_active    = true
      type         = "INTEGER"
    },
    {
      column_name = "created_at"
      filterable  = true
      groupby     = true
      is_active   = true
      is_dttm     = true
      type        = "TIMESTAMP"
    }
  ]

  metrics = [
    {
      metric_name  = "event_count"
      expression   = "COUNT(*)"
      metric_type  = "count"
      verbose_name = "Event Count"
    }
  ]
}

resource "superset_dataset" "event_counts" {
  database_id = superset_database.warehouse.id
  schema      = "analytics"
  table_name  = "event_counts"
  sql         = "SELECT event_name, COUNT(*) AS event_count FROM analytics.events GROUP BY event_name"
}
```

## Schema

### Required

- `database_id` (Number) Superset database identifier that owns the dataset.
- `table_name` (String) Name of the physical table or the name to give the virtual dataset in Superset.

### Optional

- `always_filter_main_dttm` (Boolean) Whether the main datetime column is always filtered.
- `cache_timeout` (Number) Dataset cache timeout in seconds.
- `columns` (Attributes List) Authoritative list of dataset columns when configured.
- `description` (String) Dataset description.
- `filter_select_enabled` (Boolean) Whether filter select is enabled for the dataset.
- `main_dttm_col` (String) Main datetime column used by Superset. Omit to preserve the Superset-managed value; removing a previously configured value clears it.
- `metrics` (Attributes List) Authoritative list of dataset metrics when configured.
- `normalize_columns` (Boolean) Whether Superset should normalize columns on create or update.
- `schema` (String) Dataset schema name.
- `sql` (String) SQL query defining a virtual dataset. Editing the query preserves the dataset ID. Adding or removing `sql` replaces the dataset.

### Read-Only

- `database_name` (String) Resolved Superset database name.
- `id` (Number) Superset dataset identifier.
- `uuid` (String) Superset dataset UUID.

## Import

Import a dataset by its numeric Superset ID. For a virtual dataset, set `sql` in the resource configuration to the existing query. Import reads that query into state. Omitting `sql` then makes Terraform plan a replacement with a physical dataset.

```terraform
import {
  to = superset_dataset.events
  id = "42"
}
```

```shell
terraform import superset_dataset.events 42
```

If you want Terraform to manage `columns` or `metrics`, add those collections to configuration after import and run `terraform apply`. The import operation cannot infer whether those nested collections should stay unmanaged or become authoritative.
