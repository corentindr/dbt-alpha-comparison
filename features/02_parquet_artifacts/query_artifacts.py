#!/usr/bin/env python3
"""
Query dbt v2 Parquet artifacts with DuckDB.

Run after: make parse-v2
Requires: pip install duckdb
"""

from pathlib import Path
import sys

try:
    import duckdb
except ImportError:
    print("DuckDB is not installed. Run: pip install duckdb")
    sys.exit(1)

ROOT = Path(__file__).parent.parent.parent
TARGET = ROOT / "dbt_project" / "target"
NODES = TARGET / "metadata" / "parse" / "nodes" / "v1_0.parquet"

if not NODES.exists():
    print(f"Nodes parquet not found at {NODES}")
    print("Run 'make parse-v2' first to generate v2 Parquet artifacts.")
    sys.exit(1)

con = duckdb.connect()

print("=== dbt v2 Parquet Artifacts ===\n")

print("Files in target/metadata/parse/:")
for f in sorted((TARGET / "metadata" / "parse").rglob("*.parquet")):
    size_kb = f.stat().st_size / 1024
    rel = f.relative_to(TARGET)
    print(f"  {str(rel):<50} {size_kb:>8.1f} KB")

print("\n=== Models in nodes parquet ===")
con.sql(f"""
    select
        name,
        resource_type,
        materialization,
        schema
    from read_parquet('{NODES}')
    where resource_type = 'model'
    order by name
""").show()

# Compare with v1 JSON if it exists
v1_manifest = TARGET / "manifest.json"
if v1_manifest.exists():
    v1_size = v1_manifest.stat().st_size / 1024
    v2_nodes_size = sum(
        f.stat().st_size for f in (TARGET / "metadata" / "parse").rglob("*.parquet")
    ) / 1024
    ratio = v1_size / v2_nodes_size
    print(f"\n=== Artifact size comparison ===")
    print(f"  manifest.json   (v1): {v1_size:>8.1f} KB")
    print(f"  metadata/*.parquet (v2): {v2_nodes_size:>8.1f} KB")
    print(f"  Parquet is {ratio:.1f}x smaller")
