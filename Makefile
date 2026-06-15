ENVS_DIR     := envs
DBT_PROJECT  := dbt_project
V1_DBT       := $(ENVS_DIR)/v1/.venv/bin/dbt
V2_DBT       := $(ENVS_DIR)/v2/.venv/bin/dbt
SELECT       ?= ""

.PHONY: help setup setup-v1 setup-v2 \
        seed-v1 seed-v2 \
        parse-v1 parse-v2 compile-v1 compile-v2 \
        run-v1 run-v2 test-v1 test-v2 \
        run-select-v1 run-select-v2 \
        debug-v1 debug-v2 \
        benchmark compare-artifact-sizes \
        demo-stricter-parsing-v1 demo-stricter-parsing-v2 \
        clean

help:
	@echo ""
	@echo "dbt v1 vs v2 alpha comparison"
	@echo ""
	@echo "Setup"
	@echo "  make setup              Install both environments (v1 + v2)"
	@echo "  make setup-v1           Install v1 environment only"
	@echo "  make setup-v2           Install v2 environment only"
	@echo ""
	@echo "Benchmarking"
	@echo "  make benchmark          Run parse benchmark (v1 vs v2, 5 runs each)"
	@echo "  make parse-v1           Single dbt parse with v1"
	@echo "  make parse-v2           Single dbt parse with v2"
	@echo "  make compare-artifact-sizes  Compare JSON vs Parquet artifact sizes"
	@echo ""
	@echo "Debug"
	@echo "  make debug-v1           dbt debug with v1"
	@echo "  make debug-v2           dbt debug with v2"
	@echo ""
	@echo "Seeds"
	@echo "  make seed-v1            Load seed CSVs into Snowflake (v1)"
	@echo "  make seed-v2            Load seed CSVs into Snowflake (v2)"
	@echo ""
	@echo "Running models"
	@echo "  make run-v1             dbt run with v1"
	@echo "  make run-v2             dbt run with v2"
	@echo "  make compile-v1         dbt compile with v1"
	@echo "  make compile-v2         dbt compile with v2"
	@echo "  make test-v1            dbt test with v1"
	@echo "  make test-v2            dbt test with v2"
	@echo "  make run-select-v1      dbt run --models <SELECT> with v1"
	@echo "  make run-select-v2      dbt run --select <SELECT> with v2"
	@echo ""
	@echo "Feature demos"
	@echo "  make demo-stricter-parsing-v1   Show v1 parse succeeds on bad model"
	@echo "  make demo-stricter-parsing-v2   Show v2 parse fails on bad model"
	@echo ""
	@echo "Utilities"
	@echo "  make clean              Remove target/ and dbt_packages/"
	@echo ""

# ── Setup ────────────────────────────────────────────────────────────────────

setup: setup-v1 setup-v2

setup-v1:
	uv sync --project $(ENVS_DIR)/v1

setup-v2:
	uv sync --project $(ENVS_DIR)/v2

# ── Debug ────────────────────────────────────────────────────────────────────

debug-v1:
	$(V1_DBT) debug \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v1

debug-v2:
	$(V2_DBT) debug \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v2

# ── Seeds ────────────────────────────────────────────────────────────────────

seed-v1:
	$(V1_DBT) seed \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v1

seed-v2:
	$(V2_DBT) seed \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v2

# ── Parse ────────────────────────────────────────────────────────────────────

parse-v1:
	$(V1_DBT) parse \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v1 \
		--no-partial-parse

parse-v2:
	$(V2_DBT) parse \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v2 \
		--write-metadata

# ── Compile ──────────────────────────────────────────────────────────────────

compile-v1:
	$(V1_DBT) compile \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v1

compile-v2:
	$(V2_DBT) compile \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v2

# ── Run ──────────────────────────────────────────────────────────────────────

run-v1:
	$(V1_DBT) run \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v1

run-v2:
	$(V2_DBT) run \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v2

run-select-v1:
	$(V1_DBT) run \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v1 \
		--models $(SELECT)

run-select-v2:
	$(V2_DBT) run \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v2 \
		--select $(SELECT)

# ── Test ─────────────────────────────────────────────────────────────────────

test-v1:
	$(V1_DBT) test \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v1

test-v2:
	$(V2_DBT) test \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v2

# ── Benchmark ────────────────────────────────────────────────────────────────

benchmark:
	python3 benchmarks/benchmark_parse.py --runs 5

compare-artifact-sizes:
	@echo "=== Artifact sizes ==="
	@echo "Run 'make parse-v1' then 'make parse-v2' to generate both sets."
	@ls -lh $(DBT_PROJECT)/target/ 2>/dev/null || echo "  No target/ directory found."

# ── Feature demos ─────────────────────────────────────────────────────────────

demo-stricter-parsing-v1:
	@echo "Copying bad_macro_example.sql into staging..."
	cp features/03_stricter_parsing/bad_macro_example.sql \
	   $(DBT_PROJECT)/models/staging/bad_macro_example.sql
	@echo "Running dbt parse with v1 (expect: SUCCESS)"
	-$(V1_DBT) parse \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v1 \
		--no-partial-parse
	@echo ""
	@echo "Running dbt compile with v1 (expect: ERROR - macro not found)"
	-$(V1_DBT) compile \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v1
	@echo ""
	@echo "Cleaning up..."
	rm $(DBT_PROJECT)/models/staging/bad_macro_example.sql

demo-stricter-parsing-v2:
	@echo "Copying bad_macro_example.sql into staging..."
	cp features/03_stricter_parsing/bad_macro_example.sql \
	   $(DBT_PROJECT)/models/staging/bad_macro_example.sql
	@echo "Running dbt parse with v2 (expect: IMMEDIATE ERROR)"
	-$(V2_DBT) parse \
		--project-dir $(DBT_PROJECT) \
		--profiles-dir $(DBT_PROJECT) \
		--target v2
	@echo ""
	@echo "Cleaning up..."
	rm $(DBT_PROJECT)/models/staging/bad_macro_example.sql

# ── Clean ────────────────────────────────────────────────────────────────────

clean:
	rm -rf $(DBT_PROJECT)/target $(DBT_PROJECT)/dbt_packages
