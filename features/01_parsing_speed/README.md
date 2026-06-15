# Feature 01 — Faster Parsing (Rust Engine)

## What changed

dbt-core v2 rewrote its execution and parsing layer in Rust (called **Fusion**). For large
projects the claimed speedup is up to 30x; for small projects like ours the difference is
smaller but still measurable.

## How to measure it

```bash
# Single parse with each version (manual timing)
make parse-v1
make parse-v2

# Automated benchmark (5 runs per version, saves JSON to benchmarks/results/)
make benchmark
```

## What `dbt parse` actually does

1. Loads `dbt_project.yml` and `profiles.yml`
2. Reads every `.sql` / `.yml` file under `models/`, `macros/`, `tests/`, `snapshots/`
3. Builds the full DAG (directed acyclic graph) of model dependencies
4. Writes the compiled manifest to `target/manifest.json` (v1) or `target/manifest.parquet` (v2)

## Expected results (our 19-model project)

Because this project is small, the Rust speedup is partly offset by the fixed startup cost
of the Python interpreter. Expect:
- v1: ~2–5 s
- v2: ~1–3 s

Differences become dramatic (10–30x) on projects with 500+ models.

## Key v2 behaviour change

In v2, parse errors are **fatal at parse time** instead of surfacing later at compile time.
That means `dbt parse` will refuse to complete if a model references a nonexistent macro or
an undefined variable. See `features/03_stricter_parsing/` for a live demonstration.
