"""
BharatEF REST API v1.0.0
FastAPI server — deploy to api.bharatef.in

Endpoints:
  GET  /                         — API info
  GET  /v1/factors               — List/search factors
  GET  /v1/factors/{factor_id}   — Single factor detail
  POST /v1/calculate             — Calculate emissions
  POST /v1/calculate/portfolio   — Calculate multiple activities
  GET  /v1/coverage              — Library coverage summary
  GET  /v1/categories            — List Scope 3 categories
  GET  /v1/geographies           — List available geographies

Install:
  pip install fastapi uvicorn psycopg2-binary

Run:
  uvicorn api_server:app --host 0.0.0.0 --port 8000 --reload
"""

from __future__ import annotations

import time
from typing import Optional
from functools import lru_cache

from fastapi import FastAPI, HTTPException, Query, Request, Depends
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field

from engine import BharatEF, CalculationResult


# ---------------------------------------------------------------------------
# App Setup
# ---------------------------------------------------------------------------

app = FastAPI(
    title="BharatEF API",
    description=(
        "India's first open, verifiable, activity-based Scope 3 emission factor engine. "
        "Built for NSE/BSE-listed companies complying with SEBI BRSR. "
        "AR6 GWP100 | CC-BY 4.0 | https://github.com/bharatef/bharatef-core"
    ),
    version="1.0.0",
    contact={
        "name": "BharatEF",
        "url": "https://bharatef.in",
        "email": "api@bharatef.in",
    },
    license_info={
        "name": "CC-BY 4.0",
        "url": "https://creativecommons.org/licenses/by/4.0/",
    },
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)


# ---------------------------------------------------------------------------
# Engine singleton
# ---------------------------------------------------------------------------

@lru_cache(maxsize=1)
def get_engine() -> BharatEF:
    return BharatEF()


# ---------------------------------------------------------------------------
# Request / Response Models
# ---------------------------------------------------------------------------

class CalculateRequest(BaseModel):
    activity_type: str = Field(
        ...,
        description="Activity description to match against factor library",
        example="Road freight — heavy goods vehicle (HGV), diesel, India national average",
    )
    quantity: float = Field(..., gt=0, description="Amount of activity", example=1000.0)
    unit: str = Field(..., description="Unit of quantity", example="tonne-km")
    geography: str = Field(
        "IND",
        description="ISO 3166-2 state code (e.g. IN-GJ) or IND for national",
        example="IN-GJ",
    )
    scope3_category: Optional[int] = Field(
        None,
        ge=1,
        le=15,
        description="GHG Protocol Scope 3 category (1-15). Optional.",
        example=4,
    )
    sector_tag: Optional[str] = Field(
        None,
        description="Sector filter (e.g. 'Manufacturing - Steel', 'Logistics - Road')",
        example="Logistics - Road",
    )
    allow_national_fallback: bool = Field(
        True,
        description="If True, falls back to national factor when state factor not found",
    )


class PortfolioActivity(BaseModel):
    label: Optional[str] = Field(None, description="Human-readable label for this activity")
    activity_type: str
    quantity: float
    unit: str
    geography: str = "IND"
    scope3_category: Optional[int] = None
    sector_tag: Optional[str] = None


class PortfolioRequest(BaseModel):
    activities: list[PortfolioActivity] = Field(..., min_items=1, max_items=500)
    company_name: Optional[str] = None
    reporting_year: Optional[int] = None


# ---------------------------------------------------------------------------
# Response Serialisers
# ---------------------------------------------------------------------------

def serialise_factor(f) -> dict:
    return {
        "factor_id": f.factor_id,
        "scope3_category": f.scope3_category,
        "category_name": f.category_name,
        "activity_type": f.activity_type,
        "activity_description": f.activity_description,
        "sector_tag": f.sector_tag,
        "geography": f.geography,
        "geo_name": f.geo_name,
        "ef_value": f.ef_value,
        "ef_unit": f.ef_unit,
        "activity_unit": f.activity_unit,
        "co2_factor": f.co2_factor,
        "ch4_factor": f.ch4_factor,
        "n2o_factor": f.n2o_factor,
        "gwp_version": f.gwp_version,
        "methodology": f.methodology,
        "uncertainty_pct": f.uncertainty_pct,
        "uncertainty_grade": f.uncertainty_grade,
        "primary_source": f.primary_source,
        "primary_source_year": f.primary_source_year,
        "derivation_note": f.derivation_note,
        "valid_from_year": f.valid_from_year,
        "version_tag": f.version_tag,
        "reviewed_by": f.reviewed_by,
        "last_verified": f.last_verified,
    }


def serialise_result(r: CalculationResult) -> dict:
    return {
        "inputs": {
            "activity_type_queried": r.activity_type_queried,
            "quantity": r.quantity,
            "unit": r.unit,
            "geography": r.geography,
            "scope3_category": r.scope3_category,
        },
        "matched_factor": serialise_factor(r.factor),
        "match_method": r.match_method,
        "outputs": {
            "emissions_kgco2e": r.emissions_kgco2e,
            "emissions_tco2e": r.emissions_tco2e,
            "uncertainty_low_kgco2e": r.uncertainty_low_kgco2e,
            "uncertainty_high_kgco2e": r.uncertainty_high_kgco2e,
        },
        "audit": {
            "calculation_formula": r.calculation_formula,
            "calculated_at": r.calculated_at,
            "engine_version": r.engine_version,
            "gwp_basis": "IPCC AR6 GWP100",
        },
        "warnings": r.warnings,
    }


# ---------------------------------------------------------------------------
# Rate Limiting (simple in-memory, use Redis in production)
# ---------------------------------------------------------------------------

_request_counts: dict[str, dict] = {}
FREE_TIER_LIMIT = 1000  # per day per IP


def check_rate_limit(request: Request):
    import time as t
    today = t.strftime("%Y-%m-%d")
    ip = request.client.host
    key = f"{ip}:{today}"
    _request_counts.setdefault(key, {"count": 0})
    _request_counts[key]["count"] += 1
    if _request_counts[key]["count"] > FREE_TIER_LIMIT:
        raise HTTPException(
            status_code=429,
            detail={
                "error": "Rate limit exceeded",
                "message": (
                    f"Free tier limit: {FREE_TIER_LIMIT} requests/day. "
                    "For unlimited access, use The Record enterprise API at "
                    "https://inrecord.com"
                ),
                "limit": FREE_TIER_LIMIT,
                "resets_at": today + "T00:00:00Z (next day UTC)",
            },
        )


# ---------------------------------------------------------------------------
# Routes
# ---------------------------------------------------------------------------

@app.get("/", tags=["Info"])
def root():
    """BharatEF API info and status."""
    ef = get_engine()
    return {
        "name": "BharatEF API",
        "version": "1.0.0",
        "description": "India's open Scope 3 emission factor engine",
        "factor_count": ef.factor_count,
        "categories_covered": ef.list_categories(),
        "geographies_covered": len(ef.list_geographies()),
        "gwp_basis": "IPCC AR6 GWP100",
        "license": "CC-BY 4.0",
        "docs": "https://docs.bharatef.in",
        "github": "https://github.com/bharatef/bharatef-core",
        "citation": (
            "BharatEF Core Team. BharatEF: India Emission Factor Engine, "
            "v1.0.0. https://github.com/bharatef/bharatef-core"
        ),
        "status": "operational",
    }


@app.get("/v1/factors", tags=["Factors"])
def list_factors(
    activity_type: Optional[str] = Query(None, description="Fuzzy search on activity name"),
    scope3_category: Optional[int] = Query(None, ge=1, le=15),
    geography: Optional[str] = Query(None, description="e.g. IND, IN-GJ, IN-MH"),
    sector_tag: Optional[str] = Query(None),
    methodology: Optional[str] = Query(None, description="activity-based / spend-based / hybrid"),
    uncertainty_grade: Optional[str] = Query(None, description="A / B / C"),
    limit: int = Query(20, ge=1, le=200),
    request: Request = None,
    ef: BharatEF = Depends(get_engine),
    _: None = Depends(check_rate_limit),
):
    """
    Search and list emission factors.

    Returns matching factors with full provenance data.
    Use filters to narrow by category, geography, sector, methodology.
    """
    result = ef.search(
        activity_type=activity_type,
        scope3_category=scope3_category,
        geography=geography,
        sector_tag=sector_tag,
        methodology=methodology,
        uncertainty_grade=uncertainty_grade,
        limit=limit,
    )
    return {
        "query": result.query,
        "total_found": result.total_found,
        "returned": len(result.factors),
        "factors": [serialise_factor(f) for f in result.factors],
    }


@app.get("/v1/factors/{factor_id}", tags=["Factors"])
def get_factor(
    factor_id: str,
    ef: BharatEF = Depends(get_engine),
    _: None = Depends(check_rate_limit),
):
    """Retrieve a single emission factor by its UUID."""
    factor = ef.get_factor_by_id(factor_id)
    if not factor:
        raise HTTPException(
            status_code=404,
            detail=f"Factor not found: {factor_id}",
        )
    return serialise_factor(factor)


@app.post("/v1/calculate", tags=["Calculate"])
def calculate(
    body: CalculateRequest,
    ef: BharatEF = Depends(get_engine),
    _: None = Depends(check_rate_limit),
):
    """
    Calculate Scope 3 emissions for a single activity.

    Returns kgCO₂e with full audit trail: matched factor,
    source citation, GWP basis, uncertainty range, and warnings.

    The audit trail is designed to satisfy BRSR assurance requirements.
    """
    try:
        result = ef.calculate(
            activity_type=body.activity_type,
            quantity=body.quantity,
            unit=body.unit,
            geography=body.geography,
            scope3_category=body.scope3_category,
            sector_tag=body.sector_tag,
            allow_national_fallback=body.allow_national_fallback,
        )
        return serialise_result(result)
    except ValueError as e:
        raise HTTPException(status_code=422, detail=str(e))


@app.post("/v1/calculate/portfolio", tags=["Calculate"])
def calculate_portfolio(
    body: PortfolioRequest,
    ef: BharatEF = Depends(get_engine),
    _: None = Depends(check_rate_limit),
):
    """
    Calculate emissions for multiple activities in one request.

    Returns individual results plus a summary grouped by Scope 3 category.
    Maximum 500 activities per request.
    """
    activities = [a.dict() for a in body.activities]
    try:
        results, summary = ef.calculate_portfolio(activities)
        return {
            "company_name": body.company_name,
            "reporting_year": body.reporting_year,
            "summary": summary,
            "results": [
                serialise_result(r) if r is not None else {"error": "calculation_failed"}
                for r in results
            ],
        }
    except Exception as e:
        raise HTTPException(status_code=422, detail=str(e))


@app.get("/v1/coverage", tags=["Metadata"])
def coverage(ef: BharatEF = Depends(get_engine)):
    """Factor library coverage summary by Scope 3 category."""
    return {
        "version": "v1.0.0",
        "total_factors": ef.factor_count,
        "by_category": ef.coverage_summary(),
    }


@app.get("/v1/categories", tags=["Metadata"])
def categories():
    """List all 15 GHG Protocol Scope 3 categories."""
    cats = [
        {"id": 1,  "name": "Purchased goods and services",               "direction": "upstream"},
        {"id": 2,  "name": "Capital goods",                              "direction": "upstream"},
        {"id": 3,  "name": "Fuel and energy-related activities",         "direction": "upstream"},
        {"id": 4,  "name": "Upstream transportation and distribution",   "direction": "upstream"},
        {"id": 5,  "name": "Waste generated in operations",              "direction": "upstream"},
        {"id": 6,  "name": "Business travel",                            "direction": "upstream"},
        {"id": 7,  "name": "Employee commuting",                         "direction": "upstream"},
        {"id": 8,  "name": "Upstream leased assets",                     "direction": "upstream"},
        {"id": 9,  "name": "Downstream transportation and distribution", "direction": "downstream"},
        {"id": 10, "name": "Processing of sold products",                "direction": "downstream"},
        {"id": 11, "name": "Use of sold products",                       "direction": "downstream"},
        {"id": 12, "name": "End-of-life treatment of sold products",     "direction": "downstream"},
        {"id": 13, "name": "Downstream leased assets",                   "direction": "downstream"},
        {"id": 14, "name": "Franchises",                                 "direction": "downstream"},
        {"id": 15, "name": "Investments",                                "direction": "downstream"},
    ]
    return {"categories": cats}


@app.get("/v1/geographies", tags=["Metadata"])
def geographies(ef: BharatEF = Depends(get_engine)):
    """List all geographies with factors in the library."""
    return {
        "total": len(ef.list_geographies()),
        "geographies": ef.list_geographies(),
    }


# ---------------------------------------------------------------------------
# Exception Handlers
# ---------------------------------------------------------------------------

@app.exception_handler(Exception)
async def generic_exception_handler(request: Request, exc: Exception):
    return JSONResponse(
        status_code=500,
        content={
            "error": "Internal server error",
            "message": str(exc),
            "support": "api@bharatef.in",
        },
    )
