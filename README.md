# databricks_analytics

dbt project on Databricks (Unity Catalog), built on the `samples.tpch` sample data.

## Setup

1. Create the virtual environment: `py -3.12 -m venv .venv`, then `.venv\Scripts\pip install -r requirements.txt`
2. Follow `setup/databricks_setup.sql` to create the catalogs, group, service principals and grants.
3. Copy `.env.example` to `.env` and fill in the host, HTTP path and your own schema.
4. Test the connection and build. The first command that connects opens a browser to sign in.

```powershell
.\scripts\dbt.ps1 deps
.\scripts\dbt.ps1 debug
.\scripts\dbt.ps1 build
```

Lint with `.venv\Scripts\sqlfluff lint models tests`.

## Layout

| Folder | Purpose | Built as |
| --- | --- | --- |
| `models/staging` | Renamed source columns, one model per table | views |
| `models/intermediate` | Reusable logic | ephemeral |
| `models/marts` | Tables for reporting | Delta tables, `fct_orders` incremental |
| `snapshots` | Customer history | SCD type 2 |
| `seeds` | Reference data | table |

## Environments

| Target | Signs in as | Catalog | Schemas |
| --- | --- | --- | --- |
| dev | you, through the browser | analytics_dev | `dbt_dev_staging`, `dbt_dev_marts`, ... |
| ci | `dbt_ci` service principal | analytics_dev | `ci_pr_<n>_...`, dropped when the PR closes |
| prod | `dbt_prod` service principal | analytics_prod | `staging`, `marts`, ... |

Each developer should set their own `DATABRICKS_SCHEMA`.

## GitHub Actions secrets

`DATABRICKS_HOST`, `DATABRICKS_HTTP_PATH`, `DATABRICKS_CLIENT_ID` and `DATABRICKS_CLIENT_SECRET`.
Set the client ID and secret in two places:

- Repository secrets, used by CI: the `dbt_ci` service principal.
- Secrets of the `production` environment, used by deploy: the `dbt_prod` service principal. These
  override the repository secrets of the same name.

Limit the `production` environment to the `main` branch so other branches cannot read its secrets.
