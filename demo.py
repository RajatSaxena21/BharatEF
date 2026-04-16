"""
BharatEF Demo Runner
====================
Run this file directly to see the engine in action.

  python demo.py

This works standalone — no database, no API, no install needed.
It loads the embedded sample factors and runs real calculations.
"""

import json
import sys
import os

# Make engine.py importable — handles both flat and subfolder layouts
_here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, _here)
sys.path.insert(0, os.path.join(_here, "api"))  # if running from project root

# ── Inline sample factor library (no DB needed for demo) ──────────────────────

SAMPLE_FACTORS = [
    {
        "factor_id": "bef-grid-ind-001",
        "scope3_category": 3,
        "category_name": "Fuel and energy-related activities",
        "upstream_downstream": "upstream",
        "activity_type": "Grid electricity consumption — India national average",
        "activity_description": "National average grid EF. Use when state is unknown.",
        "sector_tag": "General",
        "nic_code": None,
        "geography": "IND",
        "geo_name": "India (National)",
        "geo_type": "national",
        "geo_specificity": "national",
        "ef_value": 0.716,
        "ef_unit": "kgCO2e/kWh",
        "activity_unit": "kWh",
        "co2_factor": 0.708,
        "ch4_factor": 0.0000018,
        "n2o_factor": 0.0000032,
        "gwp_version": "AR6",
        "gwp_co2": 1.0,
        "gwp_ch4": 27.9,
        "gwp_n2o": 273.0,
        "methodology": "activity-based",
        "uncertainty_pct": 5.0,
        "uncertainty_low": None,
        "uncertainty_high": None,
        "uncertainty_grade": "B",
        "primary_source": "CEA CO2 Baseline Database Version 18.0, 2024",
        "primary_source_url": "https://cea.nic.in/annual-co2-emission-factor/",
        "primary_source_year": 2024,
        "secondary_source": None,
        "derivation_note": "National average weighted by state-wise generation mix. AR6 GWP100.",
        "valid_from_year": 2023,
        "valid_to_year": None,
        "version_tag": "v1.0.0",
        "reviewed_by": "BEF-CORE",
        "last_verified": "2024-01-01",
        "status": "active",
    },
    {
        "factor_id": "bef-grid-gj-001",
        "scope3_category": 3,
        "category_name": "Fuel and energy-related activities",
        "upstream_downstream": "upstream",
        "activity_type": "Grid electricity — Gujarat",
        "activity_description": "Gujarat state-level grid EF. Higher than national due to coal-heavy mix.",
        "sector_tag": "General",
        "nic_code": None,
        "geography": "IN-GJ",
        "geo_name": "Gujarat",
        "geo_type": "state",
        "geo_specificity": "state",
        "ef_value": 0.759,
        "ef_unit": "kgCO2e/kWh",
        "activity_unit": "kWh",
        "co2_factor": 0.751,
        "ch4_factor": 0.0000018,
        "n2o_factor": 0.0000032,
        "gwp_version": "AR6",
        "gwp_co2": 1.0,
        "gwp_ch4": 27.9,
        "gwp_n2o": 273.0,
        "methodology": "activity-based",
        "uncertainty_pct": 6.0,
        "uncertainty_low": None,
        "uncertainty_high": None,
        "uncertainty_grade": "B",
        "primary_source": "CEA CO2 Baseline Database Version 18.0, 2024",
        "primary_source_url": "https://cea.nic.in/annual-co2-emission-factor/",
        "primary_source_year": 2024,
        "secondary_source": None,
        "derivation_note": None,
        "valid_from_year": 2023,
        "valid_to_year": None,
        "version_tag": "v1.0.0",
        "reviewed_by": "BEF-CORE",
        "last_verified": "2024-01-01",
        "status": "active",
    },
    {
        "factor_id": "bef-grid-mh-001",
        "scope3_category": 3,
        "category_name": "Fuel and energy-related activities",
        "upstream_downstream": "upstream",
        "activity_type": "Grid electricity — Maharashtra",
        "activity_description": "Maharashtra state-level grid EF.",
        "sector_tag": "General",
        "nic_code": None,
        "geography": "IN-MH",
        "geo_name": "Maharashtra",
        "geo_type": "state",
        "geo_specificity": "state",
        "ef_value": 0.738,
        "ef_unit": "kgCO2e/kWh",
        "activity_unit": "kWh",
        "co2_factor": 0.730,
        "ch4_factor": 0.0000018,
        "n2o_factor": 0.0000032,
        "gwp_version": "AR6",
        "gwp_co2": 1.0,
        "gwp_ch4": 27.9,
        "gwp_n2o": 273.0,
        "methodology": "activity-based",
        "uncertainty_pct": 6.0,
        "uncertainty_low": None,
        "uncertainty_high": None,
        "uncertainty_grade": "B",
        "primary_source": "CEA CO2 Baseline Database Version 18.0, 2024",
        "primary_source_url": "https://cea.nic.in/annual-co2-emission-factor/",
        "primary_source_year": 2024,
        "secondary_source": None,
        "derivation_note": None,
        "valid_from_year": 2023,
        "valid_to_year": None,
        "version_tag": "v1.0.0",
        "reviewed_by": "BEF-CORE",
        "last_verified": "2024-01-01",
        "status": "active",
    },
    {
        "factor_id": "bef-road-hgv-ind-001",
        "scope3_category": 4,
        "category_name": "Upstream transportation and distribution",
        "upstream_downstream": "upstream",
        "activity_type": "Road freight — heavy goods vehicle (HGV), diesel, India national average",
        "activity_description": "Articulated truck >16.2t GVW. Most common inter-city freight mode.",
        "sector_tag": "Logistics - Road",
        "nic_code": "492",
        "geography": "IND",
        "geo_name": "India (National)",
        "geo_type": "national",
        "geo_specificity": "national",
        "ef_value": 0.0893,
        "ef_unit": "kgCO2e/tonne-km",
        "activity_unit": "tonne-km",
        "co2_factor": 0.0885,
        "ch4_factor": None,
        "n2o_factor": None,
        "gwp_version": "AR6",
        "gwp_co2": 1.0,
        "gwp_ch4": 27.9,
        "gwp_n2o": 273.0,
        "methodology": "activity-based",
        "uncertainty_pct": 12.0,
        "uncertainty_low": None,
        "uncertainty_high": None,
        "uncertainty_grade": "B",
        "primary_source": "MoRTH Road Transport Yearbook 2022-23; ARAI Vehicle Fuel Economy Study 2022",
        "primary_source_url": "https://morth.nic.in/road-transport-year-book",
        "primary_source_year": 2023,
        "secondary_source": None,
        "derivation_note": "Average HGV fuel economy 3.5 km/l; load factor 65%; diesel 2.68 kgCO2e/l.",
        "valid_from_year": 2023,
        "valid_to_year": None,
        "version_tag": "v1.0.0",
        "reviewed_by": "BEF-CORE",
        "last_verified": "2024-01-01",
        "status": "active",
    },
    {
        "factor_id": "bef-rail-blend-ind-001",
        "scope3_category": 4,
        "category_name": "Upstream transportation and distribution",
        "upstream_downstream": "upstream",
        "activity_type": "Rail freight — Indian Railways average (blended diesel + electric)",
        "activity_description": "Average across IR network. ~65% electric, ~35% diesel.",
        "sector_tag": "Logistics - Rail",
        "nic_code": "491",
        "geography": "IND",
        "geo_name": "India (National)",
        "geo_type": "national",
        "geo_specificity": "national",
        "ef_value": 0.0214,
        "ef_unit": "kgCO2e/tonne-km",
        "activity_unit": "tonne-km",
        "co2_factor": 0.0210,
        "ch4_factor": None,
        "n2o_factor": None,
        "gwp_version": "AR6",
        "gwp_co2": 1.0,
        "gwp_ch4": 27.9,
        "gwp_n2o": 273.0,
        "methodology": "activity-based",
        "uncertainty_pct": 8.0,
        "uncertainty_low": None,
        "uncertainty_high": None,
        "uncertainty_grade": "B",
        "primary_source": "Indian Railways Annual Statistical Statement 2022-23; CEA CO2 Baseline 2024",
        "primary_source_url": "https://indianrailways.gov.in/",
        "primary_source_year": 2023,
        "secondary_source": None,
        "derivation_note": "Blended: 65% electric × 0.0171 + 35% diesel × 0.0273 = 0.0214.",
        "valid_from_year": 2023,
        "valid_to_year": None,
        "version_tag": "v1.0.0",
        "reviewed_by": "BEF-CORE",
        "last_verified": "2024-01-01",
        "status": "active",
    },
    {
        "factor_id": "bef-steel-bfbof-ind-001",
        "scope3_category": 1,
        "category_name": "Purchased goods and services",
        "upstream_downstream": "upstream",
        "activity_type": "Steel — primary production, BF-BOF route (India)",
        "activity_description": "Hot-rolled coil / primary steel from blast furnace. Most common in India.",
        "sector_tag": "Manufacturing - Steel",
        "nic_code": "241",
        "geography": "IND",
        "geo_name": "India (National)",
        "geo_type": "national",
        "geo_specificity": "national",
        "ef_value": 2.35,
        "ef_unit": "kgCO2e/kg",
        "activity_unit": "kg",
        "co2_factor": 2.30,
        "ch4_factor": None,
        "n2o_factor": None,
        "gwp_version": "AR6",
        "gwp_co2": 1.0,
        "gwp_ch4": 27.9,
        "gwp_n2o": 273.0,
        "methodology": "activity-based",
        "uncertainty_pct": 18.0,
        "uncertainty_low": None,
        "uncertainty_high": None,
        "uncertainty_grade": "B",
        "primary_source": "Worldsteel CO2 Data Collection 2022; Journal of Cleaner Production Vol.380, 2023",
        "primary_source_url": "https://worldsteel.org/",
        "primary_source_year": 2022,
        "secondary_source": None,
        "derivation_note": "India BF-BOF average. Includes coking coal upstream, iron ore mining, pelletising.",
        "valid_from_year": 2022,
        "valid_to_year": None,
        "version_tag": "v1.0.0",
        "reviewed_by": "BEF-CORE",
        "last_verified": "2024-01-01",
        "status": "active",
    },
    {
        "factor_id": "bef-cement-opc-ind-001",
        "scope3_category": 1,
        "category_name": "Purchased goods and services",
        "upstream_downstream": "upstream",
        "activity_type": "Cement — OPC (Ordinary Portland Cement), India average",
        "activity_description": "General Portland cement. Process CO2 + fuel + electricity.",
        "sector_tag": "Manufacturing - Cement",
        "nic_code": "239",
        "geography": "IND",
        "geo_name": "India (National)",
        "geo_type": "national",
        "geo_specificity": "national",
        "ef_value": 0.820,
        "ef_unit": "kgCO2e/kg",
        "activity_unit": "kg",
        "co2_factor": 0.810,
        "ch4_factor": None,
        "n2o_factor": None,
        "gwp_version": "AR6",
        "gwp_co2": 1.0,
        "gwp_ch4": 27.9,
        "gwp_n2o": 273.0,
        "methodology": "activity-based",
        "uncertainty_pct": 8.0,
        "uncertainty_low": None,
        "uncertainty_high": None,
        "uncertainty_grade": "A",
        "primary_source": "Cement Manufacturers Association India (CMA) Sustainability Report 2022-23",
        "primary_source_url": "https://www.cmaindia.org/",
        "primary_source_year": 2023,
        "secondary_source": None,
        "derivation_note": "Includes process CO2 from clinker calcination + fuel combustion + grid electricity.",
        "valid_from_year": 2022,
        "valid_to_year": None,
        "version_tag": "v1.0.0",
        "reviewed_by": "BEF-CORE",
        "last_verified": "2024-01-01",
        "status": "active",
    },
    {
        "factor_id": "bef-air-dom-eco-001",
        "scope3_category": 6,
        "category_name": "Business travel",
        "upstream_downstream": "upstream",
        "activity_type": "Business travel — air, domestic India economy class (average route)",
        "activity_description": "Short/medium domestic flights. Delhi-Mumbai representative.",
        "sector_tag": "General",
        "nic_code": "511",
        "geography": "IND",
        "geo_name": "India (National)",
        "geo_type": "national",
        "geo_specificity": "national",
        "ef_value": 0.2550,
        "ef_unit": "kgCO2e/passenger-km",
        "activity_unit": "passenger-km",
        "co2_factor": 0.0944,
        "ch4_factor": None,
        "n2o_factor": None,
        "gwp_version": "AR6",
        "gwp_co2": 1.0,
        "gwp_ch4": 27.9,
        "gwp_n2o": 273.0,
        "methodology": "activity-based",
        "uncertainty_pct": 12.0,
        "uncertainty_low": None,
        "uncertainty_high": None,
        "uncertainty_grade": "B",
        "primary_source": "ICAO Carbon Calculator Methodology v12 2023; DGCA Statistics 2022-23",
        "primary_source_url": "https://www.icao.int/environmental-protection/CarbonOffset/",
        "primary_source_year": 2023,
        "secondary_source": None,
        "derivation_note": "RFI multiplier 2.7 applied. Narrow-body A320/737 dominant. Load factor 83%.",
        "valid_from_year": 2023,
        "valid_to_year": None,
        "version_tag": "v1.0.0",
        "reviewed_by": "BEF-CORE",
        "last_verified": "2024-01-01",
        "status": "active",
    },
    {
        "factor_id": "bef-commute-2w-ind-001",
        "scope3_category": 7,
        "category_name": "Employee commuting",
        "upstream_downstream": "upstream",
        "activity_type": "Employee commuting — private two-wheeler, petrol (India)",
        "activity_description": "Motorcycle/scooter commute. Most common mode in Indian cities.",
        "sector_tag": "General",
        "nic_code": None,
        "geography": "IND",
        "geo_name": "India (National)",
        "geo_type": "national",
        "geo_specificity": "national",
        "ef_value": 0.0720,
        "ef_unit": "kgCO2e/passenger-km",
        "activity_unit": "passenger-km",
        "co2_factor": 0.0712,
        "ch4_factor": None,
        "n2o_factor": None,
        "gwp_version": "AR6",
        "gwp_co2": 1.0,
        "gwp_ch4": 27.9,
        "gwp_n2o": 273.0,
        "methodology": "activity-based",
        "uncertainty_pct": 15.0,
        "uncertainty_low": None,
        "uncertainty_high": None,
        "uncertainty_grade": "B",
        "primary_source": "ARAI Two-Wheeler CAFE 2022-23; MoRTH Road Transport Yearbook",
        "primary_source_url": "https://www.araiindia.com/",
        "primary_source_year": 2023,
        "secondary_source": None,
        "derivation_note": "Average 2W fuel economy 45 km/l. Petrol combustion 2.31 kgCO2e/l.",
        "valid_from_year": 2023,
        "valid_to_year": None,
        "version_tag": "v1.0.0",
        "reviewed_by": "BEF-CORE",
        "last_verified": "2024-01-01",
        "status": "active",
    },
    {
        "factor_id": "bef-waste-landfill-ind-001",
        "scope3_category": 5,
        "category_name": "Waste generated in operations",
        "upstream_downstream": "upstream",
        "activity_type": "Municipal solid waste — landfill disposal, India (open dump / uncontrolled)",
        "activity_description": "Waste to open dump. Most common waste treatment in India.",
        "sector_tag": "General",
        "nic_code": None,
        "geography": "IND",
        "geo_name": "India (National)",
        "geo_type": "national",
        "geo_specificity": "national",
        "ef_value": 0.590,
        "ef_unit": "kgCO2e/kg-waste",
        "activity_unit": "kg",
        "co2_factor": 0.030,
        "ch4_factor": 0.0200,
        "n2o_factor": None,
        "gwp_version": "AR6",
        "gwp_co2": 1.0,
        "gwp_ch4": 27.9,
        "gwp_n2o": 273.0,
        "methodology": "activity-based",
        "uncertainty_pct": 30.0,
        "uncertainty_low": None,
        "uncertainty_high": None,
        "uncertainty_grade": "B",
        "primary_source": "IPCC AR6 WG3; CPCB Solid Waste Management Annual Report 2021-22",
        "primary_source_url": "https://cpcb.nic.in/annual-reports/",
        "primary_source_year": 2022,
        "secondary_source": None,
        "derivation_note": "IPCC FOD model. India MCF=0.6. DOC=0.12. AR6 CH4 GWP=27.9.",
        "valid_from_year": 2022,
        "valid_to_year": None,
        "version_tag": "v1.0.0",
        "reviewed_by": "BEF-CORE",
        "last_verified": "2024-01-01",
        "status": "active",
    },
]


# ── Engine loader (no file needed — uses in-memory data) ──────────────────────

def load_engine_with_sample_data():
    """Load the BharatEF engine directly with embedded sample factors."""
    from engine import BharatEF, EmissionFactor

    ef = object.__new__(BharatEF)
    ef._factors = []
    for entry in SAMPLE_FACTORS:
        ef._factors.append(EmissionFactor(**{
            k: v for k, v in entry.items()
            if k in EmissionFactor.__dataclass_fields__
        }))
    return ef


# ── Demo ──────────────────────────────────────────────────────────────────────

def separator(title=""):
    width = 62
    if title:
        pad = (width - len(title) - 2) // 2
        print(f"\n{'─' * pad} {title} {'─' * pad}")
    else:
        print("─" * width)


def run_demo():
    print("\n" + "═" * 62)
    print("  BharatEF — India Emission Factor Engine  v1.0.0")
    print("  https://github.com/bharatef/bharatef-core")
    print("  License: CC-BY 4.0 | GWP Basis: IPCC AR6")
    print("═" * 62)

    ef = load_engine_with_sample_data()
    print(f"\n  Engine loaded. {ef.factor_count} factors available in this demo.")
    print("  (Full library has 150+ factors across all 15 categories.)\n")

    # ── Demo 1: Grid electricity ──────────────────────────────────────
    separator("Demo 1 — Grid electricity, Gujarat state")
    result = ef.calculate(
        activity_type="Grid electricity — Gujarat",
        quantity=50_000,
        unit="kWh",
        geography="IN-GJ",
        scope3_category=3,
    )
    print(result.summary())

    # ── Demo 2: Road freight ──────────────────────────────────────────
    separator("Demo 2 — Road freight, HGV, 500 tonne-km")
    result2 = ef.calculate(
        activity_type="Road freight heavy goods vehicle diesel",
        quantity=500,
        unit="tonne-km",
        geography="IND",
        scope3_category=4,
    )
    print(result2.summary())

    # ── Demo 3: Rail vs road comparison ──────────────────────────────
    separator("Demo 3 — Rail vs Road freight (same 10,000 tonne-km)")
    rail = ef.calculate(
        activity_type="Rail freight Indian Railways blended",
        quantity=10_000,
        unit="tonne-km",
        geography="IND",
        scope3_category=4,
    )
    road = ef.calculate(
        activity_type="Road freight heavy goods vehicle diesel",
        quantity=10_000,
        unit="tonne-km",
        geography="IND",
        scope3_category=4,
    )
    print(f"  Rail (Indian Railways blended): {rail.emissions_kgco2e:>10,.2f} kgCO₂e")
    print(f"  Road (HGV diesel):              {road.emissions_kgco2e:>10,.2f} kgCO₂e")
    print(f"  Road is {road.emissions_kgco2e / rail.emissions_kgco2e:.1f}× higher than rail")
    print(f"\n  Rail source : {rail.factor.primary_source[:65]}")
    print(f"  Road source : {road.factor.primary_source[:65]}")

    # ── Demo 4: Portfolio calculation ─────────────────────────────────
    separator("Demo 4 — Portfolio: Typical manufacturer Scope 3")
    activities = [
        {
            "label": "Purchased steel (500 tonnes BF-BOF)",
            "activity_type": "Steel primary production BF-BOF",
            "quantity": 500_000,   # 500 tonnes = 500,000 kg
            "unit": "kg",
            "geography": "IND",
            "scope3_category": 1,
        },
        {
            "label": "Grid electricity — Gujarat plant (2M kWh)",
            "activity_type": "Grid electricity — Gujarat",
            "quantity": 2_000_000,
            "unit": "kWh",
            "geography": "IN-GJ",
            "scope3_category": 3,
        },
        {
            "label": "Inbound road freight (100,000 tonne-km)",
            "activity_type": "Road freight heavy goods vehicle diesel",
            "quantity": 100_000,
            "unit": "tonne-km",
            "geography": "IND",
            "scope3_category": 4,
        },
        {
            "label": "Waste to landfill (10,000 kg)",
            "activity_type": "Municipal solid waste landfill disposal India",
            "quantity": 10_000,
            "unit": "kg",
            "geography": "IND",
            "scope3_category": 5,
        },
        {
            "label": "Business air travel (50,000 passenger-km domestic)",
            "activity_type": "Business travel air domestic India economy",
            "quantity": 50_000,
            "unit": "passenger-km",
            "geography": "IND",
            "scope3_category": 6,
        },
    ]

    results, summary = ef.calculate_portfolio(activities)

    print(f"\n  {'Activity':<45} {'kgCO₂e':>12}")
    print(f"  {'─'*45} {'─'*12}")
    for r in results:
        if r:
            label = r.activity_type_queried[:44]
            print(f"  {label:<45} {r.emissions_kgco2e:>12,.2f}")

    print(f"\n  {'─'*45} {'─'*12}")
    print(f"  {'TOTAL':45} {summary['total_kgco2e']:>12,.2f} kgCO₂e")
    print(f"  {'':45} {summary['total_tco2e']:>12,.4f} tCO₂e")

    print(f"\n  Breakdown by Scope 3 category:")
    for cat_id, cat_data in summary["by_category"].items():
        print(
            f"    Cat {cat_id:>2} — {cat_data['name'][:35]:<35} "
            f"{cat_data['tco2e']:>8.3f} tCO₂e  ({cat_data['pct_of_total']:>5.1f}%)"
        )

    # ── Demo 5: Search the library ────────────────────────────────────
    separator("Demo 5 — Search: all Category 3 factors")
    search_result = ef.search(scope3_category=3)
    print(f"\n  Found {search_result.total_found} factors for Category 3:\n")
    for f in search_result.factors:
        print(f"  [{f.geography:6}]  {f.ef_value:.3f} {f.ef_unit:<22}  {f.activity_type[:45]}")

    # ── Demo 6: JSON audit trail ──────────────────────────────────────
    separator("Demo 6 — Audit trail (JSON, for assurance providers)")
    result_audit = ef.calculate(
        activity_type="Grid electricity consumption India national",
        quantity=100_000,
        unit="kWh",
        geography="IND",
    )
    audit = {
        "inputs": {
            "activity": result_audit.activity_type_queried,
            "quantity": result_audit.quantity,
            "unit": result_audit.unit,
            "geography": result_audit.geography,
        },
        "outputs": {
            "emissions_kgco2e": result_audit.emissions_kgco2e,
            "emissions_tco2e": result_audit.emissions_tco2e,
            "uncertainty_low": result_audit.uncertainty_low_kgco2e,
            "uncertainty_high": result_audit.uncertainty_high_kgco2e,
        },
        "factor_used": {
            "id": result_audit.factor.factor_id,
            "ef_value": result_audit.factor.ef_value,
            "ef_unit": result_audit.factor.ef_unit,
            "source": result_audit.factor.primary_source,
            "source_year": result_audit.factor.primary_source_year,
            "gwp_basis": result_audit.factor.gwp_version,
            "uncertainty_grade": result_audit.factor.uncertainty_grade,
            "version_tag": result_audit.factor.version_tag,
        },
        "formula": result_audit.calculation_formula,
        "calculated_at": result_audit.calculated_at,
        "engine_version": result_audit.engine_version,
        "warnings": result_audit.warnings,
    }
    print(json.dumps(audit, indent=2))

    separator()
    print("\n  All demos complete.")
    print("  ─")
    print("  To use in your own code:")
    print("    from engine import BharatEF")
    print("    ef = BharatEF(factors_path='path/to/bharatef_factors.json')")
    print("    result = ef.calculate('Grid electricity — Gujarat', 50000, 'kWh', 'IN-GJ')")
    print()
    print("  API server:")
    print("    pip install fastapi uvicorn")
    print("    uvicorn api_server:app --reload")
    print()
    print("  Full documentation: https://docs.bharatef.in")
    print("  GitHub: https://github.com/bharatef/bharatef-core\n")


if __name__ == "__main__":
    run_demo()
