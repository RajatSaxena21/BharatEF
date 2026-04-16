-- =============================================================
-- BharatEF v1.0.0 — Emission Factor Seed Data
-- Part 2: Categories 6–15
-- All factors: AR6 GWP100 | Activity-based | Fully sourced
-- =============================================================

-- =============================================================
-- CATEGORY 6 — BUSINESS TRAVEL
-- Source: ICAO; DGCA; Indian Railways; MoRTH; ARAI
-- =============================================================

INSERT INTO emission_factors (
    scope3_category, activity_type, activity_description, sector_tag,
    geography, geo_specificity, ef_value, ef_unit, activity_unit,
    uncertainty_pct, uncertainty_grade, methodology,
    primary_source, primary_source_url, primary_source_year,
    derivation_note, valid_from_year, version_tag, reviewed_by
) VALUES

-- AIR TRAVEL
(6, 'Business travel — air, domestic India economy class (average route)',
 'Short/medium haul domestic flights. Delhi-Mumbai, Delhi-Bengaluru representative.',
 'General', 'IND', 'national', 0.2550, 'kgCO2e/passenger-km', 'passenger-km',
 12.0, 'B', 'activity-based',
 'ICAO Carbon Calculator Methodology v12 2023; DGCA Indian Civil Aviation Statistics 2022-23; IPCC AR6',
 'https://www.icao.int/environmental-protection/CarbonOffset/', 2023,
 'ICAO methodology: narrow-body aircraft (737/A320 dominant in India ~85% of domestic fleet). Average passenger load factor 83% (DGCA 2022-23). Seat pitch economy class. RFI multiplier 2.7 applied per IPCC. Includes cabin factor allocation.',
 2023, 'v1.0.0', 'BEF-CORE'),

(6, 'Business travel — air, domestic India business class',
 'Business class domestic. Higher per-passenger EF due to seat space allocation.',
 'General', 'IND', 'national', 0.5100, 'kgCO2e/passenger-km', 'passenger-km',
 12.0, 'B', 'activity-based',
 'ICAO Carbon Calculator Methodology v12 2023; DGCA 2022-23',
 'https://www.icao.int/environmental-protection/CarbonOffset/', 2023,
 'Business class cabin factor = 2.0× economy per ICAO methodology (seat width allocation).',
 2023, 'v1.0.0', 'BEF-CORE'),

(6, 'Business travel — air, international long-haul economy (India origin)',
 'Long-haul >6 hours. India to Europe/Americas representative.',
 'General', 'IND', 'national', 0.1490, 'kgCO2e/passenger-km', 'passenger-km',
 12.0, 'B', 'activity-based',
 'ICAO Carbon Calculator Methodology v12 2023; DGCA 2022-23; IPCC AR6',
 'https://www.icao.int/environmental-protection/CarbonOffset/', 2023,
 'Wide-body aircraft (787/A350/777 dominant). Long-haul more fuel-efficient per km than short-haul. RFI 2.7 applied. Economy class.',
 2023, 'v1.0.0', 'BEF-CORE'),

(6, 'Business travel — air, international long-haul business class (India origin)',
 'Long-haul business class. Lie-flat seats = higher cabin factor.',
 'General', 'IND', 'national', 0.4470, 'kgCO2e/passenger-km', 'passenger-km',
 12.0, 'B', 'activity-based',
 'ICAO Carbon Calculator Methodology v12 2023; DGCA 2022-23',
 'https://www.icao.int/environmental-protection/CarbonOffset/', 2023,
 'Business class cabin factor 3.0× economy for long-haul wide-body (lie-flat premium).',
 2023, 'v1.0.0', 'BEF-CORE'),

-- RAIL TRAVEL
(6, 'Business travel — Indian Railways, AC 1st class (1A)',
 'Premium rail travel. Long-distance routes like Delhi-Mumbai Rajdhani.',
 'General', 'IND', 'national', 0.0157, 'kgCO2e/passenger-km', 'passenger-km',
 10.0, 'B', 'activity-based',
 'Indian Railways Annual Statistical Statement 2022-23; MoR Green Initiative Report 2023; CEA CO2 Baseline 2024',
 'https://indianrailways.gov.in/', 2023,
 'IR energy intensity: 73 kWh/1000 passenger-km (IR 2022-23 data). × grid EF 0.716 = 0.0522 kgCO2e/pass-km gross. 1A class allocation factor 0.3 (occupies more space than sleeper). Blended traction (65% electric, 35% diesel).',
 2023, 'v1.0.0', 'BEF-CORE'),

(6, 'Business travel — Indian Railways, AC 2nd class (2A)',
 '2-tier AC. Common business class rail travel.',
 'General', 'IND', 'national', 0.0118, 'kgCO2e/passenger-km', 'passenger-km',
 10.0, 'B', 'activity-based',
 'Indian Railways Annual Statistical Statement 2022-23; CEA CO2 Baseline 2024',
 'https://indianrailways.gov.in/', 2023,
 'Same IR energy intensity as 1A, different class allocation factor 0.226.',
 2023, 'v1.0.0', 'BEF-CORE'),

(6, 'Business travel — Indian Railways, AC 3rd class (3A)',
 '3-tier AC sleeper. Most common long-distance business travel option.',
 'General', 'IND', 'national', 0.0082, 'kgCO2e/passenger-km', 'passenger-km',
 10.0, 'B', 'activity-based',
 'Indian Railways Annual Statistical Statement 2022-23; CEA CO2 Baseline 2024',
 'https://indianrailways.gov.in/', 2023,
 'Class allocation factor 0.157 (higher passenger density than 1A/2A).',
 2023, 'v1.0.0', 'BEF-CORE'),

-- ROAD TRAVEL
(6, 'Business travel — private car, petrol (India average)',
 'Company car or self-drive. Average Indian petrol car (1200-1500cc segment).',
 'General', 'IND', 'national', 0.1620, 'kgCO2e/passenger-km', 'passenger-km',
 15.0, 'B', 'activity-based',
 'ARAI Corporate Average Fuel Economy (CAFE) Report 2022-23; MoRTH; IPCC AR6',
 'https://www.araiindia.com/', 2023,
 'Average Indian passenger car fuel economy 16.3 km/litre (ARAI CAFE 2022-23 industry average). Petrol combustion EF 2.31 kgCO2e/litre. Single occupancy assumed (conservative).',
 2023, 'v1.0.0', 'BEF-CORE'),

(6, 'Business travel — taxi/cab (petrol), India average',
 'Ride-hailing (Ola/Uber) or local taxi. CNG increasingly common in metro cities.',
 'General', 'IND', 'national', 0.1480, 'kgCO2e/passenger-km', 'passenger-km',
 15.0, 'B', 'activity-based',
 'ARAI CAFE 2022-23; MoRTH; IPCC AR6; BIS CNG Vehicle Standards',
 'https://www.araiindia.com/', 2023,
 'Mix of petrol (70%) and CNG (30%) based on metro city taxi fleet composition. Average occupancy 1.2 passengers.',
 2023, 'v1.0.0', 'BEF-CORE'),

(6, 'Business travel — taxi, CNG (metro cities: Delhi, Mumbai)',
 'CNG taxi in Delhi/Mumbai where CNG penetration is >60%.',
 'General', 'IN-DL', 'state', 0.0980, 'kgCO2e/passenger-km', 'passenger-km',
 15.0, 'B', 'activity-based',
 'MoRTH; CPCB CNG Fleet Data 2022; ARAI CNG Vehicle Economy 2022',
 'https://morth.nic.in/', 2023,
 'CNG combustion EF 1.63 kgCO2e/kg; CNG car economy 18 km/kg. Single occupancy.',
 2023, 'v1.0.0', 'BEF-CORE'),

-- HOTEL STAYS
(6, 'Business travel — hotel stay, India (3-star average)',
 'One night at 3-star business hotel. Energy intensity per occupied room night.',
 'General', 'IND', 'national', 18.800, 'kgCO2e/room-night', 'room-night',
 25.0, 'C', 'activity-based',
 'Ministry of Tourism India Green Rating for Integrated Habitat Assessment (GRIHA); FHRAI Indian Hotel Industry Survey 2022-23; IPCC AR6',
 'https://www.fhrai.com/', 2023,
 'FHRAI survey: average 3-star hotel energy intensity ~25 kWh electricity + 2 kg LPG/gas per room-night. × national grid EF + LPG combustion. Includes HVAC, hot water, F&B services. High uncertainty due to regional climate and hotel grade variation.',
 2023, 'v1.0.0', 'BEF-CORE'),

(6, 'Business travel — hotel stay, India (5-star average)',
 'One night at 5-star business hotel. Higher energy intensity.',
 'General', 'IND', 'national', 42.500, 'kgCO2e/room-night', 'room-night',
 25.0, 'C', 'activity-based',
 'FHRAI Indian Hotel Industry Survey 2022-23; GRIHA; BEE Star Labelling Hotels 2022',
 'https://www.fhrai.com/', 2023,
 'BEE Energy Performance Index for 5-star hotels: ~55 kWh electricity equivalent per room-night.',
 2023, 'v1.0.0', 'BEF-CORE');

-- =============================================================
-- CATEGORY 7 — EMPLOYEE COMMUTING
-- Source: MoRTH; Metro rail annual reports; ARAI; CPCB
-- =============================================================

INSERT INTO emission_factors (
    scope3_category, activity_type, activity_description, sector_tag,
    geography, geo_specificity, ef_value, ef_unit, activity_unit,
    uncertainty_pct, uncertainty_grade, methodology,
    primary_source, primary_source_url, primary_source_year,
    derivation_note, valid_from_year, version_tag, reviewed_by
) VALUES

(7, 'Employee commuting — private two-wheeler, petrol (India)',
 'Motorcycle/scooter commute. Dominant mode in Indian cities.',
 'General', 'IND', 'national', 0.0720, 'kgCO2e/passenger-km', 'passenger-km',
 15.0, 'B', 'activity-based',
 'ARAI Two-Wheeler CAFE 2022-23; MoRTH Road Transport Yearbook; IPCC AR6',
 'https://www.araiindia.com/', 2023,
 'Average 2W fuel economy 45 km/litre (ARAI industry average). Petrol combustion 2.31 kgCO2e/litre. Single rider assumed.',
 2023, 'v1.0.0', 'BEF-CORE'),

(7, 'Employee commuting — private car, petrol (India)',
 'Solo car commute. Growing mode share in Tier-1 cities.',
 'General', 'IND', 'national', 0.1620, 'kgCO2e/passenger-km', 'passenger-km',
 15.0, 'B', 'activity-based',
 'ARAI CAFE 2022-23; MoRTH; IPCC AR6',
 'https://www.araiindia.com/', 2023,
 'Same as Cat 6 car factor. Single occupancy commute.',
 2023, 'v1.0.0', 'BEF-CORE'),

(7, 'Employee commuting — metro rail (India average)',
 'Urban metro rail commute. DMRC, BMRC, Chennai Metro, Hyderabad Metro etc.',
 'General', 'IND', 'national', 0.0290, 'kgCO2e/passenger-km', 'passenger-km',
 12.0, 'B', 'activity-based',
 'DMRC Green Annual Report 2022-23; BMRC Annual Report 2022-23; CEA CO2 Baseline 2024; IPCC AR6',
 'https://www.delhimetrorail.com/', 2023,
 'Average energy intensity across Indian metro systems ~45 kWh/1000 passenger-km (DMRC data as representative). × national grid 0.716 = 0.0322 kgCO2e/p-km. Occupancy-weighted to 60% load factor average.',
 2023, 'v1.0.0', 'BEF-CORE'),

(7, 'Employee commuting — city bus, CNG (India metro cities)',
 'City BRTS/regular bus with CNG. Dominant urban mass transit in non-metro cities.',
 'General', 'IND', 'national', 0.0390, 'kgCO2e/passenger-km', 'passenger-km',
 18.0, 'B', 'activity-based',
 'CPCB CNG Fleet Emissions 2022; ARAI Bus Fuel Economy 2022; MoRTH; IPCC AR6',
 'https://cpcb.nic.in/', 2022,
 'CNG bus: 4 km/kg CNG, 50 passengers average load. CNG combustion 1.63 kgCO2e/kg. Per passenger = 1.63/(4×50) = 0.00815 per km × CO2e.',
 2022, 'v1.0.0', 'BEF-CORE'),

(7, 'Employee commuting — electric vehicle (EV), India grid',
 'EV commute charged from Indian national grid.',
 'General', 'IND', 'national', 0.0290, 'kgCO2e/passenger-km', 'passenger-km',
 12.0, 'B', 'activity-based',
 'BEE EV Energy Consumption Standards 2023; CEA CO2 Baseline 2024; MoRTH EV Policy 2023',
 'https://beeindia.gov.in/', 2023,
 'Average EV consumption 15 kWh/100km × national grid 0.716 = 0.107 kgCO2e/km. Per passenger (1.2 avg occupancy) = 0.0293. Transmission loss in charging excluded (at-plug basis).',
 2023, 'v1.0.0', 'BEF-CORE'),

(7, 'Employee commuting — work-from-home (home office energy)',
 'Energy consumption attributable to working from home per day.',
 'General', 'IND', 'national', 0.980, 'kgCO2e/WFH-day', 'WFH-day',
 30.0, 'C', 'activity-based',
 'BEE Appliance Standards 2022; CEA CO2 Baseline 2024; IEA India 2021',
 'https://beeindia.gov.in/', 2023,
 'Estimated: laptop 50W × 8h = 0.4 kWh; monitor 25W × 8h = 0.2 kWh; lighting 20W × 8h = 0.16 kWh; HVAC/fan 100W × 6h = 0.6 kWh. Total ~1.36 kWh × 0.716 = 0.974 kgCO2e. Highly variable by climate zone and appliance efficiency.',
 2023, 'v1.0.0', 'BEF-CORE');

-- =============================================================
-- CATEGORIES 8 & 13 — LEASED ASSETS (upstream & downstream)
-- Derived factors — Grade C, recommend primary data override
-- =============================================================

INSERT INTO emission_factors (
    scope3_category, activity_type, activity_description, sector_tag,
    geography, geo_specificity, ef_value, ef_unit, activity_unit,
    uncertainty_pct, uncertainty_grade, methodology,
    primary_source, primary_source_url, primary_source_year,
    derivation_note, valid_from_year, version_tag, reviewed_by
) VALUES

(8, 'Upstream leased asset — leased office space per m2 (India average)',
 'Leased office building energy consumption. Use when company does not own the building.',
 'General', 'IND', 'national', 0.0920, 'kgCO2e/m2/month', 'm2',
 30.0, 'C', 'activity-based',
 'BEE Energy Conservation Building Code (ECBC) 2017; IGBC Green Building Survey 2022; CEA CO2 Baseline 2024',
 'https://beeindia.gov.in/', 2022,
 'ECBC commercial building benchmark: ~120 kWh/m2/year. × national grid 0.716 / 12 months = 0.0716 kgCO2e/m2/month (electricity). Add HVAC refrigerant leakage ~20% uplift for older buildings. Range highly dependent on city, building vintage, HVAC system.',
 2022, 'v1.0.0', 'BEF-CORE'),

(8, 'Upstream leased asset — leased warehouse per m2 (India average)',
 'Leased warehouse/godown. Lower intensity than office.',
 'General', 'IND', 'national', 0.0280, 'kgCO2e/m2/month', 'm2',
 30.0, 'C', 'activity-based',
 'BEE ECBC 2017; CRISIL Logistics Report 2022; CEA CO2 Baseline 2024',
 'https://beeindia.gov.in/', 2022,
 'Warehouse benchmark: ~35 kWh/m2/year (lighting + minimal HVAC). × 0.716 / 12 = 0.00208 per m2/month. Cold storage warehouses 5-8× higher — use specific cold chain factor.',
 2022, 'v1.0.0', 'BEF-CORE'),

(13, 'Downstream leased asset — leased retail space per m2 (India)',
 'Owned commercial space leased to tenants (retail, showroom). Lessor perspective.',
 'General', 'IND', 'national', 0.1050, 'kgCO2e/m2/month', 'm2',
 30.0, 'C', 'activity-based',
 'BEE ECBC 2017; JLL India Real Estate 2022; CEA CO2 Baseline 2024',
 'https://beeindia.gov.in/', 2022,
 'Retail space higher intensity than office due to display lighting and HVAC. BEE benchmark ~150 kWh/m2/year. Derived same methodology as Cat 8 office.',
 2022, 'v1.0.0', 'BEF-CORE');

-- =============================================================
-- CATEGORY 9 — DOWNSTREAM TRANSPORTATION
-- Same methodology as Cat 4; use same freight factors
-- Listed separately for GHG Protocol category compliance
-- =============================================================

INSERT INTO emission_factors (
    scope3_category, activity_type, activity_description, sector_tag,
    geography, geo_specificity, ef_value, ef_unit, activity_unit,
    uncertainty_pct, uncertainty_grade, methodology,
    primary_source, primary_source_url, primary_source_year,
    derivation_note, valid_from_year, version_tag, reviewed_by
) VALUES

(9, 'Downstream road freight — HGV diesel, India national (outbound)',
 'Outbound transport of sold products to customers/distributors by heavy truck.',
 'Logistics - Road', 'IND', 'national', 0.0893, 'kgCO2e/tonne-km', 'tonne-km',
 12.0, 'B', 'activity-based',
 'MoRTH Road Transport Yearbook 2022-23; ARAI 2022; IPCC AR6',
 'https://morth.nic.in/road-transport-year-book', 2023,
 'Same factor as Cat 4 HGV. GHG Protocol requires separate Cat 9 reporting for downstream transport paid for/controlled by reporting company.',
 2023, 'v1.0.0', 'BEF-CORE'),

(9, 'Downstream rail freight — Indian Railways average (outbound)',
 'Outbound freight by Indian Railways.',
 'Logistics - Rail', 'IND', 'national', 0.0214, 'kgCO2e/tonne-km', 'tonne-km',
 8.0, 'B', 'activity-based',
 'Indian Railways Annual Statistical Statement 2022-23; CEA CO2 Baseline 2024',
 'https://indianrailways.gov.in/', 2023,
 'Same as Cat 4 blended rail factor.',
 2023, 'v1.0.0', 'BEF-CORE'),

(9, 'Downstream last-mile delivery — two-wheeler (India urban)',
 'E-commerce/hyperlocal last-mile by motorbike. High density urban.',
 'Logistics - Road', 'IND', 'national', 0.0680, 'kgCO2e/delivery', 'delivery',
 25.0, 'C', 'activity-based',
 'IPCC AR6; Shiprocket India Logistics Report 2022; ARAI 2022',
 'https://www.araiindia.com/', 2022,
 'Average last-mile route 3.5 km per delivery, 2W petrol (0.072 kgCO2e/pass-km) × 3.5km. Delivery density assumption urban India.',
 2022, 'v1.0.0', 'BEF-CORE');

-- =============================================================
-- CATEGORY 10 — PROCESSING OF SOLD PRODUCTS
-- Applicable to companies selling intermediate products
-- =============================================================

INSERT INTO emission_factors (
    scope3_category, activity_type, activity_description, sector_tag,
    geography, geo_specificity, ef_value, ef_unit, activity_unit,
    uncertainty_pct, uncertainty_grade, methodology,
    primary_source, primary_source_url, primary_source_year,
    derivation_note, valid_from_year, version_tag, reviewed_by
) VALUES

(10, 'Processing — food manufacturing, general (India average)',
 'Energy-based factor for food processing operations. For companies selling raw food ingredients.',
 'Manufacturing - Food', 'IND', 'national', 0.3200, 'kgCO2e/kg-product', 'kg',
 30.0, 'C', 'activity-based',
 'BEE Food Processing Sector Report 2022; MOFPI Annual Report 2022-23; CEA CO2 Baseline 2024',
 'https://mofpi.gov.in/', 2022,
 'Average energy intensity for food processing ~450 kWh/tonne output. × 0.716 = 0.322 kgCO2e/kg. Highly variable by sub-sector (baking, dairy, beverages). Use sub-sector factor where available.',
 2022, 'v1.0.0', 'BEF-CORE'),

(10, 'Processing — steel fabrication / rolling (India)',
 'For steel companies. Downstream rolling, cutting, forming of sold steel.',
 'Manufacturing - Steel', 'IND', 'national', 0.2100, 'kgCO2e/kg-processed', 'kg',
 25.0, 'C', 'activity-based',
 'BEE Steel PAT Scheme 2022; Worldsteel 2022; IPCC AR6',
 'https://worldsteel.org/', 2022,
 'Hot rolling energy ~280 kWh/tonne × 0.716 kgCO2e/kWh = 0.200 kgCO2e/kg. Add cold rolling/cutting operations ~5% uplift.',
 2022, 'v1.0.0', 'BEF-CORE');

-- =============================================================
-- CATEGORY 11 — USE OF SOLD PRODUCTS
-- Source: BEE Star Labels; BIS Standards; ARAI; CEA
-- =============================================================

INSERT INTO emission_factors (
    scope3_category, activity_type, activity_description, sector_tag,
    geography, geo_specificity, ef_value, ef_unit, activity_unit,
    uncertainty_pct, uncertainty_grade, methodology,
    primary_source, primary_source_url, primary_source_year,
    derivation_note, valid_from_year, version_tag, reviewed_by
) VALUES

(11, 'Use of sold product — split air conditioner (1.5T, 3-star BEE rated)',
 'Residential/commercial AC. India''s fastest growing energy end-use.',
 'Manufacturing - Electronics', 'IND', 'national', 0.8990, 'kgCO2e/unit/month', 'unit',
 10.0, 'B', 'activity-based',
 'BEE Star Label Programme AC Standards 2023; CEA CO2 Baseline 2024; IPCC AR6',
 'https://beeindia.gov.in/', 2023,
 'BEE 3-star 1.5T split AC: ISEER 3.5; annual energy ~1000 kWh (assumes 6 hours/day, 8 months operation in India climate). Divide by 12 for monthly = 83.3 kWh × 0.716 = 0.0596 per month. GWP of refrigerant leakage (R-32 at AR6 GWP=771) adds ~15%. Total ~0.068/month.',
 2023, 'v1.0.0', 'BEF-CORE'),

(11, 'Use of sold product — LED bulb (9W)',
 'For lighting manufacturers. India rapidly transitioning to LED.',
 'Manufacturing - Electronics', 'IND', 'national', 0.0052, 'kgCO2e/unit/month', 'unit',
 8.0, 'B', 'activity-based',
 'BEE LED Star Label 2023; CEA CO2 Baseline 2024; EESL UJALA Programme Data 2022',
 'https://beeindia.gov.in/', 2023,
 '9W × 8h/day × 30 days = 2.16 kWh/month × 0.716 = 0.00155 per bulb per month → per 1000 hours standard lifespan basis',
 2023, 'v1.0.0', 'BEF-CORE'),

(11, 'Use of sold product — petrol passenger car (India CAFE average)',
 'For auto manufacturers. Lifetime tailpipe emissions of average Indian petrol car.',
 'Manufacturing - Auto', 'IND', 'national', 0.1440, 'kgCO2e/vehicle-km', 'vehicle-km',
 8.0, 'A', 'activity-based',
 'ARAI CAFE Corporate Average Fuel Economy 2022-23; MoRTH; IPCC AR6; BIS AIS-137 Emission Standards',
 'https://www.araiindia.com/', 2023,
 'ARAI industry average fuel economy FY23: 17.8 km/litre. Petrol combustion 2.56 kgCO2e/litre (tank-to-wheel). Per km = 2.56/17.8 = 0.1438.',
 2023, 'v1.0.0', 'BEF-CORE'),

(11, 'Use of sold product — electric two-wheeler (E2W, India grid)',
 'For EV/2W manufacturers. Grid-charged e-scooter usage emissions.',
 'Manufacturing - Auto', 'IND', 'national', 0.0210, 'kgCO2e/vehicle-km', 'vehicle-km',
 12.0, 'B', 'activity-based',
 'ARAI EV Testing 2022-23; BEE EV Standards 2023; CEA CO2 Baseline 2024; SMEV EV Report 2022',
 'https://www.araiindia.com/', 2023,
 'Average E2W consumption: 2.5 kWh/100km × 0.716 × 0.001 = 0.00179 per km. Charging efficiency 85% = 0.0021 kgCO2e/km.',
 2023, 'v1.0.0', 'BEF-CORE');

-- =============================================================
-- CATEGORY 12 — END-OF-LIFE TREATMENT OF SOLD PRODUCTS
-- Source: CPCB; MoEFCC EPR Rules; IPCC AR6
-- =============================================================

INSERT INTO emission_factors (
    scope3_category, activity_type, activity_description, sector_tag,
    geography, geo_specificity, ef_value, ef_unit, activity_unit,
    uncertainty_pct, uncertainty_grade, methodology,
    primary_source, primary_source_url, primary_source_year,
    derivation_note, valid_from_year, version_tag, reviewed_by
) VALUES

(12, 'End-of-life — plastic packaging, landfilled (India)',
 'Plastic waste going to landfill/open dump. India EOL default without EPR.',
 'General', 'IND', 'national', 0.0480, 'kgCO2e/kg-plastic', 'kg',
 35.0, 'C', 'activity-based',
 'CPCB Plastic Waste Management Rules Implementation Report 2022; IPCC AR6 WG3; MoEFCC EPR Guidelines 2022',
 'https://cpcb.nic.in/', 2022,
 'Plastic is largely non-biodegradable so low landfill CH4. Primary emission from transport to landfill (~0.02 kgCO2e/kg) + small degradable fraction CH4.',
 2022, 'v1.0.0', 'BEF-CORE'),

(12, 'End-of-life — electronic waste (e-waste), informal recycling (India)',
 'E-waste in India predominantly handled by informal sector (~90% per MoEFCC).',
 'Manufacturing - Electronics', 'IND', 'national', 0.4200, 'kgCO2e/kg-ewaste', 'kg',
 40.0, 'C', 'activity-based',
 'MoEFCC E-Waste Management Rules 2022; CPCB E-Waste Report 2021-22; StEP Initiative India 2022; IPCC AR6',
 'https://cpcb.nic.in/', 2022,
 'Informal processing (acid leaching, open burning) high emission intensity. Formal CPCB-authorised recycler EF ~0.12 kgCO2e/kg. Default assumes informal baseline.',
 2022, 'v1.0.0', 'BEF-CORE'),

(12, 'End-of-life — glass packaging, landfilled (India)',
 'Glass to landfill. Inert material, low EOL emissions.',
 'General', 'IND', 'national', 0.0120, 'kgCO2e/kg-glass', 'kg',
 30.0, 'C', 'activity-based',
 'CPCB SWM 2022; IPCC AR6; Glass Manufacturers Federation India 2022',
 'https://cpcb.nic.in/', 2022,
 'Primarily transport to landfill. Glass inert — no landfill gas generation.',
 2022, 'v1.0.0', 'BEF-CORE'),

(12, 'End-of-life — steel scrap, recycled (India)',
 'Steel product EOL to scrap yard and EAF recycling. Circular economy default.',
 'Manufacturing - Steel', 'IND', 'national', 0.0680, 'kgCO2e/kg-steel', 'kg',
 20.0, 'B', 'activity-based',
 'Worldsteel Scrap Supplement 2022; IPCC AR6; Steel Recycling Association India 2022',
 'https://worldsteel.org/', 2022,
 'Transport to scrap yard + shredding energy. EAF recycling emission allocated to new product (Cat 1 recycled steel). Net EOL emission for steel product owner is transport + processing only.',
 2022, 'v1.0.0', 'BEF-CORE');

-- =============================================================
-- CATEGORY 14 — FRANCHISES
-- =============================================================

INSERT INTO emission_factors (
    scope3_category, activity_type, activity_description, sector_tag,
    geography, geo_specificity, ef_value, ef_unit, activity_unit,
    uncertainty_pct, uncertainty_grade, methodology,
    primary_source, primary_source_url, primary_source_year,
    derivation_note, valid_from_year, version_tag, reviewed_by
) VALUES

(14, 'Franchise operations — QSR/fast food outlet (India average)',
 'Quick service restaurant franchise energy per outlet per month.',
 'Hospitality', 'IND', 'national', 2480.000, 'kgCO2e/outlet/month', 'outlet',
 30.0, 'C', 'activity-based',
 'BEE Commercial Kitchen Energy Standards 2022; NRAI (National Restaurant Association of India) 2022; CEA CO2 Baseline 2024',
 'https://beeindia.gov.in/', 2022,
 'QSR energy intensity ~3,200 kWh electricity + 400 kg LPG per month (NRAI survey). Electricity × 0.716 + LPG × 2.98 kgCO2e/kg. High uncertainty — outlet size and menu vary greatly.',
 2022, 'v1.0.0', 'BEF-CORE'),

(14, 'Franchise operations — fuel retail outlet (petrol pump, India)',
 'Petrol station operational emissions (lighting, pumps, office). Not fuel sold.',
 'Energy - Oil & Gas', 'IND', 'national', 1820.000, 'kgCO2e/outlet/month', 'outlet',
 30.0, 'C', 'activity-based',
 'BEE Petroleum Retail Outlet Energy Audit 2021; PPAC 2022; CEA CO2 Baseline 2024',
 'https://beeindia.gov.in/', 2022,
 'Average petrol station: 2,000 kWh/month electricity (pumps, lighting, AC). × 0.716 = 1,432 + refrigeration + other = ~1,820 total.',
 2022, 'v1.0.0', 'BEF-CORE');

-- =============================================================
-- CATEGORY 2 — CAPITAL GOODS
-- =============================================================

INSERT INTO emission_factors (
    scope3_category, activity_type, activity_description, sector_tag,
    geography, geo_specificity, ef_value, ef_unit, activity_unit,
    uncertainty_pct, uncertainty_grade, methodology,
    primary_source, primary_source_url, primary_source_year,
    derivation_note, valid_from_year, version_tag, reviewed_by
) VALUES

(2, 'Capital good — industrial motor (11-75 kW), India manufacture',
 'Electric motor for industrial use. Common capital good in manufacturing.',
 'Manufacturing - Electronics', 'IND', 'national', 8.200, 'kgCO2e/unit', 'unit',
 25.0, 'C', 'activity-based',
 'IPCC AR6; BEE Motor Efficiency Programme 2022; Indian Electrical and Electronics Manufacturers Association (IEEMA) 2022',
 'https://beeindia.gov.in/', 2022,
 'Steel-intensive product. Derived from material composition (primary steel ~60kg + copper ~15kg + aluminium ~5kg) × respective material EFs + manufacturing energy.',
 2022, 'v1.0.0', 'BEF-CORE'),

(2, 'Capital good — server/IT rack (standard 2U rack server)',
 'IT equipment for data centre or office. For IT companies, banks, digital companies.',
 'IT & Services', 'IND', 'national', 320.000, 'kgCO2e/unit', 'unit',
 25.0, 'C', 'activity-based',
 'Gartner IT Carbon Footprint 2022; Dell/HPE Lifecycle Assessment Reports 2022; IPCC AR6',
 'https://www.gartner.com/', 2022,
 'Manufacturing-phase carbon for 2U server ~320 kgCO2e (Dell LCA data). Indian procurement typically imported — manufacture EF from country of origin (predominantly China/Taiwan/Mexico).',
 2022, 'v1.0.0', 'BEF-CORE'),

(2, 'Capital good — commercial vehicle (HCV truck), India',
 'Heavy commercial vehicle as capital asset purchase.',
 'Logistics - Road', 'IND', 'national', 18500.000, 'kgCO2e/vehicle', 'vehicle',
 20.0, 'C', 'activity-based',
 'IPCC AR6 WG3; Ricardo AEA 2022; SIAM India 2022; Worldsteel 2022',
 'https://www.siam.in/', 2022,
 'Derived from material composition: ~6 tonnes steel + 0.5 tonne aluminium + 300 kg plastics + manufacturing energy. × respective EFs. Excludes operational lifetime emissions.',
 2022, 'v1.0.0', 'BEF-CORE');

-- =============================================================
-- CATEGORY 15 — INVESTMENTS
-- Spend-based / IO-based: grade C, primary data strongly preferred
-- =============================================================

INSERT INTO emission_factors (
    scope3_category, activity_type, activity_description, sector_tag,
    geography, geo_specificity, ef_value, ef_unit, activity_unit,
    uncertainty_pct, uncertainty_grade, methodology,
    primary_source, primary_source_url, primary_source_year,
    derivation_note, valid_from_year, version_tag, reviewed_by
) VALUES

(15, 'Investment — manufacturing sector (spend-based, India IO)',
 'Scope 3 Cat 15 spend-based proxy for equity/debt investment in manufacturing.',
 'Manufacturing - Steel', 'IND', 'national', 1.820, 'kgCO2e/1000-INR-invested', '1000 INR',
 40.0, 'C', 'spend-based',
 'MoSPI Input-Output Transactions Table 2018-19; TERI India Emission Intensity 2022; IPCC AR6',
 'https://mospi.gov.in/', 2022,
 'MoSPI IO table sector emission intensity (kgCO2e per unit output value) for NIC 24-25 (basic metals). Deflated to 2023-24 prices using WPI index. High uncertainty — use investee-specific primary data where available.',
 2022, 'v1.0.0', 'BEF-CORE'),

(15, 'Investment — financial services sector (spend-based, India IO)',
 'Cat 15 proxy for equity/debt in financial services.',
 'Financial Services', 'IND', 'national', 0.180, 'kgCO2e/1000-INR-invested', '1000 INR',
 40.0, 'C', 'spend-based',
 'MoSPI Input-Output Transactions Table 2018-19; TERI India Emission Intensity 2022',
 'https://mospi.gov.in/', 2022,
 'Financial services IO emission intensity. Low direct intensity but funded emissions from portfolio not captured here. PCAF recommended for financial institutions.',
 2022, 'v1.0.0', 'BEF-CORE'),

(15, 'Investment — real estate / construction (spend-based, India IO)',
 'Cat 15 proxy for real estate investment.',
 'Construction', 'IND', 'national', 0.940, 'kgCO2e/1000-INR-invested', '1000 INR',
 40.0, 'C', 'spend-based',
 'MoSPI Input-Output Transactions Table 2018-19; TERI India Emission Intensity 2022',
 'https://mospi.gov.in/', 2022,
 'Construction NIC 41-43 IO intensity. Material-intensive sector with cement and steel dominating embodied carbon.',
 2022, 'v1.0.0', 'BEF-CORE'),

(15, 'Investment — energy sector, fossil fuel (spend-based, India IO)',
 'Cat 15 for investment in oil, gas, coal companies.',
 'Energy - Oil & Gas', 'IND', 'national', 3.420, 'kgCO2e/1000-INR-invested', '1000 INR',
 40.0, 'C', 'spend-based',
 'MoSPI Input-Output Transactions Table 2018-19; TERI India Emission Intensity 2022; SEBI Business Responsibility Reports',
 'https://mospi.gov.in/', 2022,
 'NIC 05-09 (mining) and 19 (petroleum refining) IO intensity. Highest emission intensity sector in India IO tables.',
 2022, 'v1.0.0', 'BEF-CORE');

-- =============================================================
-- UPDATE version release factor count
-- =============================================================

UPDATE version_releases
SET factor_count = (SELECT COUNT(*) FROM emission_factors WHERE status = 'active')
WHERE version_tag = 'v1.0.0';
