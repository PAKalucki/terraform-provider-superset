# Terraform Provider Superset

This repository contains a [Terraform](https://www.terraform.io) provider for Apache Superset, including:

- Provider implementation under `internal/provider/`
- Resource and data source documentation under `docs/`
- Runnable examples under `examples/`
- A version-selectable Superset acceptance environment under `docker_compose/`

Implemented resources:

- `superset_database`
- `superset_dataset`
- `superset_chart`
- `superset_dashboard`
- `superset_role`
- `superset_role_permission`
- `superset_user`
- `superset_saved_query`
- `superset_css_template`
- `superset_annotation_layer`
- `superset_api`

Implemented data sources:

- `superset_database`
- `superset_dataset`
- `superset_chart`
- `superset_dashboard`
- `superset_role`
- `superset_permission`
- `superset_api`

Tutorials for creating Terraform providers can be found on the [HashiCorp Developer](https://developer.hashicorp.com/terraform/tutorials/providers-plugin-framework) platform. _Terraform Plugin Framework specific guides are titled accordingly._

## Requirements

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.0
- [Go](https://golang.org/doc/install) >= 1.24
- [Apache Superset](https://superset.apache.org/) >= 6.0.0

## Building The Provider

1. Clone the repository
1. Enter the repository directory
1. Build the provider using the Go `install` command:

```shell
go install
```

## Adding Dependencies

This provider uses [Go modules](https://github.com/golang/go/wiki/Modules).
Please see the Go documentation for the most up to date information about using Go modules.

To add a new dependency `github.com/author/dependency` to your Terraform provider:

```shell
go get github.com/author/dependency
go mod tidy
```

Then commit the changes to `go.mod` and `go.sum`.

## Using the provider

Example provider configuration:

```terraform
provider "superset" {
  endpoint = "http://127.0.0.1:8088"
  username = "admin"
  password = "admin"
}

resource "superset_database" "warehouse" {
  database_name  = "analytics"
  sqlalchemy_uri = "postgresql+psycopg2://analytics:analytics@warehouse:5432/analytics"

  extra = jsonencode({
    metadata_cache_timeout = {
      schema_cache_timeout = 600
    }
  })
}
```

Provider settings can also come from environment variables. The provider checks:

- `SUPERSET_ENDPOINT` or `SUPERSET_URL` for `endpoint`
- `SUPERSET_USERNAME` for `username`
- `SUPERSET_PASSWORD` for `password`
- `SUPERSET_ACCESS_TOKEN` for `access_token`

Environment-driven configuration example:

```shell
export SUPERSET_URL="http://127.0.0.1:8088"
export SUPERSET_USERNAME="admin"
export SUPERSET_PASSWORD="admin"
```

```terraform
provider "superset" {}
```

Terraform configuration still takes precedence over environment variables, so you can mix the two when needed.

Use `superset_dataset` for both physical tables and virtual datasets. Set `sql` to define a virtual dataset. Editing its query keeps the same dataset ID for charts that reference it. Adding or removing `sql` on an existing dataset triggers replacement. See the [dataset examples](docs/resources/dataset.md#example-usage).

Charts can be managed with `superset_chart` once a dataset exists. The chart stores `params` and optional `query_context` as JSON strings; prefer `jsonencode(...)` in Terraform configuration for both.

Dashboards can be managed with `superset_dashboard` using `chart_ids` for simple chart associations, or `position_json` when you need to control the exact Superset layout JSON.

Roles can be managed with `superset_role`, while `superset_role_permission` manages the full authoritative permission set for one role. The `superset_permission` data source resolves stable permission-view-menu identifiers for those assignments.

Users can be managed with `superset_user` when the Superset auth backend exposes user administration through the REST API, as in the local DB-auth acceptance environment.

Additional supported resources include `superset_saved_query`, `superset_css_template`, and `superset_annotation_layer`.

For Superset API paths without dedicated provider support, use the `superset_api` data source for authenticated GET requests and the `superset_api` resource for authenticated POST or PUT operations. The generic resource does not infer a DELETE operation: refresh preserves its last response, and destroy removes only its Terraform state.

For the local acceptance environment, the sample warehouse Postgres service is available to Superset at `warehouse:5432`.

Import is supported for the dedicated object-managing resources. The generic `superset_api` operation resource cannot be imported. Resource-specific import commands and caveats are documented under [docs/resources](/home/prka/workspace/terraform-provider-superset/docs/resources).

## Developing the Provider

If you wish to work on the provider, you'll first need [Go](http://www.golang.org) installed on your machine (see [Requirements](#requirements) above).

To compile the provider, run `go install`. This will build the provider and put the provider binary in the `$GOPATH/bin` directory.

To generate or update documentation, run `make generate`.

Comprehensive end-to-end examples are available in:

- `examples/stacks/analytics_workspace`
- `examples/stacks/access_control`

## Acceptance Test Environment

The repository includes a version-selectable docker-compose environment for acceptance tests. Superset 6.0.0 is the minimum supported release, 6.1.0 is the default local test version, and CI runs the full suite against both versions.

Default test environment settings:

- Superset API: `http://127.0.0.1:8088`
- Admin username: `admin`
- Admin password: `admin`
- Sample warehouse Postgres: `localhost:15432`
- Sample warehouse credentials: `analytics` / `analytics`

Useful commands:

```shell
make testenv-up
make testenv-token
make testacc
SUPERSET_VERSION=6.0.0 make testacc
make testenv-down
make testenv-reset
```

Environment variables used by acceptance tests:

- `SUPERSET_ENDPOINT` or `SUPERSET_URL`
- `SUPERSET_USERNAME`
- `SUPERSET_PASSWORD`
- `SUPERSET_ACCESS_TOKEN` (optional alternative to username/password)
- `SUPERSET_VERSION` (Superset image version used by the local test environment; defaults to `6.1.0`)

`make testacc` starts the local docker-compose environment if needed, waits for `/health` plus API login readiness, and then runs the Go acceptance suite with the default local credentials.

Run `make testenv-reset` when switching between Superset versions locally so each version starts with a compatible metadata database. To add coverage for a future Superset release, append it to the `superset-version` matrix in `.github/workflows/test.yml`; keep 6.0.0 in the matrix as the compatibility floor.
