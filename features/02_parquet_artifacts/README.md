# Feature 02 — Parquet Artifacts

## What changed

dbt v1 writes all artifacts as large JSON files:
- `target/manifest.json`
- `target/catalog.json`
- `target/run_results.json`
- `target/sources.json`

dbt v2 writes structured **Apache Parquet** files under `target/metadata/` when you pass `--write-metadata`:
- `target/metadata/parse/nodes/v1_0.parquet` — all nodes (models, seeds, tests, sources)
- `target/metadata/parse/columns/v1_0.parquet` — column-level info
- `target/metadata/parse/filestamps.parquet` — file change tracking for partial parse
- `target/metadata/run/invocations/v1_0.parquet` — run invocation history

Benefits:
- **Smaller on disk** — Parquet's columnar compression beats JSON on structured data
- **Directly queryable** with DuckDB, Pandas, Polars — no parsing step
- **Faster to write and read** — especially for large manifests (thousands of models)

## How to observe it

```bash
# Parse with v1 — produces JSON artifacts
make parse-v1
ls -lh dbt_project/target/

# Parse with v2 — produces Parquet artifacts under target/metadata/
make parse-v2
ls -lh dbt_project/target/metadata/parse/
```

> Note: `--write-metadata` is required; without it, dbt v2 also writes `manifest.json` for backwards compatibility.

## Querying v2 artifacts with DuckDB

After running `make parse-v2`:

```bash
python features/02_parquet_artifacts/query_artifacts.py
```

Or directly in a Python REPL / Jupyter notebook:

```python
import duckdb

# List every model node with its materialization
duckdb.sql("""
    select
        name,
        resource_type,
        materialization,
        schema
    from read_parquet('dbt_project/target/metadata/parse/nodes/v1_0.parquet')
    where resource_type = 'model'
    order by name
""").show()
```

## Size comparison

Run `make compare-artifact-sizes` to see the size difference between v1 JSON and v2 Parquet
for the same project.
