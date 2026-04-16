"""
BharatEF — India Emission Factor Engine
Core Calculation Engine v1.0.0

License: MIT
https://github.com/bharatef/bharatef-core

Usage:
    from bharatef import BharatEF
    ef = BharatEF()
    result = ef.calculate(
        activity_type="Road freight — heavy goods vehicle (HGV), diesel, India national average",
        quantity=1000,
        unit="tonne-km",
        geography="IND"
    )
    print(result.emissions_kgco2e)
"""

from __future__ import annotations

import json
import math
import os
import csv
from dataclasses import dataclass, field, asdict
from datetime import datetime
from pathlib import Path
from typing import Optional
from difflib import get_close_matches


# ---------------------------------------------------------------------------
# GWP100 Constants — IPCC AR6 (2021)
# ---------------------------------------------------------------------------

GWP_AR6 = {
    "CO2":  1.0,
    "CH4":  27.9,   # Fossil methane (AR6 WG1 Table 7.SM.7)
    "N2O":  273.0,
    "HFC134a": 1526.0,
    "HFC32":   771.0,
    "SF6":     25200.0,
}


# ---------------------------------------------------------------------------
# Data Classes
# ---------------------------------------------------------------------------

@dataclass
class EmissionFactor:
    """A single emission factor entry from the BharatEF library."""
    factor_id: str
    scope3_category: int
    category_name: str
    activity_type: str
    activity_description: Optional[str]
    sector_tag: str
    geography: str
    geo_name: str
    ef_value: float
    ef_unit: str
    activity_unit: str
    co2_factor: Optional[float]
    ch4_factor: Optional[float]
    n2o_factor: Optional[float]
    gwp_version: str
    methodology: str
    uncertainty_pct: Optional[float]
    uncertainty_grade: str           # A / B / C
    primary_source: str
    primary_source_year: int
    derivation_note: Optional[str]
    valid_from_year: int
    version_tag: str
    reviewed_by: Optional[str]
    last_verified: str


@dataclass
class CalculationResult:
    """Full output of a BharatEF calculation with complete audit trail."""
    # Inputs
    activity_type_queried: str
    quantity: float
    unit: str
    geography: str
    scope3_category: Optional[int]

    # Matched factor
    factor: EmissionFactor
    factor_matched: bool
    match_method: str               # "exact", "fuzzy", "fallback_national"

    # Output
    emissions_kgco2e: float
    emissions_tco2e: float
    uncertainty_low_kgco2e: Optional[float]
    uncertainty_high_kgco2e: Optional[float]

    # Audit
    calculation_formula: str
    calculated_at: str
    engine_version: str = "v1.0.0"
    warnings: list[str] = field(default_factory=list)

    def to_dict(self) -> dict:
        d = asdict(self)
        d["factor"] = asdict(self.factor)
        return d

    def to_json(self, indent: int = 2) -> str:
        return json.dumps(self.to_dict(), indent=indent, default=str)

    def summary(self) -> str:
        lines = [
            "─" * 60,
            "BharatEF Calculation Result",
            "─" * 60,
            f"Activity    : {self.activity_type_queried}",
            f"Quantity    : {self.quantity:,.4f} {self.unit}",
            f"Geography   : {self.geography}",
            f"",
            f"Matched EF  : {self.factor.activity_type}",
            f"EF Value    : {self.factor.ef_value} {self.factor.ef_unit}",
            f"Match method: {self.match_method}",
            f"",
            f"EMISSIONS   : {self.emissions_kgco2e:,.4f} kgCO₂e",
            f"            : {self.emissions_tco2e:,.6f} tCO₂e",
        ]
        if self.uncertainty_low_kgco2e and self.uncertainty_high_kgco2e:
            lines.append(
                f"Uncertainty : {self.uncertainty_low_kgco2e:,.2f} – "
                f"{self.uncertainty_high_kgco2e:,.2f} kgCO₂e "
                f"(±{self.factor.uncertainty_pct}%, Grade {self.factor.uncertainty_grade})"
            )
        lines += [
            f"",
            f"Source      : {self.factor.primary_source}",
            f"Source year : {self.factor.primary_source_year}",
            f"EF version  : {self.factor.version_tag}",
            f"GWP basis   : {self.factor.gwp_version}",
            f"Methodology : {self.factor.methodology}",
            f"Calculated  : {self.calculated_at}",
        ]
        if self.warnings:
            lines += ["", "⚠ Warnings:"]
            for w in self.warnings:
                lines.append(f"  · {w}")
        lines.append("─" * 60)
        return "\n".join(lines)


@dataclass
class FactorSearchResult:
    """Result from searching the factor library."""
    factors: list[EmissionFactor]
    query: dict
    total_found: int


# ---------------------------------------------------------------------------
# Unit Conversion Registry
# ---------------------------------------------------------------------------

UNIT_CONVERSIONS: dict[tuple[str, str], float] = {
    # Mass
    ("kg", "tonne"):    0.001,
    ("tonne", "kg"):    1000.0,
    ("g", "kg"):        0.001,
    ("kg", "g"):        1000.0,
    ("MT", "tonne"):    1.0,           # metric tonne = tonne
    ("tonnes", "tonne"): 1.0,
    # Volume
    ("litre", "m3"):    0.001,
    ("m3", "litre"):    1000.0,
    ("l", "litre"):     1.0,
    ("L", "litre"):     1.0,
    # Energy
    ("kWh", "GJ"):      0.0036,
    ("GJ", "kWh"):      277.778,
    ("MJ", "kWh"):      0.27778,
    ("kWh", "MJ"):      3.6,
    # Distance
    ("km", "mile"):     0.621371,
    ("mile", "km"):     1.60934,
    # Currency (base year 2023-24)
    ("INR", "1000 INR"): 0.001,
    ("1000 INR", "INR"): 1000.0,
    ("lakh INR", "INR"): 100000.0,
    ("crore INR", "INR"): 10000000.0,
    # Freight
    ("tonne-km", "tonne-km"): 1.0,
    ("ton-mile", "tonne-km"): 1.46,
    # Passenger
    ("passenger-km", "passenger-km"): 1.0,
    ("pass-km", "passenger-km"): 1.0,
    # Identities
    ("kgCO2e/kWh", "kgCO2e/kWh"): 1.0,
    ("room-night", "room-night"): 1.0,
    ("WFH-day", "WFH-day"): 1.0,
    ("unit", "unit"): 1.0,
    ("outlet", "outlet"): 1.0,
    ("delivery", "delivery"): 1.0,
    ("vehicle", "vehicle"): 1.0,
    ("vehicle-km", "vehicle-km"): 1.0,
}


def convert_units(quantity: float, from_unit: str, to_unit: str) -> float:
    """Convert quantity from one unit to another."""
    if from_unit == to_unit:
        return quantity
    key = (from_unit.strip(), to_unit.strip())
    if key in UNIT_CONVERSIONS:
        return quantity * UNIT_CONVERSIONS[key]
    raise ValueError(
        f"Unit conversion not available: {from_unit} → {to_unit}. "
        "Please convert manually or add to BharatEF unit registry."
    )


# ---------------------------------------------------------------------------
# Main Engine Class
# ---------------------------------------------------------------------------

class BharatEF:
    """
    BharatEF Calculation Engine.

    Loads the factor library from JSON (bundled with the package or
    from a custom path) and provides calculation and search methods.

    Example:
        ef = BharatEF()
        result = ef.calculate(
            activity_type="Grid electricity — Gujarat",
            quantity=50000,   # kWh consumed
            unit="kWh",
            geography="IN-GJ"
        )
        print(result.summary())
    """

    ENGINE_VERSION = "v1.0.0"

    def __init__(self, factors_path: Optional[str] = None):
        """
        Initialise the engine and load the factor library.

        Args:
            factors_path: Optional path to a custom factors JSON file.
                          Defaults to the bundled bharatef_factors.json.
        """
        if factors_path is None:
            factors_path = str(
                Path(__file__).parent / "data" / "bharatef_factors.json"
            )
        self._factors: list[EmissionFactor] = []
        self._load_factors(factors_path)

    def _load_factors(self, path: str) -> None:
        """Load factors from JSON file."""
        if not os.path.exists(path):
            raise FileNotFoundError(
                f"BharatEF factor library not found at: {path}\n"
                "Run `bharatef-export` to generate the data files, "
                "or provide a valid factors_path."
            )
        with open(path, "r", encoding="utf-8") as f:
            raw = json.load(f)
        for entry in raw:
            if entry.get("status", "active") != "active":
                continue
            self._factors.append(EmissionFactor(**{
                k: v for k, v in entry.items()
                if k in EmissionFactor.__dataclass_fields__
            }))

    @property
    def factor_count(self) -> int:
        return len(self._factors)

    # ------------------------------------------------------------------
    # Search
    # ------------------------------------------------------------------

    def search(
        self,
        activity_type: Optional[str] = None,
        scope3_category: Optional[int] = None,
        geography: Optional[str] = None,
        sector_tag: Optional[str] = None,
        methodology: Optional[str] = None,
        uncertainty_grade: Optional[str] = None,
        limit: int = 20,
    ) -> FactorSearchResult:
        """
        Search the factor library with optional filters.

        Returns a FactorSearchResult with matching EmissionFactor objects.
        """
        results = self._factors[:]

        if scope3_category is not None:
            results = [f for f in results if f.scope3_category == scope3_category]

        if geography is not None:
            results = [f for f in results if f.geography == geography]

        if sector_tag is not None:
            results = [f for f in results
                       if sector_tag.lower() in f.sector_tag.lower()]

        if methodology is not None:
            results = [f for f in results if f.methodology == methodology]

        if uncertainty_grade is not None:
            results = [f for f in results
                       if f.uncertainty_grade == uncertainty_grade.upper()]

        if activity_type is not None:
            # Try substring match first
            query_lower = activity_type.lower()
            subset = [f for f in results
                      if query_lower in f.activity_type.lower()]
            if not subset:
                # Fuzzy match on activity_type strings
                activity_types = [f.activity_type for f in results]
                close = get_close_matches(
                    activity_type, activity_types, n=10, cutoff=0.4
                )
                subset = [f for f in results if f.activity_type in close]
            results = subset

        total = len(results)
        return FactorSearchResult(
            factors=results[:limit],
            query={
                "activity_type": activity_type,
                "scope3_category": scope3_category,
                "geography": geography,
                "sector_tag": sector_tag,
                "methodology": methodology,
                "uncertainty_grade": uncertainty_grade,
            },
            total_found=total,
        )

    def get_factor_by_id(self, factor_id: str) -> Optional[EmissionFactor]:
        """Retrieve a single factor by its UUID."""
        for f in self._factors:
            if f.factor_id == factor_id:
                return f
        return None

    # ------------------------------------------------------------------
    # Calculate
    # ------------------------------------------------------------------

    def calculate(
        self,
        activity_type: str,
        quantity: float,
        unit: str,
        geography: str = "IND",
        scope3_category: Optional[int] = None,
        sector_tag: Optional[str] = None,
        allow_national_fallback: bool = True,
    ) -> CalculationResult:
        """
        Calculate Scope 3 emissions for a given activity.

        Args:
            activity_type:  Description of the activity. Fuzzy matched
                            against the factor library.
            quantity:       Amount of activity (e.g. 1000 for 1000 tonne-km).
            unit:           Unit of activity_type quantity.
            geography:      ISO 3166-2 code (e.g. "IN-GJ") or "IND" for national.
            scope3_category: Optional — filter match to specific category (1-15).
            sector_tag:     Optional — narrow match to sector.
            allow_national_fallback: If True and no state factor found,
                                     falls back to national "IND" factor.

        Returns:
            CalculationResult with full audit trail.

        Raises:
            ValueError: If no matching factor found and fallback disabled.
        """
        warnings: list[str] = []
        match_method = "exact"

        # Step 1: Find matching factor
        factor, match_method, warnings = self._find_best_factor(
            activity_type=activity_type,
            geography=geography,
            scope3_category=scope3_category,
            sector_tag=sector_tag,
            allow_national_fallback=allow_national_fallback,
            warnings=warnings,
        )

        # Step 2: Unit check / conversion
        quantity_converted = quantity
        ef_unit_quantity_part = self._extract_quantity_unit(factor.activity_unit)

        if unit != factor.activity_unit and unit != ef_unit_quantity_part:
            try:
                quantity_converted = convert_units(quantity, unit, factor.activity_unit)
                warnings.append(
                    f"Unit converted: {quantity} {unit} → "
                    f"{quantity_converted:.4f} {factor.activity_unit}"
                )
            except ValueError as e:
                warnings.append(
                    f"Unit mismatch: provided '{unit}', factor expects "
                    f"'{factor.activity_unit}'. Using raw quantity. "
                    f"Verify unit compatibility. ({e})"
                )

        # Step 3: Calculate emissions
        emissions_kgco2e = quantity_converted * factor.ef_value

        # Step 4: Uncertainty bounds
        uncertainty_low = None
        uncertainty_high = None
        if factor.uncertainty_pct is not None:
            frac = factor.uncertainty_pct / 100.0
            uncertainty_low = emissions_kgco2e * (1 - frac)
            uncertainty_high = emissions_kgco2e * (1 + frac)

        # Step 5: Build formula string for audit trail
        formula = (
            f"{quantity_converted:.4f} {factor.activity_unit} × "
            f"{factor.ef_value} {factor.ef_unit} = "
            f"{emissions_kgco2e:.4f} kgCO₂e"
        )
        if unit != factor.activity_unit:
            formula = (
                f"({quantity} {unit} → {quantity_converted:.4f} {factor.activity_unit}) × "
                f"{factor.ef_value} {factor.ef_unit} = "
                f"{emissions_kgco2e:.4f} kgCO₂e"
            )

        # Uncertainty grade warning
        if factor.uncertainty_grade == "C":
            warnings.append(
                "Uncertainty Grade C: This factor is derived/estimated. "
                "Primary activity data collection strongly recommended for assurance."
            )

        return CalculationResult(
            activity_type_queried=activity_type,
            quantity=quantity,
            unit=unit,
            geography=geography,
            scope3_category=scope3_category or factor.scope3_category,
            factor=factor,
            factor_matched=True,
            match_method=match_method,
            emissions_kgco2e=round(emissions_kgco2e, 6),
            emissions_tco2e=round(emissions_kgco2e / 1000, 9),
            uncertainty_low_kgco2e=round(uncertainty_low, 4) if uncertainty_low else None,
            uncertainty_high_kgco2e=round(uncertainty_high, 4) if uncertainty_high else None,
            calculation_formula=formula,
            calculated_at=datetime.utcnow().isoformat() + "Z",
            engine_version=self.ENGINE_VERSION,
            warnings=warnings,
        )

    def calculate_portfolio(
        self, activities: list[dict]
    ) -> tuple[list[CalculationResult], dict]:
        """
        Calculate emissions for a list of activities.

        Each activity dict should have keys:
            activity_type, quantity, unit, geography (optional),
            scope3_category (optional), label (optional)

        Returns:
            (results, summary) where summary contains total emissions
            grouped by Scope 3 category.
        """
        results = []
        for activity in activities:
            try:
                r = self.calculate(
                    activity_type=activity["activity_type"],
                    quantity=activity["quantity"],
                    unit=activity["unit"],
                    geography=activity.get("geography", "IND"),
                    scope3_category=activity.get("scope3_category"),
                    sector_tag=activity.get("sector_tag"),
                )
                r.activity_type_queried = activity.get("label", r.activity_type_queried)
                results.append(r)
            except Exception as e:
                results.append(None)  # type: ignore

        # Build summary
        by_category: dict[int, float] = {}
        total = 0.0
        for r in results:
            if r is None:
                continue
            cat = r.factor.scope3_category
            by_category[cat] = by_category.get(cat, 0) + r.emissions_kgco2e
            total += r.emissions_kgco2e

        category_names = {
            1: "Purchased goods and services",
            2: "Capital goods",
            3: "Fuel and energy-related activities",
            4: "Upstream transportation and distribution",
            5: "Waste generated in operations",
            6: "Business travel",
            7: "Employee commuting",
            8: "Upstream leased assets",
            9: "Downstream transportation and distribution",
            10: "Processing of sold products",
            11: "Use of sold products",
            12: "End-of-life treatment of sold products",
            13: "Downstream leased assets",
            14: "Franchises",
            15: "Investments",
        }

        summary = {
            "total_kgco2e": round(total, 4),
            "total_tco2e": round(total / 1000, 6),
            "by_category": {
                cat: {
                    "name": category_names.get(cat, f"Category {cat}"),
                    "kgco2e": round(val, 4),
                    "tco2e": round(val / 1000, 6),
                    "pct_of_total": round(val / total * 100, 2) if total > 0 else 0,
                }
                for cat, val in sorted(by_category.items())
            },
        }
        return results, summary

    # ------------------------------------------------------------------
    # Coverage & Metadata
    # ------------------------------------------------------------------

    def coverage_summary(self) -> dict:
        """Return a summary of factor coverage by category."""
        summary: dict[int, dict] = {}
        for f in self._factors:
            cat = f.scope3_category
            if cat not in summary:
                summary[cat] = {
                    "total": 0,
                    "national": 0,
                    "state_level": 0,
                    "sectors": set(),
                    "grade_a": 0,
                    "grade_b": 0,
                    "grade_c": 0,
                }
            summary[cat]["total"] += 1
            if f.geography == "IND":
                summary[cat]["national"] += 1
            else:
                summary[cat]["state_level"] += 1
            summary[cat]["sectors"].add(f.sector_tag)
            summary[cat][f"grade_{f.uncertainty_grade.lower()}"] += 1

        # Convert sets to counts for serialisation
        for cat in summary:
            summary[cat]["sectors"] = len(summary[cat]["sectors"])
        return summary

    def list_geographies(self) -> list[str]:
        """List all geographies covered in the library."""
        return sorted(set(f.geography for f in self._factors))

    def list_categories(self) -> list[int]:
        """List all Scope 3 categories covered."""
        return sorted(set(f.scope3_category for f in self._factors))

    def list_sectors(self) -> list[str]:
        """List all sector tags in the library."""
        return sorted(set(f.sector_tag for f in self._factors))

    # ------------------------------------------------------------------
    # Private helpers
    # ------------------------------------------------------------------

    def _find_best_factor(
        self,
        activity_type: str,
        geography: str,
        scope3_category: Optional[int],
        sector_tag: Optional[str],
        allow_national_fallback: bool,
        warnings: list[str],
    ) -> tuple[EmissionFactor, str, list[str]]:
        """
        Find the best matching emission factor using the lookup hierarchy:
        1. Exact match on activity_type + geography + category
        2. Fuzzy match on activity_type + geography
        3. National fallback (IND) if state not found
        4. Fuzzy match on national factors
        """
        pool = self._factors[:]

        if scope3_category is not None:
            pool = [f for f in pool if f.scope3_category == scope3_category]

        if sector_tag is not None:
            sector_pool = [f for f in pool
                           if sector_tag.lower() in f.sector_tag.lower()]
            if sector_pool:
                pool = sector_pool

        # Try exact geography match
        geo_pool = [f for f in pool if f.geography == geography]

        # Try exact activity match within geo pool
        query_lower = activity_type.lower()
        exact_geo = [f for f in geo_pool
                     if query_lower in f.activity_type.lower()
                     or f.activity_type.lower() in query_lower]
        if exact_geo:
            return exact_geo[0], "exact", warnings

        # Try fuzzy within geo pool
        if geo_pool:
            activity_types = [f.activity_type for f in geo_pool]
            close = get_close_matches(activity_type, activity_types, n=3, cutoff=0.35)
            if close:
                factor = next(f for f in geo_pool if f.activity_type == close[0])
                warnings.append(
                    f"Fuzzy match used: '{activity_type}' → '{factor.activity_type}' "
                    f"(geography: {geography}). Verify this is the correct factor."
                )
                return factor, "fuzzy", warnings

        # National fallback
        if allow_national_fallback and geography != "IND":
            warnings.append(
                f"No factor found for geography '{geography}'. "
                f"Falling back to national 'IND' factor."
            )
            national_pool = [f for f in pool if f.geography == "IND"]
            exact_nat = [f for f in national_pool
                         if query_lower in f.activity_type.lower()
                         or f.activity_type.lower() in query_lower]
            if exact_nat:
                return exact_nat[0], "fallback_national", warnings

            activity_types_nat = [f.activity_type for f in national_pool]
            close_nat = get_close_matches(
                activity_type, activity_types_nat, n=3, cutoff=0.35
            )
            if close_nat:
                factor = next(
                    f for f in national_pool if f.activity_type == close_nat[0]
                )
                warnings.append(
                    f"Fuzzy national fallback: '{activity_type}' → '{factor.activity_type}'. "
                    "Verify this is correct."
                )
                return factor, "fuzzy_fallback_national", warnings

        raise ValueError(
            f"No emission factor found for activity: '{activity_type}' "
            f"in geography '{geography}'. "
            f"Use ef.search(activity_type='{activity_type[:30]}...') to browse."
        )

    @staticmethod
    def _extract_quantity_unit(ef_unit: str) -> str:
        """Extract the denominator unit from an EF unit string."""
        if "/" in ef_unit:
            return ef_unit.split("/", 1)[1]
        return ef_unit
