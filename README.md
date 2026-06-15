# dbt-core v1 vs v2 alpha — comparison project

A hands-on comparison of dbt-core 1.11.11 (stable) against dbt-core 2.0.0a1 (alpha), using
a 19-model Snowflake project built on the TPC-H sample dataset that ships with every Snowflake
account.

## What's inside

| Path | Purpose |
|---|---|
| `envs/v1/` | uv-managed venv for dbt-core 1.11.11 + dbt-snowflake 1.11.5 |
| `envs/v2/` | uv-managed venv for dbt-core 2.0.0a1 + dbt-snowflake 1.12.0b1 |
| `dbt_project/` | Shared dbt project (staging → intermediate → marts) |
| `benchmarks/` | Parse-time benchmark script |
| `features/` | Feature-by-feature comparison with runnable demos |

## Quick start

### 1. Prerequisites

- [uv](https://docs.astral.sh/uv/getting-started/installation/) installed
- Python 3.11+
- Access to the `DATAROOTS-SNOWFLAKE_ML` Snowflake account with SSO

### 2. Snowflake credentials

`dbt_project/profiles.yml` is pre-configured for the Dataroots Snowflake account:

| Setting | Value |
|---|---|
| Account | `DATAROOTS-SNOWFLAKE_ML` |
| User | `CORENTIN_DR` |
| Auth | `externalbrowser` (SSO) |
| Database | `BLECKMANN` |
| Warehouse | `TRANSFORM` |
| Schema | `initiative` |

When dbt runs, it will open a browser window to complete SSO authentication. No password or `.env` file is needed.

### 3. Install both environments

```bash
make setup
```

This runs `uv sync` in both `envs/v1/` and `envs/v2/`. The dbt executables end up at:
- `envs/v1/.venv/bin/dbt` — dbt-core 1.11.11
- `envs/v2/.venv/bin/dbt` — dbt-core 2.0.0a1

> **Note on the v2 adapter:** The Snowflake adapter for dbt-core v2 is `dbt-snowflake==1.12.0b1`.
> Despite the 1.x version number, this beta release explicitly targets dbt-core 2.0.0a1 — the
> adapter versioning scheme was not bumped to v2 in this alpha cycle.

### 4. Load seeds

Raw TPC-H data lives in CSV files under `dbt_project/seeds/` — no warehouse sample data needed.
Run seeds once (either version works, they write to the same schema):

```bash
make seed-v1
```

This uploads 8 tables (region, nation, supplier, customer, part, partsupp, orders, lineitem)
into `<your_db>.<schema>_seeds.*`.

### 5. Verify both versions are working

```bash
make parse-v1
make parse-v2
```

Both should complete without errors on a correctly configured project.

---

## Features being compared

### 01 — Parsing speed

```bash
make benchmark        # 5 runs per version, prints mean/median/speedup
```

See [`features/01_parsing_speed/README.md`](features/01_parsing_speed/README.md).

### 02 — Parquet artifacts

v2 writes `target/manifest.parquet` instead of `target/manifest.json`.

```bash
make parse-v2
python features/02_parquet_artifacts/query_artifacts.py
```

See [`features/02_parquet_artifacts/README.md`](features/02_parquet_artifacts/README.md).

### 03 — Stricter parse-time error detection

```bash
make demo-stricter-parsing-v1   # parse succeeds, compile fails
make demo-stricter-parsing-v2   # parse fails immediately
```

See [`features/03_stricter_parsing/README.md`](features/03_stricter_parsing/README.md).

### 04 — CLI flag changes

Key breaking changes: `--models` → `--select`, `--resource-type` → `--resource-types`,
`--partial-parse`/`--no-partial-parse` removed.

```bash
make run-select-v1 SELECT="fct_orders"    # uses --models
make run-select-v2 SELECT="fct_orders"    # uses --select
```

See [`features/04_cli_changes/README.md`](features/04_cli_changes/README.md).

---

## Project model graph

```
BLECKMANN.initiative_seeds (8 seed tables)
└── sources (8 tables)
    └── staging (8 views)   stg_tpch__*         BLECKMANN.initiative
        └── intermediate (5 views)   int_*      BLECKMANN.initiative
            └── marts (5 tables)                BLECKMANN.initiative
                ├── dim_customers
                ├── dim_suppliers
                ├── dim_parts
                ├── fct_orders
                └── agg_orders_by_customer
```

---

## Key differences at a glance

| Topic | v1 (1.11.11) | v2 (2.0.0a1) |
|---|---|---|
| Parsing engine | Python | Rust (Fusion) |
| Parse speed (large projects) | baseline | up to 30x faster |
| Artifacts format | JSON | Parquet |
| Error detection | at compile time | at parse time |
| `--models` flag | supported | **removed** (use `--select`) |
| `--partial-parse` flag | optional | removed (always on) |
| YAML anchors | anywhere | under `anchors:` key only |
| `config.get()` for meta | works | use `config.meta_get()` |
| Relation printing | sometimes `None` | always full qualified name |
| Duplicate docs blocks | silent dedup | **error** |
