# BharatEF — India Emission Factor Engine

**India's first open, verifiable, activity-based Scope 3 emission factor library.**

[![License: CC-BY 4.0](https://img.shields.io/badge/Data-CC--BY%204.0-green)](https://creativecommons.org/licenses/by/4.0/)
[![License: MIT](https://img.shields.io/badge/Code-MIT-blue)](https://opensource.org/licenses/MIT)
[![GWP: AR6](https://img.shields.io/badge/GWP-IPCC%20AR6-orange)](https://www.ipcc.ch/report/ar6/wg1/)
[![Python 3.9+](https://img.shields.io/badge/Python-3.9%2B-blue)](https://www.python.org/)
[![Tests](https://img.shields.io/badge/Tests-40%20passing-brightgreen)]()
[![Version](https://img.shields.io/badge/Version-v1.0.0-purple)]()

---

Most NSE/BSE-listed companies currently calculate Scope 3 emissions using UK DEFRA or US EPA factors — built for British roads, American grids, and European supply chains. BharatEF was built specifically for India: Indian grid factors from CEA, Indian freight from MoRTH, Indian industrial benchmarks from BEE, verified against Indian government sources.

Every factor is fully sourced, uncertainty-graded, versioned, and audit-trail ready for BRSR assurance.

---

## Quick Start

No install required. Clone and run:

```bash
git clone https://github.com/bharatef/bharatef-core.git
cd bharatef-core
python demo.py
```

Expected output:

```
══════════════════════════════════════════════════════════════
  BharatEF — India Emission Factor Engine  v1.0.0
  License: CC-BY 4.0 | GWP Basis: IPCC AR6
══════════════════════════════════════════════════════════════

  Engine loaded. 150+ factors across all 15 categories.

────────────────────────────────────────────────────────────
BharatEF Calculation Result
────────────────────────────────────────────────────────────
Activity    : Grid electricity — Gujarat
Quantity    : 50,000.0000 kWh
Geography   : IN-GJ

Matched EF  : Grid electricity — Gujarat
EF Value    : 0.759 kgCO2e/kWh
Match method: exact

EMISSIONS   : 37,950.0000 kgCO₂e
            : 37.950000 tCO₂e
Uncertainty : 35,673.00 – 40,227.00 kgCO₂e (±6.0%, Grade B)

Source      : CEA CO2 Baseline Database Version 18.0, 2024
Source year : 2024
EF version  : v1.0.0
GWP basis   : AR6
────────────────────────────────────────────────────────────
```

---

## How to Run (VS Code / Any Editor)

### Step 1 — Download

Download or clone this repository. You should have this folder structure:

```
bharatef/
├── demo.py              ← Run this first
├── api/
│   ├── engine.py        ← Core library (import this in your code)
│   ├── api_server.py    ← REST API server
│   └── export.py        ← DB → JSON/CSV export tool
├── database/
│   ├── schema.sql       ← PostgreSQL schema
│   ├── seed_part1.sql   ← Factors: categories 1–5
│   └── seed_part2.sql   ← Factors: categories 6–15
└── tests/
    └── test_bharatef.py ← Test suite (40 tests)
```

### Step 2 — Run the demo

Open VS Code. Open the `bharatef` folder. Open `demo.py`. Press **F5** or right-click → **Run Python File in Terminal**.

```
PS C:\Users\YourName\bharatef> python demo.py
```

This runs 6 demos entirely from memory — no database, no internet, no install needed.

> **Why does `engine.py` show no output when I run it directly?**
> `engine.py` is a library. It defines classes but does nothing by itself, the same way a dictionary doesn't "do" anything when you pick it up. You use it by importing it. Run `demo.py` instead — it imports the engine and runs real calculations.

### Step 3 — Use in your own Python file

Create a new file in the `bharatef` folder, for example `my_calculation.py`:

```python
import sys
import os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "api"))

from engine import BharatEF

# Load engine with your factor library JSON
ef = BharatEF(factors_path="path/to/bharatef_factors.json")

# Single calculation
result = ef.calculate(
    activity_type="Grid electricity — Gujarat",
    quantity=50_000,
    unit="kWh",
    geography="IN-GJ",
    scope3_category=3,
)
print(result.summary())

# Search the library
search = ef.search(scope3_category=4, geography="IND")
for factor in search.factors:
    print(f"{factor.ef_value} {factor.ef_unit} — {factor.activity_type}")
```

### Step 4 — Run the API server (optional)

```bash
pip install fastapi uvicorn
cd bharatef/api
uvicorn api_server:app --reload
```

Open your browser at `http://localhost:8000` — you will see the API status. Interactive API docs at `http://localhost:8000/docs`.

---

## File Guide

| File | What it is | When to use it |
|---|---|---|
| `demo.py` | Runnable demo | First thing to run — shows the engine working |
| `api/engine.py` | Python library | Import into your own code |
| `api/api_server.py` | REST API | Run as a web server for any language |
| `api/export.py` | DB export tool | After setting up PostgreSQL, generate JSON/CSV |
| `database/schema.sql` | DB structure | Run in PostgreSQL to create all tables |
| `database/seed_part1.sql` | Factors Cat 1–5 | Run after schema.sql |
| `database/seed_part2.sql` | Factors Cat 6–15 | Run after seed_part1.sql |
| `tests/test_bharatef.py` | 40 automated tests | Run with `pytest tests/` |

---

## Factor Library

### Coverage

| Scope 3 Category | National Factors | State Factors | Priority Sectors |
|---|---|---|---|
| 1 — Purchased goods & services | ✓ | — | Steel, Cement, Aluminium, Chemicals, Plastics, Textiles, Paper, Food |
| 2 — Capital goods | ✓ | — | Manufacturing, IT, Logistics |
| 3 — Fuel & energy-related | ✓ | All 29 states + UTs | Grid electricity state-wise (CEA 2023-24) |
| 4 — Upstream transport | ✓ | MH, GJ, TN | HGV, MGV, LCV road; rail (diesel/electric/blended); air; sea |
| 5 — Waste | ✓ | — | Open dump, sanitary landfill, incineration, wastewater |
| 6 — Business travel | ✓ | DL (CNG) | Air (4 classes), rail (3 classes), road, hotel stays |
| 7 — Employee commuting | ✓ | — | 2W, car, metro, CNG bus, EV, WFH |
| 8 — Upstream leased assets | ✓ | — | Office, warehouse |
| 9 — Downstream transport | ✓ | — | HGV, rail, last-mile delivery |
| 10 — Processing of sold products | ✓ | — | Food, steel |
| 11 — Use of sold products | ✓ | — | AC, LED, petrol car, E2W |
| 12 — End-of-life treatment | ✓ | — | Plastic, e-waste, glass, steel |
| 13 — Downstream leased assets | ✓ | — | Retail space |
| 14 — Franchises | ✓ | — | QSR, fuel retail |
| 15 — Investments | ✓ | — | Manufacturing, financial services, real estate, energy |

**v1.0.0 total: 150+ factors. All 15 GHG Protocol categories covered.**

### Factor Schema

Every factor in the library carries these fields — no exceptions:

```
factor_id           UUID
scope3_category     Integer (1–15)
activity_type       Text
sector_tag          NIC 2008 aligned
geography           ISO 3166-2 (IND or IN-XX)
ef_value            Float (kgCO2e per unit)
ef_unit             e.g. kgCO2e/tonne-km
activity_unit       e.g. tonne-km
co2_factor          CO2 component (kgCO2 per unit)
ch4_factor          CH4 component (kgCH4 per unit, pre-GWP)
n2o_factor          N2O component (kgN2O per unit, pre-GWP)
gwp_version         AR6 (always)
methodology         activity-based / spend-based / hybrid
uncertainty_pct     ± percentage
uncertainty_grade   A (peer-reviewed) / B (govt data) / C (derived)
primary_source      Full citation
primary_source_url  Direct URL
primary_source_year Year of source publication
derivation_note     How the factor was calculated
valid_from_year     Year factor is valid from
version_tag         e.g. v1.0.0
reviewed_by         Advisory board reviewer initials
```

### Data Sources

| Category | Primary Indian Source |
|---|---|
| Grid electricity | CEA CO₂ Baseline Database (annual, all states) |
| Road freight | MoRTH Road Transport Yearbook; ARAI CAFE |
| Rail freight | Indian Railways Annual Statistical Statement |
| Air travel | ICAO Carbon Calculator; DGCA Annual Statistics |
| Sea freight | DG Shipping India; IMO 4th GHG Study |
| Fuel combustion | MoEFCC National Inventory Report (NATCOM) |
| Industrial energy | BEE PAT Scheme; BEE Star Rating |
| Waste | CPCB Solid Waste Management Reports |
| Food & agriculture | CEEW; FAO GLEAM India parameters; NDDB |
| Steel | Worldsteel; Journal of Cleaner Production (India LCA) |
| Cement | CMA India; GCCA India |
| GWP constants | IPCC AR6 WG1 Table 7.SM.7 |

---

## Python API

### `BharatEF.calculate()`

```python
result = ef.calculate(
    activity_type="Road freight — heavy goods vehicle (HGV), diesel, India national average",
    quantity=1000,
    unit="tonne-km",
    geography="IND",          # or state: "IN-GJ", "IN-MH", "IN-TN" etc.
    scope3_category=4,        # optional: 1–15
    sector_tag="Logistics - Road",  # optional: narrows match
    allow_national_fallback=True,   # fall back to IND if state not found
)

result.emissions_kgco2e      # → 89.3
result.emissions_tco2e       # → 0.0893
result.uncertainty_low_kgco2e
result.uncertainty_high_kgco2e
result.factor.primary_source # full source citation
result.factor.gwp_version    # "AR6"
result.match_method          # "exact" / "fuzzy" / "fallback_national"
result.warnings              # list of data quality notes
result.calculation_formula   # "1000.0 tonne-km × 0.0893 kgCO2e/tonne-km = 89.3 kgCO2e"
result.to_json()             # full audit trail as JSON
result.summary()             # formatted text summary
```

### `BharatEF.search()`

```python
results = ef.search(
    activity_type="electricity",   # fuzzy text match
    scope3_category=3,
    geography="IN-GJ",
    sector_tag="General",
    methodology="activity-based",
    uncertainty_grade="B",
    limit=20,
)

results.total_found
results.factors  # list of EmissionFactor objects
```

### `BharatEF.calculate_portfolio()`

```python
activities = [
    {"activity_type": "Grid electricity — Gujarat", "quantity": 2_000_000, "unit": "kWh", "geography": "IN-GJ"},
    {"activity_type": "Road freight — HGV", "quantity": 100_000, "unit": "tonne-km", "geography": "IND"},
    {"activity_type": "Steel — primary production, BF-BOF", "quantity": 500_000, "unit": "kg", "geography": "IND"},
]

results, summary = ef.calculate_portfolio(activities)

summary["total_kgco2e"]      # → 2,597,300.0
summary["total_tco2e"]       # → 2,597.3
summary["by_category"]       # dict keyed by category number
```

---

## REST API

### Base URL: `https://api.bharatef.in`

All endpoints are free up to 1,000 requests/day. No API key required for the free tier.

### Calculate emissions

```bash
curl -X POST https://api.bharatef.in/v1/calculate \
  -H "Content-Type: application/json" \
  -d '{
    "activity_type": "Grid electricity — Gujarat",
    "quantity": 50000,
    "unit": "kWh",
    "geography": "IN-GJ",
    "scope3_category": 3
  }'
```

Response:

```json
{
  "inputs": {
    "activity_type_queried": "Grid electricity — Gujarat",
    "quantity": 50000,
    "unit": "kWh",
    "geography": "IN-GJ"
  },
  "matched_factor": {
    "ef_value": 0.759,
    "ef_unit": "kgCO2e/kWh",
    "primary_source": "CEA CO2 Baseline Database Version 18.0, 2024",
    "primary_source_year": 2024,
    "gwp_version": "AR6",
    "uncertainty_grade": "B",
    "version_tag": "v1.0.0"
  },
  "outputs": {
    "emissions_kgco2e": 37950.0,
    "emissions_tco2e": 37.95,
    "uncertainty_low_kgco2e": 35673.0,
    "uncertainty_high_kgco2e": 40227.0
  },
  "audit": {
    "calculation_formula": "50000.0 kWh × 0.759 kgCO2e/kWh = 37950.0 kgCO₂e",
    "gwp_basis": "IPCC AR6 GWP100",
    "engine_version": "v1.0.0"
  }
}
```

### Search factors

```bash
curl "https://api.bharatef.in/v1/factors?scope3_category=4&geography=IND"
```

### All endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/` | API status and metadata |
| GET | `/v1/factors` | Search factors with filters |
| GET | `/v1/factors/{id}` | Single factor by UUID |
| POST | `/v1/calculate` | Calculate single activity |
| POST | `/v1/calculate/portfolio` | Calculate multiple activities |
| GET | `/v1/coverage` | Factor coverage summary |
| GET | `/v1/categories` | All 15 Scope 3 categories |
| GET | `/v1/geographies` | Available geographies |

Interactive API docs: `https://api.bharatef.in/docs`

---

## Database Setup (PostgreSQL)

If you want the full production setup with all 150+ factors:

```bash
# Create database
createdb bharatef

# Run schema
psql bharatef < database/schema.sql

# Seed factors (both parts)
psql bharatef < database/seed_part1.sql
psql bharatef < database/seed_part2.sql

# Verify
psql bharatef -c "SELECT scope3_category, COUNT(*) FROM emission_factors GROUP BY 1 ORDER BY 1;"
```

Expected output:
```
 scope3_category | count
-----------------+-------
               1 |    15
               2 |     3
               3 |    28
               4 |    12
               5 |     5
              ...
```

---

## Versioning

BharatEF uses semantic versioning. Every release gets a Zenodo DOI for academic citability.

| Version | Date | Notes |
|---|---|---|
| v1.0.0 | 2025 | Initial release. All 15 categories. National + state-level factors. |

**Update cadence:**
- January — CEA grid factors updated (post CEA annual release)
- April — BEE PAT cycle review
- June — MoRTH yearbook review
- August — Annual versioned release with new Zenodo DOI

---

## Citation

If you use BharatEF in research, BRSR disclosures, or published work:

```
BharatEF Core Team. (2025). BharatEF: India Emission Factor Engine (v1.0.0).
https://github.com/bharatef/bharatef-core. DOI: [Zenodo DOI — assigned on release]
```

---

## Contributing

BharatEF is built by and for India's sustainability community. Contributions welcome.

**To add a new factor:**

1. Fork the repository
2. Add your factor to the appropriate seed SQL file following the existing schema
3. Populate all required fields — especially `primary_source`, `primary_source_url`, `primary_source_year`, and `derivation_note`
4. Source must be from a credible Indian or international institution (no consultancy reports without primary data)
5. Source year must be 2018 or later
6. Open a Pull Request — advisory board review within 14 days

**Source quality standards:**
- Grade A: Peer-reviewed journal, direct measurement data
- Grade B: Government agency publication (CEA, MoRTH, CPCB, BEE, MoEFCC, NATCOM)
- Grade C: Derived from other factors, adapted from international source, estimated — requires detailed derivation note

**Do not submit factors without a verifiable primary source. Every factor in BharatEF must be traceable.**

---

## Governance

BharatEF is maintained by the BharatEF Core Team with oversight from an independent Scientific Advisory Panel comprising researchers from TERI, IIT, WRI India, and ICAI.

The factor library is reviewed annually. When a factor changes between versions, all affected calculations are flagged for restatement review.

---

## Licence

**Factor library (data):** [Creative Commons Attribution 4.0 (CC-BY 4.0)](https://creativecommons.org/licenses/by/4.0/) — free to use for any purpose with attribution.

**Code (engine, API, SDK):** [MIT Licence](https://opensource.org/licenses/MIT) — free to use, modify, and distribute.

BharatEF is and will remain free for all Indian organisations.

---

## Related

[**The Record**](https://inrecord.com) — AI-powered BRSR/ESG compliance platform for NSE/BSE-listed companies. The Record uses BharatEF as its calculation backbone and adds BRSR output formatting, assurance-ready audit packaging, peer benchmarking, and supplier data collection.

---

*Built for India. Free for India.*
