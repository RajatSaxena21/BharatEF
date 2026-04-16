-- =============================================================
-- BharatEF — India Emission Factor Engine
-- Database Schema v1.0.0
-- License: MIT
-- https://github.com/bharatef/bharatef-core
-- =============================================================

-- Extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm"; -- for fuzzy search on activity_type

-- =============================================================
-- ENUM TYPES
-- =============================================================

CREATE TYPE scope3_methodology AS ENUM (
    'activity-based',
    'spend-based',
    'hybrid'
);

CREATE TYPE uncertainty_grade AS ENUM (
    'A', -- Peer-reviewed / primary measurement data
    'B', -- Government agency published data
    'C'  -- Derived / estimated / secondary source
);

CREATE TYPE factor_status AS ENUM (
    'active',
    'deprecated',
    'under-review'
);

CREATE TYPE gwp_version AS ENUM (
    'AR5',
    'AR6'
);

-- =============================================================
-- LOOKUP: SCOPE 3 CATEGORIES
-- =============================================================

CREATE TABLE scope3_categories (
    category_id         SMALLINT PRIMARY KEY,
    category_name       VARCHAR(100) NOT NULL,
    upstream_downstream VARCHAR(12) NOT NULL CHECK (upstream_downstream IN ('upstream','downstream')),
    description         TEXT
);

INSERT INTO scope3_categories VALUES
(1,  'Purchased goods and services',               'upstream',   'Extraction, production, and transportation of goods/services purchased'),
(2,  'Capital goods',                              'upstream',   'Extraction, production, and transportation of capital goods purchased'),
(3,  'Fuel and energy-related activities',         'upstream',   'Upstream emissions from fuel and energy not in Scope 1 or 2'),
(4,  'Upstream transportation and distribution',   'upstream',   'Transportation of purchased products between suppliers and company'),
(5,  'Waste generated in operations',              'upstream',   'Disposal and treatment of waste generated in operations'),
(6,  'Business travel',                            'upstream',   'Employee travel for business purposes'),
(7,  'Employee commuting',                         'upstream',   'Transportation of employees between home and work'),
(8,  'Upstream leased assets',                     'upstream',   'Operation of assets leased by the company (not in Scope 1/2)'),
(9,  'Downstream transportation and distribution', 'downstream', 'Transportation of sold products after point of sale'),
(10, 'Processing of sold products',                'downstream', 'Processing of intermediate products sold to third parties'),
(11, 'Use of sold products',                       'downstream', 'End use of goods and services sold'),
(12, 'End-of-life treatment of sold products',     'downstream', 'Waste disposal and treatment of sold products at end of life'),
(13, 'Downstream leased assets',                   'downstream', 'Operation of assets owned and leased to others'),
(14, 'Franchises',                                 'downstream', 'Operation of franchises not included in Scope 1/2'),
(15, 'Investments',                                'downstream', 'Investments including equity, debt, project finance');

-- =============================================================
-- LOOKUP: INDIAN STATES (ISO 3166-2:IN)
-- =============================================================

CREATE TABLE indian_geographies (
    geo_code        VARCHAR(10) PRIMARY KEY,
    geo_name        VARCHAR(80) NOT NULL,
    geo_type        VARCHAR(20) NOT NULL CHECK (geo_type IN ('national','state','ut','region')),
    region_zone     VARCHAR(20) -- Northern / Southern / Eastern / Western / Central / North-Eastern
);

INSERT INTO indian_geographies VALUES
('IND',   'India (National)',                    'national', NULL),
('IN-AN', 'Andaman and Nicobar Islands',         'ut',       'Southern'),
('IN-AP', 'Andhra Pradesh',                      'state',    'Southern'),
('IN-AR', 'Arunachal Pradesh',                   'state',    'North-Eastern'),
('IN-AS', 'Assam',                               'state',    'North-Eastern'),
('IN-BR', 'Bihar',                               'state',    'Eastern'),
('IN-CH', 'Chandigarh',                          'ut',       'Northern'),
('IN-CT', 'Chhattisgarh',                        'state',    'Central'),
('IN-DD', 'Daman and Diu',                       'ut',       'Western'),
('IN-DL', 'Delhi',                               'ut',       'Northern'),
('IN-DN', 'Dadra and Nagar Haveli',              'ut',       'Western'),
('IN-GA', 'Goa',                                 'state',    'Western'),
('IN-GJ', 'Gujarat',                             'state',    'Western'),
('IN-HP', 'Himachal Pradesh',                    'state',    'Northern'),
('IN-HR', 'Haryana',                             'state',    'Northern'),
('IN-JH', 'Jharkhand',                           'state',    'Eastern'),
('IN-JK', 'Jammu and Kashmir',                   'ut',       'Northern'),
('IN-KA', 'Karnataka',                           'state',    'Southern'),
('IN-KL', 'Kerala',                              'state',    'Southern'),
('IN-LA', 'Ladakh',                              'ut',       'Northern'),
('IN-LD', 'Lakshadweep',                         'ut',       'Southern'),
('IN-MH', 'Maharashtra',                         'state',    'Western'),
('IN-ML', 'Meghalaya',                           'state',    'North-Eastern'),
('IN-MN', 'Manipur',                             'state',    'North-Eastern'),
('IN-MP', 'Madhya Pradesh',                      'state',    'Central'),
('IN-MZ', 'Mizoram',                             'state',    'North-Eastern'),
('IN-NL', 'Nagaland',                            'state',    'North-Eastern'),
('IN-OD', 'Odisha',                              'state',    'Eastern'),
('IN-PB', 'Punjab',                              'state',    'Northern'),
('IN-PY', 'Puducherry',                          'ut',       'Southern'),
('IN-RJ', 'Rajasthan',                           'state',    'Northern'),
('IN-SK', 'Sikkim',                              'state',    'North-Eastern'),
('IN-TN', 'Tamil Nadu',                          'state',    'Southern'),
('IN-TR', 'Tripura',                             'state',    'North-Eastern'),
('IN-TS', 'Telangana',                           'state',    'Southern'),
('IN-UK', 'Uttarakhand',                         'state',    'Northern'),
('IN-UP', 'Uttar Pradesh',                       'state',    'Northern'),
('IN-WB', 'West Bengal',                         'state',    'Eastern');

-- =============================================================
-- LOOKUP: SECTORS (NIC 2008 aligned)
-- =============================================================

CREATE TABLE sectors (
    sector_id       SERIAL PRIMARY KEY,
    sector_tag      VARCHAR(60) NOT NULL UNIQUE,
    nic_division    VARCHAR(10),   -- NIC 2008 division code
    description     TEXT
);

INSERT INTO sectors (sector_tag, nic_division, description) VALUES
('General',                     NULL,   'Applies across all industries'),
('Manufacturing - Steel',       '241',  'Iron and steel, NIC 241'),
('Manufacturing - Cement',      '239',  'Cement, NIC 239'),
('Manufacturing - Aluminium',   '242',  'Non-ferrous metals, NIC 242'),
('Manufacturing - Chemicals',   '201',  'Basic chemicals, NIC 201'),
('Manufacturing - Plastics',    '222',  'Plastics products, NIC 222'),
('Manufacturing - Textiles',    '131',  'Spinning/weaving, NIC 131'),
('Manufacturing - Paper',       '170',  'Paper and paper products, NIC 170'),
('Manufacturing - Auto',        '291',  'Motor vehicles, NIC 291'),
('Manufacturing - Electronics', '261',  'Electronic components, NIC 261'),
('Manufacturing - Food',        '101',  'Food processing, NIC 101'),
('Logistics - Road',            '492',  'Road freight transport, NIC 492'),
('Logistics - Rail',            '491',  'Rail transport, NIC 491'),
('Logistics - Air',             '511',  'Air transport, NIC 511'),
('Logistics - Sea',             '501',  'Sea and coastal water transport, NIC 501'),
('Logistics - Warehousing',     '521',  'Warehousing and storage, NIC 521'),
('Energy - Power',              '351',  'Electric power generation, NIC 351'),
('Energy - Oil & Gas',          '061',  'Extraction of crude petroleum, NIC 061'),
('Retail',                      '471',  'Retail sale, NIC 471'),
('Construction',                '410',  'Construction of buildings, NIC 410'),
('IT & Services',               '620',  'Computer programming, NIC 620'),
('Agriculture',                 '011',  'Growing of crops, NIC 011'),
('Healthcare',                  '861',  'Hospital activities, NIC 861'),
('Financial Services',          '641',  'Monetary intermediation, NIC 641'),
('Hospitality',                 '551',  'Short-term accommodation, NIC 551');

-- =============================================================
-- CORE TABLE: EMISSION FACTORS
-- =============================================================

CREATE TABLE emission_factors (
    factor_id           UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    
    -- Classification
    scope3_category     SMALLINT NOT NULL REFERENCES scope3_categories(category_id),
    activity_type       VARCHAR(200) NOT NULL,
    activity_description TEXT,
    sector_tag          VARCHAR(60) NOT NULL REFERENCES sectors(sector_tag),
    nic_code            VARCHAR(10),
    
    -- Geography
    geography           VARCHAR(10) NOT NULL REFERENCES indian_geographies(geo_code),
    geo_specificity     VARCHAR(20) NOT NULL DEFAULT 'national' CHECK (geo_specificity IN ('national','state','city','region')),
    
    -- Emission Factor Values
    ef_value            NUMERIC(18,6) NOT NULL CHECK (ef_value >= 0),
    ef_unit             VARCHAR(60) NOT NULL,  -- e.g. 'kgCO2e/tonne', 'kgCO2e/tonne-km'
    activity_unit       VARCHAR(40) NOT NULL,  -- e.g. 'tonne', 'tonne-km', 'kWh', 'INR'
    
    -- GHG Breakdown (AR6 GWP100 applied)
    co2_factor          NUMERIC(18,6),         -- kgCO2 per activity_unit
    ch4_factor          NUMERIC(18,9),         -- kgCH4 per activity_unit (before GWP)
    n2o_factor          NUMERIC(18,9),         -- kgN2O per activity_unit (before GWP)
    
    -- GWP
    gwp_version         gwp_version NOT NULL DEFAULT 'AR6',
    gwp_co2             NUMERIC(6,1) NOT NULL DEFAULT 1.0,
    gwp_ch4             NUMERIC(6,1) NOT NULL DEFAULT 27.9,  -- AR6 GWP100 fossil CH4
    gwp_n2o             NUMERIC(6,1) NOT NULL DEFAULT 273.0, -- AR6 GWP100
    
    -- Methodology
    methodology         scope3_methodology NOT NULL DEFAULT 'activity-based',
    
    -- Uncertainty
    uncertainty_pct     NUMERIC(5,1),           -- ± percentage
    uncertainty_low     NUMERIC(18,6),           -- lower bound EF value
    uncertainty_high    NUMERIC(18,6),           -- upper bound EF value
    uncertainty_grade   uncertainty_grade NOT NULL DEFAULT 'B',
    
    -- Source Provenance (non-negotiable — every factor must cite)
    primary_source      TEXT NOT NULL,
    primary_source_url  TEXT,
    primary_source_year SMALLINT NOT NULL,
    secondary_source    TEXT,
    secondary_source_url TEXT,
    derivation_note     TEXT,                    -- How factor was calculated
    
    -- Validity
    valid_from_year     SMALLINT NOT NULL,
    valid_to_year       SMALLINT,                -- NULL = currently valid
    
    -- Versioning
    version_tag         VARCHAR(20) NOT NULL DEFAULT 'v1.0.0',
    
    -- Review
    reviewed_by         VARCHAR(20),             -- initials of advisory reviewer
    last_verified       DATE NOT NULL DEFAULT CURRENT_DATE,
    status              factor_status NOT NULL DEFAULT 'active',
    
    -- Timestamps
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    
    -- Constraints
    CONSTRAINT valid_years CHECK (valid_from_year <= COALESCE(valid_to_year, valid_from_year + 1))
);

-- =============================================================
-- TABLE: VERSION RELEASES
-- =============================================================

CREATE TABLE version_releases (
    version_tag         VARCHAR(20) PRIMARY KEY,
    release_date        DATE NOT NULL,
    zenodo_doi          VARCHAR(100),
    zenodo_url          TEXT,
    github_tag_url      TEXT,
    release_notes       TEXT NOT NULL,
    factor_count        INTEGER,
    category_coverage   SMALLINT[],             -- which categories are covered
    geography_coverage  VARCHAR(10)[],           -- which geo codes included
    released_by         VARCHAR(100),
    is_current          BOOLEAN NOT NULL DEFAULT FALSE
);

INSERT INTO version_releases VALUES (
    'v1.0.0',
    CURRENT_DATE,
    NULL, -- to be assigned on Zenodo
    NULL,
    'https://github.com/bharatef/bharatef-core/releases/tag/v1.0.0',
    'Initial release. Activity-based factors for all 15 GHG Protocol Scope 3 categories. National (IND) factors for all categories. State-level electricity grid factors for all states (CEA 2023-24). State-level road freight for major industrial states. Manufacturing and logistics sector-specific factors. AR6 GWP100 throughout.',
    NULL, -- updated post-seed
    ARRAY[1,2,3,4,5,6,7,8,9,10,11,12,13,14,15]::SMALLINT[],
    ARRAY['IND','IN-GJ','IN-MH','IN-TN','IN-KA','IN-UP','IN-RJ','IN-WB','IN-AP','IN-TS','IN-DL','IN-HR','IN-PB','IN-MP','IN-CT','IN-OD','IN-JH','IN-BR','IN-AS','IN-KL','IN-GJ']::VARCHAR[],
    'Rajat / BharatEF founding team',
    TRUE
);

-- =============================================================
-- TABLE: API KEYS (for rate limiting)
-- =============================================================

CREATE TABLE api_keys (
    key_id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    api_key             VARCHAR(64) NOT NULL UNIQUE,
    key_name            VARCHAR(100),
    tier                VARCHAR(20) NOT NULL DEFAULT 'free' CHECK (tier IN ('free','the-record','enterprise')),
    daily_limit         INTEGER NOT NULL DEFAULT 1000,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    is_active           BOOLEAN NOT NULL DEFAULT TRUE
);

-- =============================================================
-- TABLE: API REQUEST LOG
-- =============================================================

CREATE TABLE api_request_log (
    log_id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    api_key_id          UUID REFERENCES api_keys(key_id),
    endpoint            VARCHAR(100),
    request_payload     JSONB,
    factors_returned    UUID[],
    response_ms         INTEGER,
    requested_at        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================
-- TABLE: CALCULATION RESULTS (audit trail)
-- =============================================================

CREATE TABLE calculation_results (
    result_id           UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    api_key_id          UUID REFERENCES api_keys(key_id),
    
    -- Input
    activity_type       VARCHAR(200),
    activity_quantity   NUMERIC(18,4),
    activity_unit       VARCHAR(40),
    geography           VARCHAR(10),
    sector_tag          VARCHAR(60),
    scope3_category     SMALLINT,
    
    -- Matched factor
    factor_id           UUID REFERENCES emission_factors(factor_id),
    factor_version      VARCHAR(20),
    fallback_used       BOOLEAN DEFAULT FALSE,
    fallback_reason     TEXT,
    
    -- Output
    emissions_kgco2e    NUMERIC(18,4),
    uncertainty_low     NUMERIC(18,4),
    uncertainty_high    NUMERIC(18,4),
    
    -- Audit
    calculation_inputs  JSONB,    -- full snapshot of what was used
    calculated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- =============================================================
-- INDEXES
-- =============================================================

CREATE INDEX idx_ef_category     ON emission_factors(scope3_category);
CREATE INDEX idx_ef_geography    ON emission_factors(geography);
CREATE INDEX idx_ef_sector       ON emission_factors(sector_tag);
CREATE INDEX idx_ef_status       ON emission_factors(status);
CREATE INDEX idx_ef_version      ON emission_factors(version_tag);
CREATE INDEX idx_ef_activity_trgm ON emission_factors USING gin(activity_type gin_trgm_ops);
CREATE INDEX idx_ef_active_cat   ON emission_factors(scope3_category, geography) WHERE status = 'active';
CREATE INDEX idx_calc_key        ON calculation_results(api_key_id);
CREATE INDEX idx_log_key_date    ON api_request_log(api_key_id, requested_at);

-- =============================================================
-- TRIGGER: updated_at auto-update
-- =============================================================

CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_ef_updated_at
    BEFORE UPDATE ON emission_factors
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- =============================================================
-- VIEW: ACTIVE FACTORS (primary query interface)
-- =============================================================

CREATE OR REPLACE VIEW v_active_factors AS
SELECT
    ef.factor_id,
    ef.scope3_category,
    sc.category_name,
    sc.upstream_downstream,
    ef.activity_type,
    ef.activity_description,
    ef.sector_tag,
    ef.geography,
    ig.geo_name,
    ig.geo_type,
    ef.ef_value,
    ef.ef_unit,
    ef.activity_unit,
    ef.co2_factor,
    ef.ch4_factor,
    ef.n2o_factor,
    ef.gwp_version,
    ef.methodology,
    ef.uncertainty_pct,
    ef.uncertainty_grade,
    ef.primary_source,
    ef.primary_source_year,
    ef.derivation_note,
    ef.valid_from_year,
    ef.version_tag,
    ef.reviewed_by,
    ef.last_verified
FROM emission_factors ef
JOIN scope3_categories sc ON ef.scope3_category = sc.category_id
JOIN indian_geographies ig ON ef.geography = ig.geo_code
WHERE ef.status = 'active';

-- =============================================================
-- VIEW: FACTOR COVERAGE SUMMARY
-- =============================================================

CREATE OR REPLACE VIEW v_coverage_summary AS
SELECT
    ef.scope3_category,
    sc.category_name,
    COUNT(*) as total_factors,
    COUNT(*) FILTER (WHERE ef.geography = 'IND') as national_factors,
    COUNT(*) FILTER (WHERE ef.geography != 'IND') as state_factors,
    COUNT(DISTINCT ef.sector_tag) as sectors_covered,
    COUNT(DISTINCT ef.geography) as geographies_covered,
    ROUND(AVG(ef.uncertainty_pct), 1) as avg_uncertainty_pct,
    COUNT(*) FILTER (WHERE ef.uncertainty_grade = 'A') as grade_a_count,
    COUNT(*) FILTER (WHERE ef.uncertainty_grade = 'B') as grade_b_count,
    COUNT(*) FILTER (WHERE ef.uncertainty_grade = 'C') as grade_c_count
FROM emission_factors ef
JOIN scope3_categories sc ON ef.scope3_category = sc.category_id
WHERE ef.status = 'active'
GROUP BY ef.scope3_category, sc.category_name
ORDER BY ef.scope3_category;

COMMENT ON TABLE emission_factors IS 'Core BharatEF emission factor library. Every factor is fully sourced, versioned, and uncertainty-graded. Do not insert without primary_source populated.';
COMMENT ON TABLE version_releases IS 'Each release gets a Zenodo DOI for academic citability. version_tag must match GitHub release tag.';
