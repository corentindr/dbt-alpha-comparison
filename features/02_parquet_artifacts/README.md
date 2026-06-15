# Feature 02 — Parquet Artifacts

## What changed

dbt v1 writes all artifacts as large JSON files:
- `target/manifest.json`
- `target/catalog.json`
- `target/run_results.json`
- `target/sources.json`

dbt v2 writes these as **Apache Parquet** files instead:
- `target/manifest.parquet`
- `target/run_results.parquet`
- etc.

Benefits:
- **Smaller on disk** — Parquet's columnar compression beats JSON on structured data
- **Directly queryable** with DuckDB, Pandas, Polars — no parsing step
- **Faster to write and read** — especially for large manifests (thousands of models)

## How to observe it

```bash
# Parse with v1 — produces JSON artifacts
make parse-v1
ls -lh dbt_project/target/

# Parse with v2 — produces Parquet artifacts
make parse-v2
ls -lh dbt_project/target/
```

## Querying v2 artifacts with DuckDB

After running `make parse-v2`, open a DuckDB session:

```bash
# Install DuckDB if needed: pip install duckdb
python features/02_parquet_artifacts/query_artifacts.py
```

Or directly in a Python REPL / Jupyter notebook:

```python
import duckdb

# List every model node with its path and materialization
duckdb.sql("""
    select
        node_id,
        name,
        resource_type,
        config.materialized
    from read_parquet('dbt_project/target/manifest.parquet')
    where resource_type = 'model'
    order by name
""").show()
```

## Size comparison

Run `make compare-artifact-sizes` to see the size difference between v1 JSON and v2 Parquet
for the same project.
