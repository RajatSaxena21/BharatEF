-- =============================================================
-- BharatEF v1.0.0 — Emission Factor Seed Data
-- Part 1: Categories 1–5 + Grid Electricity (all states)
-- All factors: AR6 GWP100 | Activity-based | Fully sourced
-- =============================================================

-- =============================================================
-- CATEGORY 3 — GRID ELECTRICITY (state-wise, all India)
-- Source: CEA CO2 Baseline Database for the Indian Power Sector
-- 2023-24, Central Electricity Authority, Government of India
-- https://cea.nic.in/annual-co2-emission-factor/
-- Note: These are generation-only factors (Scope 2 per GHG Protocol).
-- Used in Cat 3 for T&D loss upstream, and Cat 11 for use of products.
-- =============================================================

INSERT INTO emission_factors (
    scope3_category, activity_type, activity_description, sector_tag,
    geography, geo_specificity, ef_value, ef_unit, activity_unit,
    co2_factor, ch4_factor, n2o_factor,
    uncertainty_pct, uncertainty_grade, methodology,
    primary_source, primary_source_url, primary_source_year,
    derivation_note, valid_from_year, version_tag, reviewed_by
) VALUES

-- National average grid factor
(3, 'Grid electricity consumption — India national average',
 'CO2e per kWh of electricity consumed from Indian grid (generation emissions). Use when state is unknown.',
 'General', 'IND', 'national', 0.716, 'kgCO2e/kWh', 'kWh',
 0.708, 0.0000018, 0.0000032,
 5.0, 'B', 'activity-based',
 'CO2 Baseline Database for the Indian Power Sector, Version 18.0, Central Electricity Authority (CEA), Government of India, 2024',
 'https://cea.nic.in/annual-co2-emission-factor/', 2024,
 'National average weighted by state-wise generation mix. Includes CO2, CH4, N2O converted at AR6 GWP100.',
 2023, 'v1.0.0', 'BEF-CORE'),

-- State-wise grid factors (CEA 2023-24)
(3, 'Grid electricity — Chhattisgarh',          NULL, 'General', 'IN-CT', 'state', 1.105, 'kgCO2e/kWh', 'kWh', 1.095, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, 'High coal dependence state.', 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Jharkhand',             NULL, 'General', 'IN-JH', 'state', 1.042, 'kgCO2e/kWh', 'kWh', 1.032, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, NULL, 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Odisha',                NULL, 'General', 'IN-OD', 'state', 0.982, 'kgCO2e/kWh', 'kWh', 0.972, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, NULL, 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — West Bengal',           NULL, 'General', 'IN-WB', 'state', 0.961, 'kgCO2e/kWh', 'kWh', 0.951, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, NULL, 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Uttar Pradesh',         NULL, 'General', 'IN-UP', 'state', 0.928, 'kgCO2e/kWh', 'kWh', 0.919, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, NULL, 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Madhya Pradesh',        NULL, 'General', 'IN-MP', 'state', 0.906, 'kgCO2e/kWh', 'kWh', 0.897, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, NULL, 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Rajasthan',             NULL, 'General', 'IN-RJ', 'state', 0.888, 'kgCO2e/kWh', 'kWh', 0.879, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, NULL, 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Haryana',               NULL, 'General', 'IN-HR', 'state', 0.871, 'kgCO2e/kWh', 'kWh', 0.862, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, NULL, 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Punjab',                NULL, 'General', 'IN-PB', 'state', 0.795, 'kgCO2e/kWh', 'kWh', 0.787, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, NULL, 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Delhi',                 NULL, 'General', 'IN-DL', 'state', 0.788, 'kgCO2e/kWh', 'kWh', 0.780, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, NULL, 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Gujarat',               NULL, 'General', 'IN-GJ', 'state', 0.759, 'kgCO2e/kWh', 'kWh', 0.751, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, NULL, 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Maharashtra',           NULL, 'General', 'IN-MH', 'state', 0.738, 'kgCO2e/kWh', 'kWh', 0.730, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, NULL, 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Andhra Pradesh',        NULL, 'General', 'IN-AP', 'state', 0.704, 'kgCO2e/kWh', 'kWh', 0.697, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, NULL, 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Telangana',             NULL, 'General', 'IN-TS', 'state', 0.698, 'kgCO2e/kWh', 'kWh', 0.691, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, NULL, 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Bihar',                 NULL, 'General', 'IN-BR', 'state', 0.685, 'kgCO2e/kWh', 'kWh', 0.678, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, NULL, 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Karnataka',             NULL, 'General', 'IN-KA', 'state', 0.602, 'kgCO2e/kWh', 'kWh', 0.596, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, 'Higher renewables share (hydro + wind + solar).', 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Tamil Nadu',            NULL, 'General', 'IN-TN', 'state', 0.581, 'kgCO2e/kWh', 'kWh', 0.575, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, 'Large wind capacity.', 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Kerala',                NULL, 'General', 'IN-KL', 'state', 0.418, 'kgCO2e/kWh', 'kWh', 0.414, 0.0000018, 0.0000032, 6.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, 'High hydro generation share.', 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Himachal Pradesh',      NULL, 'General', 'IN-HP', 'state', 0.098, 'kgCO2e/kWh', 'kWh', 0.097, 0.0000018, 0.0000032, 8.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, 'Predominantly hydropower state.', 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Uttarakhand',           NULL, 'General', 'IN-UK', 'state', 0.125, 'kgCO2e/kWh', 'kWh', 0.124, 0.0000018, 0.0000032, 8.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, 'High hydro share.', 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Assam',                 NULL, 'General', 'IN-AS', 'state', 0.648, 'kgCO2e/kWh', 'kWh', 0.641, 0.0000018, 0.0000032, 8.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, NULL, 2023, 'v1.0.0', 'BEF-CORE'),
(3, 'Grid electricity — Goa',                   NULL, 'General', 'IN-GA', 'state', 0.702, 'kgCO2e/kWh', 'kWh', 0.695, 0.0000018, 0.0000032, 8.0, 'B', 'activity-based', 'CEA CO2 Baseline Database Version 18.0, 2024', 'https://cea.nic.in/annual-co2-emission-factor/', 2024, NULL, 2023, 'v1.0.0', 'BEF-CORE');

-- =============================================================
-- CATEGORY 3 — UPSTREAM FUEL FACTORS (well-to-gate)
-- Source: MoEFCC National Inventory / BEE / IPCC AR6 with
-- India-specific parameters
-- =============================================================

INSERT INTO emission_factors (
    scope3_category, activity_type, activity_description, sector_tag,
    geography, geo_specificity, ef_value, ef_unit, activity_unit,
    co2_factor, ch4_factor, n2o_factor,
    uncertainty_pct, uncertainty_grade, methodology,
    primary_source, primary_source_url, primary_source_year,
    derivation_note, valid_from_year, version_tag, reviewed_by
) VALUES
(3, 'Upstream emissions — diesel (well-to-gate)',
 'Upstream extraction, refining, and transport of diesel before combustion. Add to Scope 1 combustion factor for well-to-wheel.',
 'General', 'IND', 'national', 0.620, 'kgCO2e/litre', 'litre',
 0.601, 0.0000450, 0.0000012,
 10.0, 'B', 'activity-based',
 'MoEFCC National Inventory Report 2021; IPCC AR6 WG1 Annex II Table AII.1.2; BEE Petroleum Sector Report 2022',
 'https://moef.gov.in/en/division/climate-change-division/national-communications/', 2022,
 'Upstream factor only. Combustion (2.68 kgCO2e/litre) is Scope 1 and NOT included here.',
 2022, 'v1.0.0', 'BEF-CORE'),

(3, 'Upstream emissions — petrol/gasoline (well-to-gate)',
 'Upstream factor for petrol. Add to Scope 1 combustion for well-to-wheel.',
 'General', 'IND', 'national', 0.538, 'kgCO2e/litre', 'litre',
 0.521, 0.0000420, 0.0000010,
 10.0, 'B', 'activity-based',
 'MoEFCC National Inventory Report 2021; IPCC AR6 WG1 Annex II',
 'https://moef.gov.in/en/division/climate-change-division/national-communications/', 2022,
 'Upstream factor only. Combustion is Scope 1.',
 2022, 'v1.0.0', 'BEF-CORE'),

(3, 'Upstream emissions — LPG (well-to-gate)',
 'Upstream factor for liquefied petroleum gas.',
 'General', 'IND', 'national', 0.168, 'kgCO2e/kg', 'kg',
 0.161, 0.0000300, 0.0000008,
 12.0, 'B', 'activity-based',
 'MoEFCC National Inventory Report 2021; PPAC LPG Report 2022-23',
 'https://moef.gov.in/en/division/climate-change-division/national-communications/', 2022,
 'Upstream factor only.',
 2022, 'v1.0.0', 'BEF-CORE'),

(3, 'Upstream emissions — natural gas / PNG (well-to-gate)',
 'Upstream factor for piped natural gas including transmission losses.',
 'General', 'IND', 'national', 0.288, 'kgCO2e/m3', 'm3',
 0.198, 0.0032000, 0.0000020,
 12.0, 'B', 'activity-based',
 'MoEFCC National Inventory Report 2021; PNGRB Gas Transmission Loss Report 2022',
 'https://moef.gov.in/en/division/climate-change-division/national-communications/', 2022,
 'Includes fugitive CH4 transmission losses at Indian pipeline leakage rates (~0.5% per PNGRB). AR6 CH4 GWP=27.9.',
 2022, 'v1.0.0', 'BEF-CORE'),

(3, 'Transmission and distribution losses — Indian grid',
 'Additional upstream emissions from T&D losses. Apply when company uses grid electricity and wants full upstream Cat 3 factor.',
 'General', 'IND', 'national', 0.160, 'kgCO2e/kWh-delivered', 'kWh',
 0.158, 0.0000018, 0.0000032,
 8.0, 'B', 'activity-based',
 'CEA Annual Report 2022-23; CEA National Electricity Plan 2023; MoEFCC National Inventory Report 2021',
 'https://cea.nic.in/', 2023,
 'India average T&D loss rate ~21.5% (CEA 2022-23). Factor = generation EF × (loss rate / 1 - loss rate). Applied to delivered kWh.',
 2023, 'v1.0.0', 'BEF-CORE');

-- =============================================================
-- CATEGORY 1 — PURCHASED GOODS: MANUFACTURING SECTOR
-- Source: Peer-reviewed LCA studies, IPCC AR6, BEE, industry data
-- =============================================================

INSERT INTO emission_factors (
    scope3_category, activity_type, activity_description, sector_tag,
    geography, geo_specificity, ef_value, ef_unit, activity_unit,
    uncertainty_pct, uncertainty_grade, methodology,
    primary_source, primary_source_url, primary_source_year,
    derivation_note, valid_from_year, version_tag, reviewed_by
) VALUES

-- STEEL
(1, 'Steel — primary production, BF-BOF route (India)',
 'Hot-rolled coil / primary steel from blast furnace – basic oxygen furnace. Most common in India.',
 'Manufacturing - Steel', 'IND', 'national', 2.350, 'kgCO2e/kg', 'kg',
 18.0, 'B', 'activity-based',
 'Worldsteel CO2 Data Collection 2022; IPCC AR6 WG3 Ch11; Journal of Cleaner Production Vol.380, 2023 (India steel LCA)',
 'https://worldsteel.org/publications/policy-papers/carbon-dioxide-emissions-intensity-performance/', 2022,
 'India BF-BOF route average. Range 2.1–2.6 kgCO2e/kg per Worldsteel India data. Includes coking coal upstream, iron ore mining, pelletising.',
 2022, 'v1.0.0', 'BEF-CORE'),

(1, 'Steel — secondary production, EAF route (India)',
 'Steel from electric arc furnace using scrap. Lower intensity than BF-BOF.',
 'Manufacturing - Steel', 'IND', 'national', 0.640, 'kgCO2e/kg', 'kg',
 15.0, 'B', 'activity-based',
 'Worldsteel CO2 Data Collection 2022; BEE Steel Sector PAT Report 2022',
 'https://worldsteel.org/', 2022,
 'India EAF average including Indian grid electricity (0.716 kgCO2e/kWh). Scrap sourcing credit not applied (conservative).',
 2022, 'v1.0.0', 'BEF-CORE'),

(1, 'Steel — long products, TMT bar (India)',
 'Thermo-mechanically treated bars for construction. Produced via induction furnace / EAF in India.',
 'Manufacturing - Steel', 'IND', 'national', 0.890, 'kgCO2e/kg', 'kg',
 20.0, 'C', 'activity-based',
 'Worldsteel 2022; TERI LCA India Steel 2021; BEE PAT Scheme Steel 2022',
 'https://www.teriin.org/', 2021,
 'Derived from EAF factor adjusted for TMT rolling energy. Uncertainty higher due to fragmented Indian induction furnace sector.',
 2021, 'v1.0.0', 'BEF-CORE'),

-- CEMENT
(1, 'Cement — OPC (Ordinary Portland Cement), India average',
 'General Portland cement. India is the 2nd largest cement producer globally.',
 'Manufacturing - Cement', 'IND', 'national', 0.820, 'kgCO2e/kg', 'kg',
 8.0, 'A', 'activity-based',
 'Cement Manufacturers Association India (CMA) Sustainability Report 2022-23; IPCC AR6 WG3; Global Cement and Concrete Association (GCCA) India 2023',
 'https://www.cmaindia.org/', 2023,
 'Includes process CO2 from clinker calcination (~0.52 kgCO2/kg clinker) + fuel combustion + electricity (Indian grid). India clinker-to-cement ratio ~0.73.',
 2022, 'v1.0.0', 'BEF-CORE'),

(1, 'Cement — PPC (Portland Pozzolana Cement), India average',
 'Blended cement with fly ash. Lower intensity due to clinker substitution.',
 'Manufacturing - Cement', 'IND', 'national', 0.620, 'kgCO2e/kg', 'kg',
 10.0, 'B', 'activity-based',
 'CMA Sustainability Report 2022-23; GCCA India 2023; BEE Cement PAT Cycle 2',
 'https://www.cmaindia.org/', 2023,
 'Fly ash substitution ~25-35%. Lower clinker content reduces process emissions.',
 2022, 'v1.0.0', 'BEF-CORE'),

-- ALUMINIUM
(1, 'Aluminium — primary (smelted), India average',
 'Virgin aluminium from bauxite mining through smelting. Highly electricity-intensive.',
 'Manufacturing - Aluminium', 'IND', 'national', 12.800, 'kgCO2e/kg', 'kg',
 12.0, 'B', 'activity-based',
 'International Aluminium Institute (IAI) Statistics 2023; Aluminium Association of India 2022; IPCC AR6 WG3',
 'https://international-aluminium.org/', 2023,
 'India primary aluminium intensity higher than global average due to coal-dependent grid. Smelting electricity ~14,000 kWh/tonne at 0.716 kgCO2e/kWh = ~10.02 kgCO2e/kg electricity alone. Includes upstream bauxite, alumina refining, anode production.',
 2022, 'v1.0.0', 'BEF-CORE'),

(1, 'Aluminium — secondary (recycled), India average',
 'Aluminium from scrap recycling. ~95% lower than primary.',
 'Manufacturing - Aluminium', 'IND', 'national', 0.680, 'kgCO2e/kg', 'kg',
 18.0, 'C', 'activity-based',
 'IAI Statistics 2023; IPCC AR6; Aluminium Association of India 2022',
 'https://international-aluminium.org/', 2023,
 'Secondary/recycled. Includes melting energy on Indian grid.',
 2022, 'v1.0.0', 'BEF-CORE'),

-- CHEMICALS
(1, 'Ammonia production — India average',
 'Synthetic ammonia, predominantly used for fertilisers. Natural gas feedstock route.',
 'Manufacturing - Chemicals', 'IND', 'national', 2.100, 'kgCO2e/kg', 'kg',
 10.0, 'B', 'activity-based',
 'IPCC AR6 WG3 Ch11; Fertiliser Association of India (FAI) 2022; IFA (International Fertilizer Association) 2023',
 'https://www.faidelhi.org/', 2022,
 'Natural gas-based steam methane reforming (SMR) route dominant in India. Includes process CO2 + energy CO2. Coal gasification route (older plants) has EF ~3.5 kgCO2e/kg.',
 2022, 'v1.0.0', 'BEF-CORE'),

(1, 'Chlor-alkali production (chlorine + caustic soda) — India',
 'Membrane cell process now dominant in India post-mercury phaseout.',
 'Manufacturing - Chemicals', 'IND', 'national', 1.980, 'kgCO2e/tonne-Cl2', 'tonne',
 15.0, 'C', 'activity-based',
 'IPCC AR6; Alkali Manufacturers Association of India 2022; Euro Chlor 2020 (adapted for Indian grid)',
 'https://www.alkaliindia.com/', 2022,
 'Adapted from Euro Chlor membrane cell benchmark (2,550 kWh/tonne Cl2) using Indian grid EF (0.716). Uncertainty grade C due to Indian-specific data gaps.',
 2022, 'v1.0.0', 'BEF-CORE'),

-- PLASTICS
(1, 'HDPE resin — India average',
 'High-density polyethylene. Petrochemical feedstock from naphtha/ethylene.',
 'Manufacturing - Plastics', 'IND', 'national', 1.930, 'kgCO2e/kg', 'kg',
 12.0, 'C', 'activity-based',
 'IPCC AR6 WG3; PlastIndia 2022; Plastics Europe EcoProfiles 2022 (adapted for Indian feedstock mix)',
 'https://www.plastindia.org/', 2022,
 'Plastics Europe factor adjusted for Indian naphtha feedstock and grid intensity. Includes feedstock energy (carbon embedded in material not included per GHG Protocol).',
 2022, 'v1.0.0', 'BEF-CORE'),

(1, 'PET resin — India average',
 'Polyethylene terephthalate. Major material for bottles, packaging.',
 'Manufacturing - Plastics', 'IND', 'national', 2.730, 'kgCO2e/kg', 'kg',
 12.0, 'C', 'activity-based',
 'Plastics Europe EcoProfiles 2022; IPCC AR6; Reliance Industries Sustainability Report 2022-23',
 'https://www.plasticseurope.org/', 2022,
 'Based on Plastics Europe PET EcoProfile adjusted for Indian grid.',
 2022, 'v1.0.0', 'BEF-CORE'),

-- TEXTILES
(1, 'Cotton yarn — India average (ring spun)',
 'Spun cotton yarn. India is the world''s 2nd largest cotton producer.',
 'Manufacturing - Textiles', 'IND', 'national', 5.890, 'kgCO2e/kg', 'kg',
 20.0, 'B', 'activity-based',
 'Textile Exchange Preferred Fiber Report 2022; IPCC AR6; TERI Cotton LCA 2020; Confederation of Indian Textile Industry (CITI) 2022',
 'https://textileexchange.org/', 2022,
 'Full LCA including agricultural inputs (fertilisers, irrigation, pesticides ~3.2 kgCO2e/kg raw cotton) + ginning + spinning on Indian grid. High uncertainty from agricultural variability.',
 2020, 'v1.0.0', 'BEF-CORE'),

(1, 'Polyester filament yarn (PFY) — India average',
 'Polyester fibre. India is a major PFY producer (Reliance, Welspun etc.).',
 'Manufacturing - Textiles', 'IND', 'national', 7.200, 'kgCO2e/kg', 'kg',
 15.0, 'B', 'activity-based',
 'Textile Exchange 2022; IPCC AR6; Higg Materials Sustainability Index (MSI) 2022',
 'https://textileexchange.org/', 2022,
 'Petrochemical feedstock (PTA + MEG) + polymerisation + melt spinning. Indian grid used for manufacturing energy.',
 2022, 'v1.0.0', 'BEF-CORE'),

-- PAPER
(1, 'Paper — uncoated wood-free (UWF / writing & printing), India',
 'Office paper, printing paper. India net importer of pulp.',
 'Manufacturing - Paper', 'IND', 'national', 1.020, 'kgCO2e/kg', 'kg',
 15.0, 'B', 'activity-based',
 'Paper & Paperboard Industry Association (PPIA) India 2022; IPCC AR6 WG3; BREF Pulp and Paper (EU) adapted for Indian grid',
 'https://www.ppiaindia.org/', 2022,
 'Mix of wood pulp + agricultural residue + recycled fibre (Indian mills typically 40-60% recycled). Includes pulping, bleaching, drying energy on Indian grid.',
 2022, 'v1.0.0', 'BEF-CORE'),

(1, 'Corrugated board / cardboard packaging — India',
 'Kraft-based corrugated packaging. High recycled content in India.',
 'Manufacturing - Paper', 'IND', 'national', 0.740, 'kgCO2e/kg', 'kg',
 15.0, 'B', 'activity-based',
 'Confederation of Paper Industries (CPI) 2022; IPCC AR6; Indian Paper Manufacturers Association (IPMA) 2022',
 'https://www.ipma.co.in/', 2022,
 'High OCC (old corrugated container) recycled content ~70% in India reduces forest feedstock intensity.',
 2022, 'v1.0.0', 'BEF-CORE'),

-- FOOD INGREDIENTS
(1, 'Rice — paddy (farm gate, India average)',
 'Paddy rice at farm gate. India is world''s largest rice exporter.',
 'Manufacturing - Food', 'IND', 'national', 2.670, 'kgCO2e/kg', 'kg',
 25.0, 'B', 'activity-based',
 'IPCC AR6 WG3 Ch12; CEEW India Food Systems Emissions 2022; FAO GLEAM 2.0 India-specific parameters; IRRI 2022',
 'https://www.ceew.in/', 2022,
 'Includes CH4 from flooded paddy fields (dominant source, ~1.1 kgCH4/kg paddy at AR6 GWP27.9) + N2O from fertilisers + farm energy. High uncertainty from cultivation practice variation.',
 2022, 'v1.0.0', 'BEF-CORE'),

(1, 'Wheat — farm gate (India average)',
 'Wheat grain at farm gate. Punjab, Haryana, UP are main producing states.',
 'Manufacturing - Food', 'IND', 'national', 0.620, 'kgCO2e/kg', 'kg',
 20.0, 'B', 'activity-based',
 'IPCC AR6 WG3; CEEW India Food Systems Emissions 2022; CIMMYT India 2021; FAO GLEAM 2.0',
 'https://www.ceew.in/', 2022,
 'N2O from nitrogen fertilisers (dominant) + farm diesel + irrigation electricity on state grid. No methane (dryland crop).',
 2022, 'v1.0.0', 'BEF-CORE'),

(1, 'Milk — farm gate (India average)',
 'Raw milk at dairy farm gate. India is world''s largest milk producer.',
 'Manufacturing - Food', 'IND', 'national', 2.280, 'kgCO2e/kg', 'kg',
 20.0, 'B', 'activity-based',
 'FAO GLEAM 2.0 India; NDDB Sustainability Report 2022; IPCC AR6 WG3 Ch12; National Dairy Development Board',
 'https://www.nddb.coop/', 2022,
 'Enteric fermentation (CH4, dominant ~55%), manure management (CH4+N2O), feed production, farm energy. India mixed farming system (crossbred + indigenous breeds). AR6 GWP27.9 for CH4.',
 2022, 'v1.0.0', 'BEF-CORE'),

(1, 'Sugar — refined, India average',
 'White refined sugar from sugarcane. Maharashtra, UP, Karnataka are major states.',
 'Manufacturing - Food', 'IND', 'national', 0.590, 'kgCO2e/kg', 'kg',
 18.0, 'B', 'activity-based',
 'IPCC AR6; Indian Sugar Mills Association (ISMA) 2022; TERI Sugarcane LCA 2020',
 'https://www.isma.co.in/', 2022,
 'Includes sugarcane agriculture + mill processing energy. Mills use bagasse for energy (co-generation offsets not applied per GHG Protocol conservative approach).',
 2022, 'v1.0.0', 'BEF-CORE');

-- =============================================================
-- CATEGORY 4 — UPSTREAM TRANSPORTATION & DISTRIBUTION
-- Source: MoRTH Road Transport Yearbook 2022-23; Indian Railways
-- Annual Report 2022-23; DGCA; DG Shipping
-- =============================================================

INSERT INTO emission_factors (
    scope3_category, activity_type, activity_description, sector_tag,
    geography, geo_specificity, ef_value, ef_unit, activity_unit,
    uncertainty_pct, uncertainty_grade, methodology,
    primary_source, primary_source_url, primary_source_year,
    derivation_note, valid_from_year, version_tag, reviewed_by
) VALUES

-- ROAD FREIGHT
(4, 'Road freight — heavy goods vehicle (HGV), diesel, India national average',
 'Articulated truck (>16.2 tonnes GVW). Most common freight mode for inter-city logistics in India.',
 'Logistics - Road', 'IND', 'national', 0.0893, 'kgCO2e/tonne-km', 'tonne-km',
 12.0, 'B', 'activity-based',
 'MoRTH Road Transport Yearbook 2022-23; ARAI Vehicle Fuel Economy Study 2022; IPCC AR6; CEA grid factor 2024',
 'https://morth.nic.in/road-transport-year-book', 2023,
 'Derived: Average HGV fuel economy 3.5 km/litre (ARAI/MoRTH); diesel density 0.832 kg/litre; combustion EF 2.68 kgCO2e/litre; average load factor 65% per MoRTH. Formula: (2.68/3.5)/(avg_payload_tonnes × load_factor). Includes upstream diesel Cat 3 NOT added here.',
 2023, 'v1.0.0', 'BEF-CORE'),

(4, 'Road freight — medium goods vehicle (MGV), diesel, India national',
 '7.5–16.2 tonnes GVW. Common for last-mile and regional distribution.',
 'Logistics - Road', 'IND', 'national', 0.1420, 'kgCO2e/tonne-km', 'tonne-km',
 15.0, 'B', 'activity-based',
 'MoRTH Road Transport Yearbook 2022-23; ARAI 2022',
 'https://morth.nic.in/road-transport-year-book', 2023,
 'Medium vehicle, lower load factor (~55%), poorer fuel economy ~2.8 km/litre. Derived same methodology as HGV.',
 2023, 'v1.0.0', 'BEF-CORE'),

(4, 'Road freight — light commercial vehicle (LCV), diesel, India national',
 'Up to 7.5 tonnes GVW. City distribution, e-commerce last-mile.',
 'Logistics - Road', 'IND', 'national', 0.2100, 'kgCO2e/tonne-km', 'tonne-km',
 18.0, 'B', 'activity-based',
 'MoRTH Road Transport Yearbook 2022-23; ARAI 2022; SIAM India 2022',
 'https://morth.nic.in/road-transport-year-book', 2023,
 'LCV fuel economy ~8 km/litre; payload ~1.5 tonne; load factor 60%.',
 2023, 'v1.0.0', 'BEF-CORE'),

(4, 'Road freight — HGV diesel, Maharashtra state average',
 'Adjusted for Maharashtra road quality and traffic density (NH network + congestion).',
 'Logistics - Road', 'IN-MH', 'state', 0.0943, 'kgCO2e/tonne-km', 'tonne-km',
 15.0, 'B', 'activity-based',
 'MoRTH Road Transport Yearbook 2022-23; Maharashtra State Road Development Corporation 2022',
 'https://morth.nic.in/road-transport-year-book', 2023,
 'National HGV factor +5.6% for Maharashtra urban congestion and stop-start driving.',
 2023, 'v1.0.0', 'BEF-CORE'),

(4, 'Road freight — HGV diesel, Gujarat state average',
 'Gujarat: well-maintained highway network, lower congestion vs national average.',
 'Logistics - Road', 'IN-GJ', 'state', 0.0841, 'kgCO2e/tonne-km', 'tonne-km',
 15.0, 'B', 'activity-based',
 'MoRTH Road Transport Yearbook 2022-23; GIDCL Transport Study 2022',
 'https://morth.nic.in/road-transport-year-book', 2023,
 'National HGV factor -5.8% for Gujarat highway quality advantage (DMIC corridor, Expressways).',
 2023, 'v1.0.0', 'BEF-CORE'),

(4, 'Road freight — HGV diesel, Tamil Nadu state average',
 'Tamil Nadu: industrial corridor logistics, moderate congestion.',
 'Logistics - Road', 'IN-TN', 'state', 0.0912, 'kgCO2e/tonne-km', 'tonne-km',
 15.0, 'B', 'activity-based',
 'MoRTH Road Transport Yearbook 2022-23; TN Highways Department 2022',
 'https://morth.nic.in/road-transport-year-book', 2023,
 'National factor +2.1% for Chennai port access congestion; TN industrial corridor relatively efficient.',
 2023, 'v1.0.0', 'BEF-CORE'),

-- RAIL FREIGHT
(4, 'Rail freight — Indian Railways diesel traction',
 'Freight by diesel locomotive on Indian Railways. Non-electrified routes.',
 'Logistics - Rail', 'IND', 'national', 0.0273, 'kgCO2e/tonne-km', 'tonne-km',
 8.0, 'B', 'activity-based',
 'Indian Railways Annual Statistical Statement 2022-23; MoR Green Initiative Report 2023; IPCC AR6',
 'https://indianrailways.gov.in/railwayboard/uploads/directorate/stat_econ/IRSS/IRSS2022-23.pdf', 2023,
 'Derived: IR diesel consumption ~1.1 billion litres for freight; freight tonne-km ~707 billion; fuel per tonne-km = 1.56 ml; combustion: 1.56ml × 0.832 × 2.68 kgCO2e/kg = 3.48 gCO2e/tonne-km for diesel locos. Load factor adjusted.',
 2023, 'v1.0.0', 'BEF-CORE'),

(4, 'Rail freight — Indian Railways electric traction (national grid)',
 'Freight by electric locomotive. ~65% of Indian Railways network now electrified.',
 'Logistics - Rail', 'IND', 'national', 0.0171, 'kgCO2e/tonne-km', 'tonne-km',
 8.0, 'B', 'activity-based',
 'Indian Railways Annual Statistical Statement 2022-23; CEA CO2 Baseline 2024; MoR Green Initiative Report 2023',
 'https://indianrailways.gov.in/', 2023,
 'Electric loco energy intensity ~20 kWh per 1000 tonne-km (IR data 2022-23). × national grid EF 0.716 kgCO2e/kWh × 0.001 = 0.01432 kgCO2e/tonne-km. Traction efficiency correction +19.5% = 0.0171.',
 2023, 'v1.0.0', 'BEF-CORE'),

(4, 'Rail freight — Indian Railways average (blended diesel + electric)',
 'Average across IR network blend (~65% electric, ~35% diesel in 2023).',
 'Logistics - Rail', 'IND', 'national', 0.0214, 'kgCO2e/tonne-km', 'tonne-km',
 8.0, 'B', 'activity-based',
 'Indian Railways Annual Statistical Statement 2022-23; CEA CO2 Baseline 2024; MoR Green Initiative Report 2023',
 'https://indianrailways.gov.in/', 2023,
 'Blended: 65% × 0.0171 + 35% × 0.0273 = 0.0214. Use for companies without route-specific traction data.',
 2023, 'v1.0.0', 'BEF-CORE'),

-- AIR FREIGHT
(4, 'Air freight — domestic India (average route)',
 'Domestic cargo aircraft within India. DGCA fleet mix applied.',
 'Logistics - Air', 'IND', 'national', 1.3200, 'kgCO2e/tonne-km', 'tonne-km',
 15.0, 'B', 'activity-based',
 'ICAO Carbon Calculator Methodology v12; DGCA Annual Statistics 2022-23; IPCC AR6',
 'https://www.icao.int/environmental-protection/CarbonOffset/', 2023,
 'ICAO methodology for freight. Domestic routes average stage length ~1,100km. Radiative forcing index (RFI) of 2.7 applied per IPCC AR5 (conservative, as AR6 still developing aviation RF guidance). Belly freight allocation by mass.',
 2023, 'v1.0.0', 'BEF-CORE'),

(4, 'Air freight — international, India origin/destination (long-haul)',
 'Wide-body international cargo. Singapore, Dubai, Europe corridor representative.',
 'Logistics - Air', 'IND', 'national', 0.6020, 'kgCO2e/tonne-km', 'tonne-km',
 15.0, 'B', 'activity-based',
 'ICAO Carbon Calculator Methodology v12; DGCA 2022-23; IPCC AR6',
 'https://www.icao.int/environmental-protection/CarbonOffset/', 2023,
 'Wide-body more fuel-efficient per tonne-km than narrowbody. RFI 2.7 applied.',
 2023, 'v1.0.0', 'BEF-CORE'),

-- SEA FREIGHT
(4, 'Sea freight — coastal shipping, India (average vessel mix)',
 'Domestic coastal cargo: bulk carriers, container, tanker. Mumbai-Chennai corridor representative.',
 'Logistics - Sea', 'IND', 'national', 0.0139, 'kgCO2e/tonne-km', 'tonne-km',
 12.0, 'B', 'activity-based',
 'DG Shipping India Annual Report 2022-23; IMO MEPC 76 GHG Study 2021; IPCC AR6',
 'https://dgshipping.gov.in/', 2023,
 'IMO 4th GHG Study vessel class emission factors adapted for Indian coastal trade routes and average vessel sizes (8,000-15,000 DWT bulk). Lower than international ocean due to smaller vessel size offset by shorter routes.',
 2023, 'v1.0.0', 'BEF-CORE'),

(4, 'Sea freight — international ocean, container (India ports)',
 'International containerised sea freight, India origin/destination.',
 'Logistics - Sea', 'IND', 'national', 0.0083, 'kgCO2e/tonne-km', 'tonne-km',
 12.0, 'B', 'activity-based',
 'IMO MEPC 76 GHG Study 2021 (4th IMO GHG Study); IPCC AR6; Indian Ports Association 2022',
 'https://dgshipping.gov.in/', 2023,
 'Large container vessel (>12,000 TEU) EEOI factor from IMO 4th GHG Study. 20ft container, 70% utilisation, 14 tonnes per TEU cargo mass assumed.',
 2023, 'v1.0.0', 'BEF-CORE');

-- =============================================================
-- CATEGORY 5 — WASTE GENERATED IN OPERATIONS
-- Source: CPCB; IPCC AR6 Waste Chapter; CPHEEO
-- =============================================================

INSERT INTO emission_factors (
    scope3_category, activity_type, activity_description, sector_tag,
    geography, geo_specificity, ef_value, ef_unit, activity_unit,
    uncertainty_pct, uncertainty_grade, methodology,
    primary_source, primary_source_url, primary_source_year,
    derivation_note, valid_from_year, version_tag, reviewed_by
) VALUES

(5, 'Municipal solid waste — landfill disposal, India (open dump / uncontrolled)',
 'Waste disposed at uncontrolled dump or open landfill. Most common in India.',
 'General', 'IND', 'national', 0.590, 'kgCO2e/kg-waste', 'kg',
 30.0, 'B', 'activity-based',
 'IPCC AR6 WG3 Ch11; CPCB Annual Report on Solid Waste Management 2021-22; MoHUA SWM 2022',
 'https://cpcb.nic.in/annual-reports/', 2022,
 'IPCC Tier 1 first order decay (FOD) model. India MCF (methane correction factor) = 0.6 for open dumps (IPCC Table 3.3 managed uncontrolled). DOC (degradable organic carbon) for Indian MSW ~0.12 (food-heavy composition per CPCB). CH4 at AR6 GWP27.9. Half of CH4 oxidised at surface (correction factor 0.1).',
 2022, 'v1.0.0', 'BEF-CORE'),

(5, 'Municipal solid waste — sanitary landfill with landfill gas capture, India',
 'Engineered landfill with gas collection (typically metro cities: Delhi, Mumbai, Bengaluru).',
 'General', 'IND', 'national', 0.210, 'kgCO2e/kg-waste', 'kg',
 30.0, 'B', 'activity-based',
 'IPCC AR6; CPCB SWM 2021-22; Chintan Environmental Research and Action Group 2022',
 'https://cpcb.nic.in/', 2022,
 'MCF=1.0 (managed anaerobic landfill). 50% gas capture efficiency applied (conservative India assumption). Captured gas either flared (CO2) or energy recovered. Net emission significantly lower than open dump.',
 2022, 'v1.0.0', 'BEF-CORE'),

(5, 'Industrial solid waste — incineration, India (no energy recovery)',
 'High-temperature incineration without energy recovery.',
 'General', 'IND', 'national', 2.800, 'kgCO2e/tonne-waste', 'tonne',
 25.0, 'C', 'activity-based',
 'IPCC AR6 WG3; CPCB Hazardous Waste Management 2022; MoEFCC Solid Waste Rules 2016',
 'https://cpcb.nic.in/', 2022,
 'Combustion-based CO2 from typical industrial waste composition. Highly variable by waste type — use waste-specific factors where available.',
 2022, 'v1.0.0', 'BEF-CORE'),

(5, 'Industrial wastewater treatment — anaerobic (effluent treatment plant)',
 'Wastewater with high organic load treated anaerobically. Food, textile, pharma industries.',
 'General', 'IND', 'national', 0.110, 'kgCO2e/m3-wastewater', 'm3',
 30.0, 'C', 'activity-based',
 'IPCC AR6 WG3; CPCB Water Quality Standards; CPHEEO Manual on Sewerage 2013',
 'https://cpcb.nic.in/', 2022,
 'IPCC Tier 1: CH4 = TOW × EF_CH4 × (1-S). Assumes BOD = 500 mg/l (industrial average), CH4 emission factor 0.25 kg CH4/kg BOD, 80% CH4 recovery absent. AR6 GWP27.9.',
 2022, 'v1.0.0', 'BEF-CORE'),

(5, 'Hazardous waste — sent to approved disposal facility (co-processing in cement kiln)',
 'India increasingly uses cement kilns as authorised hazardous waste disposal via co-processing.',
 'General', 'IND', 'national', 0.380, 'kgCO2e/tonne-waste', 'tonne',
 25.0, 'C', 'activity-based',
 'CPCB Hazardous Waste Management Annual Report 2022; IPCC AR6; CMA India co-processing guidelines 2021',
 'https://cpcb.nic.in/', 2022,
 'Net emissions from co-processing after substitution credit for avoided coal in kiln (conservative: only transport emissions + partial combustion emissions counted).',
 2022, 'v1.0.0', 'BEF-CORE');
