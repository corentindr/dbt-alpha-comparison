# Feature 03 — Stricter Parse-Time Error Detection

## What changed

In dbt v1, many errors are only caught at **compile time** (when dbt actually renders your
Jinja templates). That means you can run `dbt parse` successfully on a project that would
fail as soon as you tried to compile or run it.

In dbt v2, the Fusion engine validates much more aggressively at **parse time**:
- References to nonexistent macros → parse-time error
- Calls to undefined variables → parse-time error
- Duplicate `docs` block names → error instead of silent dedup
- YAML `anchors:` must live under a dedicated `anchors:` key

## Live demonstration

We have prepared a deliberately broken model at `bad_macro_example.sql`. It calls a macro
that does not exist.

**v1 — passes parse, fails at compile:**
```bash
cp features/03_stricter_parsing/bad_macro_example.sql \
   dbt_project/models/staging/bad_macro_example.sql

make parse-v1    # succeeds (no error at parse time)
make compile-v1  # fails: macro not found
```

**v2 — fails at parse:**
```bash
make parse-v2    # fails immediately: "macro 'nonexistent_macro' not found"
```

**Clean up:**
```bash
rm dbt_project/models/staging/bad_macro_example.sql
```

## YAML anchors — breaking change

In v1 you could use YAML anchors anywhere:

```yaml
# v1 — worked fine
models:
  - name: my_model
    &anchor config:
      materialized: table
```

In v2 you must declare anchors under a top-level `anchors:` key:

```yaml
# v2 — required format
anchors:
  - &table_config
    materialized: table

models:
  - name: my_model
    config: *table_config
```

## Real example already in this project — `accepted_values` test format

The staging schema `models/staging/_stg_tpch__models.yml` originally used the v1 format:

```yaml
# v1 — works, but triggers deprecation warning
- accepted_values:
    values: [O, F, P]
```

Running `make parse-v1` with that format prints a deprecation warning but **succeeds**.
Running `make parse-v2` with the same YAML **fails immediately** with:

```
[error] DbtYamlValidationError: Deprecated test arguments: ["values"] at top-level detected.
```

The project's schema file has been updated to the v2-compatible format:

```yaml
# v2 — required format; v1 accepts it too (ignores 'arguments' wrapper silently)
- accepted_values:
    arguments:
      values: [O, F, P]
```

## Why this matters

Earlier error detection shortens the feedback loop dramatically on large projects. In v1
you might only discover a broken macro reference after a 10-minute compile run. In v2 it
fails in seconds during parse.
