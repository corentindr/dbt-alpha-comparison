#!/usr/bin/env python3
"""
Benchmark dbt parse time between v1 and v2.

Usage:
    python benchmarks/benchmark_parse.py [--runs N] [--version v1|v2|both]

Requires both environments to be set up first:
    make setup
"""

import argparse
import json
import os
import statistics
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).parent.parent
PROJECT_DIR = ROOT / "dbt_project"
RESULTS_DIR = ROOT / "benchmarks" / "results"

DBT_EXECUTABLES = {
    "v1": ROOT / "envs" / "v1" / ".venv" / "bin" / "dbt",
    "v2": ROOT / "envs" / "v2" / ".venv" / "bin" / "dbt",
}


def check_env(version: str) -> None:
    exe = DBT_EXECUTABLES[version]
    if not exe.exists():
        print(f"ERROR: {version} environment not found at {exe}")
        print(f"Run: uv sync --project envs/{version}")
        sys.exit(1)


def get_dbt_version(version: str) -> str:
    result = subprocess.run(
        [str(DBT_EXECUTABLES[version]), "--version"],
        capture_output=True, text=True,
    )
    for line in result.stdout.splitlines():
        if "core" in line.lower():
            return line.strip()
    return result.stdout.strip().splitlines()[0] if result.stdout else "unknown"


def run_parse_once(version: str) -> tuple[float, bool]:
    """Run dbt parse once and return (wall_clock_seconds, success)."""
    exe = str(DBT_EXECUTABLES[version])
    cmd = [
        exe, "parse",
        "--project-dir", str(PROJECT_DIR),
        "--profiles-dir", str(PROJECT_DIR),
        "--no-partial-parse",
    ]
    # v2 removed --no-partial-parse; strip it if needed
    start = time.perf_counter()
    result = subprocess.run(cmd, capture_output=True, text=True)
    elapsed = time.perf_counter() - start

    if result.returncode != 0:
        # Retry without --no-partial-parse (v2 removed that flag)
        cmd_no_flag = [e for e in cmd if e != "--no-partial-parse"]
        start = time.perf_counter()
        result = subprocess.run(cmd_no_flag, capture_output=True, text=True)
        elapsed = time.perf_counter() - start

    return elapsed, result.returncode == 0


def clean_target() -> None:
    target_dir = PROJECT_DIR / "target"
    if target_dir.exists():
        for f in target_dir.iterdir():
            if f.is_file():
                f.unlink()


def benchmark(version: str, runs: int) -> list[float]:
    print(f"\n  dbt version: {get_dbt_version(version)}")
    times = []
    for i in range(runs):
        clean_target()
        elapsed, ok = run_parse_once(version)
        status = "OK" if ok else "FAIL"
        print(f"  Run {i + 1:2d}/{runs}: {elapsed:6.3f}s  [{status}]")
        if ok:
            times.append(elapsed)
    return times


def print_table(label: str, times: list[float]) -> None:
    if not times:
        print(f"  {label}: no successful runs")
        return
    mean = statistics.mean(times)
    median = statistics.median(times)
    stdev = statistics.stdev(times) if len(times) > 1 else 0.0
    print(
        f"  {label:<6} mean={mean:.3f}s  median={median:.3f}s  "
        f"stdev={stdev:.3f}s  min={min(times):.3f}s  max={max(times):.3f}s"
    )


def save_results(results: dict) -> None:
    RESULTS_DIR.mkdir(parents=True, exist_ok=True)
    ts = int(time.time())
    out = RESULTS_DIR / f"parse_benchmark_{ts}.json"
    out.write_text(json.dumps(results, indent=2))
    print(f"\n  Results saved to {out.relative_to(ROOT)}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Benchmark dbt parse time v1 vs v2")
    parser.add_argument("--runs", type=int, default=5, help="Number of parse runs per version")
    parser.add_argument(
        "--version", choices=["v1", "v2", "both"], default="both",
        help="Which version(s) to benchmark",
    )
    args = parser.parse_args()

    versions = ["v1", "v2"] if args.version == "both" else [args.version]
    for v in versions:
        check_env(v)

    print(f"Benchmarking dbt parse ({args.runs} runs per version)")
    print("=" * 60)

    all_times: dict[str, list[float]] = {}

    for v in versions:
        print(f"\n[{v.upper()}]")
        all_times[v] = benchmark(v, args.runs)

    print("\n" + "=" * 60)
    print("Summary")
    print("=" * 60)
    for v in versions:
        print_table(v, all_times[v])

    if "v1" in all_times and "v2" in all_times and all_times["v1"] and all_times["v2"]:
        speedup = statistics.mean(all_times["v1"]) / statistics.mean(all_times["v2"])
        direction = "faster" if speedup > 1 else "slower"
        print(f"\n  v2 is {abs(speedup):.2f}x {direction} than v1 (mean parse time)")

    save_results({
        "runs_requested": args.runs,
        "times": {v: all_times.get(v, []) for v in versions},
    })


if __name__ == "__main__":
    main()
