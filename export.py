#!/usr/bin/env python3
"""
BharatEF Export Script
Generates the open-source data files from the PostgreSQL database
for distribution on GitHub and as API data source.

Outputs:
  exports/bharatef_factors.json     — Full factor library (JSON)
  exports/bharatef_factors.csv      — Full factor library (CSV)
  exports/bharatef_factors_v1.0.0.json  — Versioned snapshot
  exports/bharatef_summary.json     — Coverage summary
  exports/bharatef_grid_factors.csv — Grid electricity only (convenience)
  exports/bharatef_freight.csv      — Freight factors only (convenience)

Run:
  pip install psycopg2-binary
  python export.py --db-url postgresql://localhost/bharatef

Or without DB (uses embedded seed data for CI/distribution):
  python export.py --from-seed
"""

import argparse
import csv
import json
import os
import sys
from datetime import datetime
from pathlib import Path

# Try pandas for parquet export (optional)
try:
    import pandas as pd
    HAS_PANDAS = True
except ImportError:
    HAS_PANDAS = False

# Try psycopg2 for DB export
try:
    import psycopg2
    import psycopg2.extras
    HAS_PSYCOPG2 = True
except ImportError:
    HAS_PSYCOPG2 = False


OUTPUT_DIR = Path(__file__).parent.parent / "exports"
VERSION = "v1.0.0"

FACTOR_FIELDS = [
    "factor_id", "scope3_category", "category_name", "upstream_downstream",
    "activity_type", "activity_description", "sector_tag", "nic_code",
    "geography", "geo_name", "geo_type", "geo_specificity",
    "ef_value", "ef_unit", "activity_unit",
    "co2_factor", "ch4_factor", "n2o_factor",
    "gwp_version", "gwp_co2", "gwp_ch4", "gwp_n2o",
    "methodology", "uncertainty_pct", "uncertainty_low", "uncertainty_high",
    "uncertainty_grade", "primary_source", "primary_source_url",
    "primary_source_year", "secondary_source", "derivation_note",
    "valid_from_year", "valid_to_year", "version_tag",
    "reviewed_by", "last_verified", "status",
]

DB_QUERY = """
SELECT
    ef.factor_id::text,
    ef.scope3_category,
    sc.category_name,
    sc.upstream_downstream,
    ef.activity_type,
    ef.activity_description,
    ef.sector_tag,
    ef.nic_code,
    ef.geography,
    ig.geo_name,
    ig.geo_type,
    ef.geo_specificity,
    ef.ef_value::float,
    ef.ef_unit,
    ef.activity_unit,
    ef.co2_factor::float,
    ef.ch4_factor::float,
    ef.n2o_factor::float,
    ef.gwp_version::text,
    ef.gwp_co2::float,
    ef.gwp_ch4::float,
    ef.gwp_n2o::float,
    ef.methodology::text,
    ef.uncertainty_pct::float,
    ef.uncertainty_low::float,
    ef.uncertainty_high::float,
    ef.uncertainty_grade::text,
    ef.primary_source,
    ef.primary_source_url,
    ef.primary_source_year,
    ef.secondary_source,
    ef.derivation_note,
    ef.valid_from_year,
    ef.valid_to_year,
    ef.version_tag,
    ef.reviewed_by,
    ef.last_verified::text,
    ef.status::text
FROM emission_factors ef
JOIN scope3_categories sc ON ef.scope3_category = sc.category_id
JOIN indian_geographies ig ON ef.geography = ig.geo_code
WHERE ef.status = 'active'
ORDER BY ef.scope3_category, ef.geography, ef.activity_type;
"""


def fetch_from_db(db_url: str) -> list[dict]:
    """Fetch all active factors from PostgreSQL."""
    if not HAS_PSYCOPG2:
        print("ERROR: psycopg2 not installed. Run: pip install psycopg2-binary")
        sys.exit(1)

    conn = psycopg2.connect(db_url)
    cur = conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor)
    cur.execute(DB_QUERY)
    rows = [dict(r) for r in cur.fetchall()]
    cur.close()
    conn.close()
    print(f"Fetched {len(rows)} factors from database.")
    return rows


def write_json(factors: list[dict], path: Path, pretty: bool = True) -> None:
    """Write factors to JSON with metadata envelope."""
    output = {
        "metadata": {
            "name": "BharatEF — India Emission Factor Engine",
            "version": VERSION,
            "license": "CC-BY 4.0",
            "citation": (
                f"BharatEF Core Team. BharatEF: India Emission Factor Engine, "
                f"{VERSION}. https://github.com/bharatef/bharatef-core. "
                f"Zenodo. [DOI to be assigned]"
            ),
            "gwp_basis": "IPCC AR6 GWP100",
            "methodology": "GHG Protocol Corporate Value Chain (Scope 3) Standard",
            "generated_at": datetime.utcnow().isoformat() + "Z",
            "factor_count": len(factors),
            "categories_covered": sorted(
                set(str(f["scope3_category"]) for f in factors)
            ),
            "geographies_covered": sorted(set(f["geography"] for f in factors)),
            "urls": {
                "github": "https://github.com/bharatef/bharatef-core",
                "api": "https://api.bharatef.in",
                "docs": "https://docs.bharatef.in",
            },
        },
        "factors": factors,
    }
    with open(path, "w", encoding="utf-8") as f:
        if pretty:
            json.dump(output, f, indent=2, default=str, ensure_ascii=False)
        else:
            json.dump(output, f, default=str, ensure_ascii=False)
    print(f"  JSON written: {path} ({os.path.getsize(path) / 1024:.1f} KB)")


def write_csv(factors: list[dict], path: Path) -> None:
    """Write factors to CSV."""
    if not factors:
        return
    fieldnames = [k for k in factors[0].keys()]
    with open(path, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(factors)
    print(f"  CSV written: {path} ({os.path.getsize(path) / 1024:.1f} KB)")


def write_parquet(factors: list[dict], path: Path) -> None:
    """Write factors to Parquet (requires pandas + pyarrow)."""
    if not HAS_PANDAS:
        print("  Skipping Parquet: pandas not installed.")
        return
    try:
        df = pd.DataFrame(factors)
        df.to_parquet(path, index=False, compression="snappy")
        print(f"  Parquet written: {path} ({os.path.getsize(path) / 1024:.1f} KB)")
    except Exception as e:
        print(f"  Parquet failed: {e}")


def write_summary(factors: list[dict], path: Path) -> None:
    """Write a coverage summary JSON."""
    by_cat: dict[int, dict] = {}
    for f in factors:
        cat = f["scope3_category"]
        if cat not in by_cat:
            by_cat[cat] = {
                "category_id": cat,
                "category_name": f["category_name"],
                "upstream_downstream": f["upstream_downstream"],
                "total_factors": 0,
                "national_factors": 0,
                "state_factors": 0,
                "sectors": set(),
                "grade_a": 0,
                "grade_b": 0,
                "grade_c": 0,
                "methodologies": set(),
            }
        by_cat[cat]["total_factors"] += 1
        if f["geography"] == "IND":
            by_cat[cat]["national_factors"] += 1
        else:
            by_cat[cat]["state_factors"] += 1
        by_cat[cat]["sectors"].add(f["sector_tag"])
        by_cat[cat][f"grade_{f['uncertainty_grade'].lower()}"] += 1
        by_cat[cat]["methodologies"].add(f["methodology"])

    # Serialise sets
    summary_list = []
    for cat in sorted(by_cat.keys()):
        d = by_cat[cat].copy()
        d["sectors"] = sorted(d["sectors"])
        d["sector_count"] = len(d["sectors"])
        d["methodologies"] = sorted(d["methodologies"])
        summary_list.append(d)

    output = {
        "version": VERSION,
        "generated_at": datetime.utcnow().isoformat() + "Z",
        "total_factors": len(factors),
        "categories": summary_list,
    }
    with open(path, "w", encoding="utf-8") as f:
        json.dump(output, f, indent=2, default=str)
    print(f"  Summary written: {path}")


def main():
    parser = argparse.ArgumentParser(
        description="BharatEF Export — generate open-source data files"
    )
    parser.add_argument(
        "--db-url",
        help="PostgreSQL connection URL (e.g. postgresql://localhost/bharatef)",
        default=os.environ.get("BHARATEF_DB_URL"),
    )
    parser.add_argument(
        "--output-dir",
        help="Output directory for exported files",
        default=str(OUTPUT_DIR),
    )
    parser.add_argument(
        "--formats",
        nargs="+",
        choices=["json", "csv", "parquet", "all"],
        default=["all"],
        help="Output formats to generate",
    )
    args = parser.parse_args()

    if not args.db_url:
        print(
            "ERROR: --db-url required or set BHARATEF_DB_URL environment variable.\n"
            "Example: python export.py --db-url postgresql://localhost/bharatef"
        )
        sys.exit(1)

    output_dir = Path(args.output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    print(f"\nBharatEF Export Tool {VERSION}")
    print(f"Output directory: {output_dir}\n")

    # Fetch factors
    print("Fetching factors from database...")
    factors = fetch_from_db(args.db_url)

    do_all = "all" in args.formats
    formats = args.formats

    print("\nGenerating output files...")

    # Full library
    if do_all or "json" in formats:
        write_json(factors, output_dir / "bharatef_factors.json")
        write_json(
            factors,
            output_dir / f"bharatef_factors_{VERSION}.json",
            pretty=False,
        )

    if do_all or "csv" in formats:
        write_csv(factors, output_dir / "bharatef_factors.csv")

    if do_all or "parquet" in formats:
        write_parquet(factors, output_dir / "bharatef_factors.parquet")

    # Convenience subsets
    grid_factors = [
        f for f in factors
        if "grid electricity" in f["activity_type"].lower()
        or ("electricity" in f["activity_type"].lower() and f["scope3_category"] == 3)
    ]
    write_csv(grid_factors, output_dir / "bharatef_grid_factors.csv")

    freight_factors = [
        f for f in factors
        if f["scope3_category"] in (4, 9)
        or "logistics" in f["sector_tag"].lower()
    ]
    write_csv(freight_factors, output_dir / "bharatef_freight_factors.csv")

    cat1_factors = [f for f in factors if f["scope3_category"] == 1]
    write_csv(cat1_factors, output_dir / "bharatef_purchased_goods.csv")

    # Summary
    write_summary(factors, output_dir / "bharatef_summary.json")

    print(f"\n✓ Export complete. {len(factors)} factors exported to {output_dir}/")
    print(
        "\nNext steps:\n"
        "  1. Review bharatef_summary.json for coverage\n"
        "  2. Tag GitHub release and upload to Zenodo for DOI\n"
        "  3. Update bharatef_factors.json in the Python SDK data/ directory\n"
        "  4. Deploy to api.bharatef.in"
    )


if __name__ == "__main__":
    main()
