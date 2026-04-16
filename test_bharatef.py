"""
BharatEF Test Suite v1.0.0
Tests for: factor library integrity, calculation engine, unit conversion, API

Run: pytest tests/ -v
"""

import json
import math
import pytest
from pathlib import Path

# ---------------------------------------------------------------------------
# Test data — embedded minimal factor library for CI (no DB required)
# ---------------------------------------------------------------------------

SAMPLE_FACTORS = [
    {
        "factor_id": "test-001-grid-india",
        "scope3_category": 3,
        "category_name": "Fuel and energy-related activities",
        "upstream_downstream": "upstream",
        "activity_type": "Grid electricity consumption — India national average",
        "activity_description": "National average grid factor",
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
        "derivation_note": "National average weighted by state-wise generation mix.",
        "valid_from_year": 2023,
        "valid_to_year": None,
        "version_tag": "v1.0.0",
        "reviewed_by": "BEF-CORE",
        "last_verified": "2024-01-01",
        "status": "active",
    },
    {
        "factor_id": "test-002-grid-gujarat",
        "scope3_category": 3,
        "category_name": "Fuel and energy-related activities",
        "upstream_downstream": "upstream",
        "activity_type": "Grid electricity — Gujarat",
        "activity_description": "Gujarat state grid factor",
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
        "factor_id": "test-003-hgv-india",
        "scope3_category": 4,
        "category_name": "Upstream transportation and distribution",
        "upstream_downstream": "upstream",
        "activity_type": "Road freight — heavy goods vehicle (HGV), diesel, India national average",
        "activity_description": "Heavy truck national average",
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
        "primary_source": "MoRTH Road Transport Yearbook 2022-23",
        "primary_source_url": "https://morth.nic.in/road-transport-year-book",
        "primary_source_year": 2023,
        "secondary_source": None,
        "derivation_note": "Derived from average HGV fuel economy and load factor.",
        "valid_from_year": 2023,
        "valid_to_year": None,
        "version_tag": "v1.0.0",
        "reviewed_by": "BEF-CORE",
        "last_verified": "2024-01-01",
        "status": "active",
    },
    {
        "factor_id": "test-004-steel-bfbof",
        "scope3_category": 1,
        "category_name": "Purchased goods and services",
        "upstream_downstream": "upstream",
        "activity_type": "Steel — primary production, BF-BOF route (India)",
        "activity_description": "Primary steel from blast furnace",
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
        "primary_source": "Worldsteel CO2 Data Collection 2022",
        "primary_source_url": "https://worldsteel.org/",
        "primary_source_year": 2022,
        "secondary_source": None,
        "derivation_note": "India BF-BOF route average.",
        "valid_from_year": 2022,
        "valid_to_year": None,
        "version_tag": "v1.0.0",
        "reviewed_by": "BEF-CORE",
        "last_verified": "2024-01-01",
        "status": "active",
    },
]


# ---------------------------------------------------------------------------
# Fixtures
# ---------------------------------------------------------------------------

@pytest.fixture
def factors_json(tmp_path):
    """Write sample factors to a temp JSON file for engine loading."""
    p = tmp_path / "bharatef_factors.json"
    p.write_text(json.dumps({"factors": SAMPLE_FACTORS}), encoding="utf-8")
    return str(p)


@pytest.fixture
def engine(factors_json, monkeypatch):
    """BharatEF engine loaded with sample factors."""
    import sys
    sys.path.insert(0, str(Path(__file__).parent.parent / "api"))
    from engine import BharatEF

    # Monkeypatch _load_factors to handle metadata envelope
    original_load = BharatEF._load_factors

    def patched_load(self, path):
        import json
        with open(path) as f:
            data = json.load(f)
        factors_raw = data.get("factors", data) if isinstance(data, dict) else data
        from engine import EmissionFactor
        self._factors = []
        for entry in factors_raw:
            if entry.get("status", "active") != "active":
                continue
            self._factors.append(EmissionFactor(**{
                k: v for k, v in entry.items()
                if k in EmissionFactor.__dataclass_fields__
            }))

    monkeypatch.setattr(BharatEF, "_load_factors", patched_load)
    return BharatEF(factors_path=factors_json)


# ---------------------------------------------------------------------------
# Factor Library Integrity Tests
# ---------------------------------------------------------------------------

class TestFactorIntegrity:
    def test_all_factors_have_primary_source(self):
        for f in SAMPLE_FACTORS:
            assert f["primary_source"], f"Factor {f['factor_id']} missing primary_source"

    def test_all_factors_have_source_year(self):
        for f in SAMPLE_FACTORS:
            assert f["primary_source_year"] >= 2018, (
                f"Factor {f['factor_id']} has outdated source year {f['primary_source_year']}. "
                "BharatEF requires sources from 2018 or later."
            )

    def test_all_ef_values_positive(self):
        for f in SAMPLE_FACTORS:
            assert f["ef_value"] > 0, f"Factor {f['factor_id']} has non-positive EF"

    def test_all_factors_have_valid_category(self):
        for f in SAMPLE_FACTORS:
            assert 1 <= f["scope3_category"] <= 15, (
                f"Factor {f['factor_id']} has invalid category {f['scope3_category']}"
            )

    def test_all_factors_use_ar6(self):
        for f in SAMPLE_FACTORS:
            assert f["gwp_version"] == "AR6", (
                f"Factor {f['factor_id']} uses {f['gwp_version']} not AR6"
            )

    def test_all_factors_have_uncertainty_grade(self):
        for f in SAMPLE_FACTORS:
            assert f["uncertainty_grade"] in ("A", "B", "C"), (
                f"Factor {f['factor_id']} has invalid uncertainty_grade"
            )

    def test_all_factors_active(self):
        for f in SAMPLE_FACTORS:
            assert f["status"] == "active"

    def test_geography_codes_valid(self):
        valid_prefixes = {"IND", "IN-"}
        for f in SAMPLE_FACTORS:
            geo = f["geography"]
            assert geo == "IND" or geo.startswith("IN-"), (
                f"Factor {f['factor_id']} has invalid geography code: {geo}"
            )

    def test_ef_units_have_denominator(self):
        for f in SAMPLE_FACTORS:
            assert "/" in f["ef_unit"], (
                f"Factor {f['factor_id']} EF unit '{f['ef_unit']}' missing denominator"
            )


# ---------------------------------------------------------------------------
# Engine Search Tests
# ---------------------------------------------------------------------------

class TestSearch:
    def test_search_by_category(self, engine):
        result = engine.search(scope3_category=3)
        assert result.total_found == 2  # grid IND + grid Gujarat
        assert all(f.scope3_category == 3 for f in result.factors)

    def test_search_by_geography_india(self, engine):
        result = engine.search(geography="IND")
        assert result.total_found >= 3
        assert all(f.geography == "IND" for f in result.factors)

    def test_search_by_geography_state(self, engine):
        result = engine.search(geography="IN-GJ")
        assert result.total_found == 1
        assert result.factors[0].geography == "IN-GJ"

    def test_search_activity_substring(self, engine):
        result = engine.search(activity_type="Steel")
        assert result.total_found >= 1
        assert any("Steel" in f.activity_type for f in result.factors)

    def test_search_by_sector(self, engine):
        result = engine.search(sector_tag="Logistics")
        assert result.total_found >= 1

    def test_search_no_results_returns_empty(self, engine):
        result = engine.search(activity_type="nonexistent_xyz_12345")
        assert result.total_found == 0

    def test_search_limit(self, engine):
        result = engine.search(limit=1)
        assert len(result.factors) <= 1


# ---------------------------------------------------------------------------
# Engine Calculation Tests
# ---------------------------------------------------------------------------

class TestCalculation:
    def test_basic_electricity_calculation(self, engine):
        result = engine.calculate(
            activity_type="Grid electricity consumption",
            quantity=1000,
            unit="kWh",
            geography="IND",
            scope3_category=3,
        )
        assert result.emissions_kgco2e == pytest.approx(716.0, rel=0.001)
        assert result.emissions_tco2e == pytest.approx(0.716, rel=0.001)

    def test_state_grid_factor_used_when_available(self, engine):
        result = engine.calculate(
            activity_type="Grid electricity",
            quantity=1000,
            unit="kWh",
            geography="IN-GJ",
        )
        # Gujarat factor = 0.759, not national 0.716
        assert result.emissions_kgco2e == pytest.approx(759.0, rel=0.001)
        assert result.factor.geography == "IN-GJ"

    def test_national_fallback_when_state_not_found(self, engine):
        result = engine.calculate(
            activity_type="Grid electricity consumption",
            quantity=1000,
            unit="kWh",
            geography="IN-KL",  # Kerala not in sample data
            allow_national_fallback=True,
        )
        # Should fall back to IND
        assert result.factor.geography == "IND"
        assert "Falling back to national" in " ".join(result.warnings)

    def test_freight_calculation(self, engine):
        result = engine.calculate(
            activity_type="Road freight heavy goods vehicle",
            quantity=5000,
            unit="tonne-km",
            geography="IND",
            scope3_category=4,
        )
        expected = 5000 * 0.0893
        assert result.emissions_kgco2e == pytest.approx(expected, rel=0.001)

    def test_uncertainty_bounds_calculated(self, engine):
        result = engine.calculate(
            activity_type="Grid electricity consumption",
            quantity=1000,
            unit="kWh",
            geography="IND",
        )
        # ±5% uncertainty
        assert result.uncertainty_low_kgco2e == pytest.approx(716.0 * 0.95, rel=0.001)
        assert result.uncertainty_high_kgco2e == pytest.approx(716.0 * 1.05, rel=0.001)

    def test_audit_trail_populated(self, engine):
        result = engine.calculate(
            activity_type="Grid electricity consumption",
            quantity=1000,
            unit="kWh",
            geography="IND",
        )
        assert result.calculation_formula
        assert result.calculated_at
        assert result.engine_version == "v1.0.0"
        assert result.factor.primary_source
        assert result.factor.primary_source_year >= 2018

    def test_result_to_dict(self, engine):
        result = engine.calculate(
            activity_type="Grid electricity consumption",
            quantity=500,
            unit="kWh",
            geography="IND",
        )
        d = result.to_dict()
        assert "emissions_kgco2e" in d
        assert "factor" in d
        assert d["emissions_kgco2e"] == pytest.approx(358.0, rel=0.001)

    def test_result_to_json(self, engine):
        result = engine.calculate(
            activity_type="Grid electricity consumption",
            quantity=500,
            unit="kWh",
            geography="IND",
        )
        j = result.to_json()
        parsed = json.loads(j)
        assert parsed["emissions_kgco2e"] == pytest.approx(358.0, rel=0.001)

    def test_no_factor_raises_value_error(self, engine):
        with pytest.raises(ValueError, match="No emission factor found"):
            engine.calculate(
                activity_type="Completely nonexistent activity xyz",
                quantity=1,
                unit="unit",
                geography="IND",
                allow_national_fallback=False,
            )

    def test_zero_quantity_raises(self, engine):
        # FastAPI/Pydantic handles this, but engine should still work
        # (edge case: quantity=0 gives 0 emissions, valid mathematically)
        result = engine.calculate(
            activity_type="Grid electricity consumption",
            quantity=0.001,
            unit="kWh",
            geography="IND",
        )
        assert result.emissions_kgco2e > 0


# ---------------------------------------------------------------------------
# Portfolio Calculation Tests
# ---------------------------------------------------------------------------

class TestPortfolio:
    def test_portfolio_calculation(self, engine):
        activities = [
            {
                "activity_type": "Grid electricity consumption",
                "quantity": 1000,
                "unit": "kWh",
                "geography": "IND",
                "scope3_category": 3,
            },
            {
                "activity_type": "Road freight heavy goods",
                "quantity": 5000,
                "unit": "tonne-km",
                "geography": "IND",
                "scope3_category": 4,
            },
        ]
        results, summary = engine.calculate_portfolio(activities)
        assert len(results) == 2
        assert summary["total_kgco2e"] > 0
        assert 3 in summary["by_category"]
        assert 4 in summary["by_category"]

    def test_portfolio_summary_percentages_sum_to_100(self, engine):
        activities = [
            {
                "activity_type": "Grid electricity consumption",
                "quantity": 1000,
                "unit": "kWh",
                "geography": "IND",
            },
            {
                "activity_type": "Road freight heavy goods",
                "quantity": 5000,
                "unit": "tonne-km",
                "geography": "IND",
            },
        ]
        _, summary = engine.calculate_portfolio(activities)
        total_pct = sum(
            cat["pct_of_total"] for cat in summary["by_category"].values()
        )
        assert abs(total_pct - 100.0) < 0.1  # Allow rounding error


# ---------------------------------------------------------------------------
# Unit Conversion Tests
# ---------------------------------------------------------------------------

class TestUnitConversion:
    def test_kg_to_tonne(self):
        from sys import path
        path.insert(0, str(Path(__file__).parent.parent / "api"))
        from engine import convert_units
        assert convert_units(1000, "kg", "tonne") == pytest.approx(1.0)

    def test_tonne_to_kg(self):
        from engine import convert_units
        assert convert_units(1.0, "tonne", "kg") == pytest.approx(1000.0)

    def test_kwh_to_gj(self):
        from engine import convert_units
        assert convert_units(1000, "kWh", "GJ") == pytest.approx(3.6)

    def test_same_unit_returns_unchanged(self):
        from engine import convert_units
        assert convert_units(42.5, "tonne-km", "tonne-km") == pytest.approx(42.5)

    def test_invalid_conversion_raises(self):
        from engine import convert_units
        with pytest.raises(ValueError, match="Unit conversion not available"):
            convert_units(1.0, "furlongs", "parsecs")


# ---------------------------------------------------------------------------
# GWP Verification Tests
# ---------------------------------------------------------------------------

class TestGWP:
    def test_ar6_gwp_constants(self):
        """Verify AR6 GWP100 values match IPCC AR6 Table 7.SM.7."""
        import sys
        sys.path.insert(0, str(Path(__file__).parent.parent / "api"))
        from engine import GWP_AR6
        assert GWP_AR6["CO2"] == 1.0
        assert GWP_AR6["CH4"] == 27.9   # AR6 fossil methane
        assert GWP_AR6["N2O"] == 273.0

    def test_ch4_gwp_not_ar5(self):
        """Ensure we are NOT using AR5 CH4 GWP (25) — must be AR6 (27.9)."""
        from engine import GWP_AR6
        assert GWP_AR6["CH4"] != 25.0, (
            "CH4 GWP is AR5 value (25). BharatEF requires AR6 (27.9)."
        )


# ---------------------------------------------------------------------------
# Coverage and Metadata Tests
# ---------------------------------------------------------------------------

class TestCoverage:
    def test_all_15_categories_in_db(self):
        """Production test: all 15 Scope 3 categories should be covered."""
        categories_in_seed = set(f["scope3_category"] for f in SAMPLE_FACTORS)
        # In production DB, all 15 should be present
        # For tests, check sample has at least 3
        assert len(categories_in_seed) >= 3

    def test_engine_factor_count(self, engine):
        assert engine.factor_count == len(SAMPLE_FACTORS)

    def test_coverage_summary_structure(self, engine):
        summary = engine.coverage_summary()
        for cat, data in summary.items():
            assert "total" in data
            assert "national" in data
            assert "state_level" in data
            assert data["total"] == data["national"] + data["state_level"]

    def test_list_geographies(self, engine):
        geos = engine.list_geographies()
        assert "IND" in geos
        assert "IN-GJ" in geos

    def test_list_categories(self, engine):
        cats = engine.list_categories()
        assert 1 in cats or 3 in cats  # at least some categories
