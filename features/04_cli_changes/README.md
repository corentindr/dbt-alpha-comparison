# Feature 04 — CLI Flag Changes

## What changed in v2

dbt v2 cleaned up several legacy CLI flags. Below is a comparison of the most common ones.

| v1 flag | v2 equivalent | Notes |
|---|---|---|
| `--models` | `--select` | `--models` is removed in v2 |
| `--resource-type` | `--resource-types` | Plural form only in v2 |
| `--partial-parse` | _(removed)_ | Always-on in v2; flag does nothing |
| `--no-partial-parse` | _(removed)_ | Same — v2 always uses partial parse |
| `config.get('key')` in macros | `config.meta_get('key')` | For accessing `meta:` keys |

## Examples

```bash
# v1 — select specific models
envs/v1/.venv/bin/dbt run \
  --project-dir dbt_project \
  --profiles-dir dbt_project \
  --models stg_tpch__customers fct_orders

# v2 — must use --select
envs/v2/.venv/bin/dbt run \
  --project-dir dbt_project \
  --profiles-dir dbt_project \
  --select stg_tpch__customers fct_orders

# Makefile shortcuts (both wrap the right flag automatically)
make run-select-v1 SELECT="stg_tpch__customers fct_orders"
make run-select-v2 SELECT="stg_tpch__customers fct_orders"
```

## `config.get()` vs `config.meta_get()` — breaking change

In v1, you could access `meta:` config values via `config.get()`:

```sql
-- v1: worked
{% if config.get('my_meta_key') %}
  ...
{% endif %}
```

In v2, `config.get()` only reads top-level config keys. For `meta:` values you must use
`config.meta_get()`:

```sql
-- v2: required
{% if config.meta_get('my_meta_key') %}
  ...
{% endif %}
```

## Relation printing

In v1, unresolved relations sometimes print as `None`. In v2, relations always print their
full qualified name (`database.schema.table`), which makes debugging much easier.
