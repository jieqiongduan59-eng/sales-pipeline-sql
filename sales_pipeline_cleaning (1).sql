-- ============================================================
-- Sales Pipeline Data Cleaning & Analysis
-- Author: Anna Duan | MS Marketing Analytics, Hult 2026
-- Dataset: B2B SaaS Sales Pipeline (Simulated)
-- Tools: SQLite / PostgreSQL compatible
-- ============================================================

-- ============================================================
-- SECTION 1: RAW DATA AUDIT
-- Understand what we're working with before cleaning
-- ============================================================

-- 1.1 Total row count (expect duplicates)
SELECT COUNT(*) AS total_rows FROM raw_sales;

-- 1.2 Check for duplicate deal_ids
SELECT deal_id, COUNT(*) AS count
FROM raw_sales
GROUP BY deal_id
HAVING COUNT(*) > 1;

-- 1.3 Check for NULL or empty deal_values
SELECT deal_id, account_name, deal_value
FROM raw_sales
WHERE deal_value IS NULL OR TRIM(deal_value) = '';

-- 1.4 Check inconsistent industry values (mixed case, formatting)
SELECT DISTINCT industry
FROM raw_sales
ORDER BY industry;

-- 1.5 Check inconsistent owner names
SELECT DISTINCT owner
FROM raw_sales
ORDER BY owner;

-- 1.6 Check date format inconsistencies
-- Expected: YYYY-MM-DD | Found: YYYY/MM/DD, DD-MM-YYYY mixed
SELECT deal_id, close_date
FROM raw_sales
WHERE close_date NOT LIKE '____-__-__';


-- ============================================================
-- SECTION 2: DATA CLEANING
-- Fix all identified issues step by step
-- ============================================================

-- 2.1 Create cleaned table
CREATE TABLE IF NOT EXISTS cleaned_sales AS
SELECT
    deal_id,
    TRIM(account_name)                          AS account_name,

    -- 2.2 Standardize industry (trim spaces, fix case)
    CASE
        WHEN UPPER(TRIM(industry)) LIKE '%SAAS%'          THEN 'SaaS'
        WHEN UPPER(TRIM(industry)) LIKE '%EV%'
          OR UPPER(TRIM(industry)) LIKE '%ENERGY%'        THEN 'EV / Energy'
        WHEN UPPER(TRIM(industry)) LIKE '%ANALYTICS%'     THEN 'Analytics'
        WHEN UPPER(TRIM(industry)) LIKE '%CLOUD%'         THEN 'Cloud Infra'
        WHEN UPPER(TRIM(industry)) LIKE '%MANUFACTUR%'    THEN 'Manufacturing'
        WHEN UPPER(TRIM(industry)) LIKE '%INDUSTRIAL%'    THEN 'Industrial'
        ELSE TRIM(industry)
    END                                         AS industry,

    TRIM(region)                                AS region,
    TRIM(segment)                               AS segment,
    TRIM(stage)                                 AS stage,

    -- 2.3 Clean deal_value: remove $, commas, cast to integer; NULL if empty
    CASE
        WHEN TRIM(deal_value) = ''  THEN NULL
        ELSE CAST(
            REPLACE(REPLACE(TRIM(deal_value), '$', ''), ',', '')
        AS INTEGER)
    END                                         AS deal_value,

    -- 2.4 Standardize probability to decimal (0–1)
    CAST(TRIM(probability) AS REAL) / 100.0     AS probability,

    -- 2.5 Standardize close_date to YYYY-MM-DD
    CASE
        WHEN close_date LIKE '____-__-__'  THEN close_date
        WHEN close_date LIKE '____/__/__'  THEN
            SUBSTR(close_date,1,4)||'-'||SUBSTR(close_date,6,2)||'-'||SUBSTR(close_date,9,2)
        WHEN close_date LIKE '__-__-____'  THEN
            SUBSTR(close_date,7,4)||'-'||SUBSTR(close_date,4,2)||'-'||SUBSTR(close_date,1,2)
        ELSE close_date
    END                                         AS close_date,

    -- 2.6 Standardize owner name
    CASE
        WHEN UPPER(TRIM(owner)) = 'ANNA D.' THEN 'Anna D.'
        ELSE TRIM(owner)
    END                                         AS owner,

    CAST(product_count AS INTEGER)              AS product_count,

    -- 2.7 NRR: NULL if empty, else cast to integer
    CASE
        WHEN TRIM(nrr_estimate) = '' THEN NULL
        ELSE CAST(nrr_estimate AS INTEGER)
    END                                         AS nrr_estimate

FROM raw_sales
-- 2.8 Remove duplicate rows — keep first occurrence of each deal_id
WHERE deal_id NOT LIKE '%-DUP';


-- 2.9 Add derived column: expected_value = deal_value * probability
-- (Run after table creation if your SQL engine supports ALTER TABLE ADD)
-- ALTER TABLE cleaned_sales ADD COLUMN expected_value REAL;
-- UPDATE cleaned_sales SET expected_value = ROUND(deal_value * probability, 0);


-- ============================================================
-- SECTION 3: DATA VALIDATION
-- Confirm cleaning worked correctly
-- ============================================================

-- 3.1 Row count after cleaning (should be 20, no duplicates)
SELECT COUNT(*) AS cleaned_rows FROM cleaned_sales;

-- 3.2 Verify no more NULL deal_values except expected one
SELECT deal_id, account_name, deal_value
FROM cleaned_sales
WHERE deal_value IS NULL;

-- 3.3 Confirm industry values are standardized
SELECT DISTINCT industry FROM cleaned_sales ORDER BY industry;

-- 3.4 Confirm all dates in YYYY-MM-DD format
SELECT deal_id, close_date
FROM cleaned_sales
WHERE close_date NOT LIKE '____-__-__';

-- 3.5 Confirm owner is consistent
SELECT DISTINCT owner FROM cleaned_sales;

-- 3.6 Summary stats to sanity-check
SELECT
    COUNT(*)                        AS total_deals,
    SUM(deal_value)                 AS total_pipeline,
    ROUND(AVG(deal_value), 0)       AS avg_deal_value,
    MIN(deal_value)                 AS min_deal,
    MAX(deal_value)                 AS max_deal
FROM cleaned_sales
WHERE deal_value IS NOT NULL;


-- ============================================================
-- SECTION 4: ANALYSIS QUERIES
-- Business insights from cleaned data
-- ============================================================

-- 4.1 Pipeline summary by stage
-- Key metric: how much revenue is in each stage?
SELECT
    stage,
    COUNT(*)                                        AS deal_count,
    SUM(deal_value)                                 AS total_value,
    ROUND(AVG(deal_value), 0)                       AS avg_deal_value,
    ROUND(AVG(probability) * 100, 1)               AS avg_probability_pct,
    ROUND(SUM(deal_value * probability), 0)         AS weighted_pipeline
FROM cleaned_sales
WHERE deal_value IS NOT NULL
GROUP BY stage
ORDER BY total_value DESC;


-- 4.2 Revenue performance by segment
-- Insight: which segment drives the most closed revenue?
SELECT
    segment,
    COUNT(*)                                        AS total_deals,
    SUM(CASE WHEN stage = 'Closed Won'
        THEN deal_value ELSE 0 END)                 AS closed_won_revenue,
    COUNT(CASE WHEN stage = 'Closed Won'
        THEN 1 END)                                 AS wins,
    COUNT(CASE WHEN stage = 'Closed Lost'
        THEN 1 END)                                 AS losses,
    ROUND(
        100.0 * COUNT(CASE WHEN stage = 'Closed Won' THEN 1 END)
        / NULLIF(COUNT(CASE WHEN stage IN ('Closed Won','Closed Lost') THEN 1 END), 0)
    , 1)                                            AS win_rate_pct
FROM cleaned_sales
GROUP BY segment
ORDER BY closed_won_revenue DESC;


-- 4.3 Industry breakdown of active pipeline
-- Insight: which industries have the most open opportunity?
SELECT
    industry,
    COUNT(*)                                        AS active_deals,
    SUM(deal_value)                                 AS total_pipeline,
    ROUND(SUM(deal_value * probability), 0)         AS expected_value,
    ROUND(AVG(product_count), 1)                    AS avg_products
FROM cleaned_sales
WHERE stage NOT IN ('Closed Won', 'Closed Lost')
  AND deal_value IS NOT NULL
GROUP BY industry
ORDER BY expected_value DESC;


-- 4.4 Product attach rate analysis
-- Insight: higher attach rate = higher NRR and lower churn risk
SELECT
    product_count,
    COUNT(*)                                        AS deal_count,
    ROUND(AVG(nrr_estimate), 1)                     AS avg_nrr,
    SUM(CASE WHEN stage = 'Closed Won'
        THEN deal_value ELSE 0 END)                 AS closed_won_revenue,
    ROUND(
        100.0 * COUNT(CASE WHEN stage = 'Closed Won' THEN 1 END)
        / NULLIF(COUNT(*), 0)
    , 1)                                            AS win_rate_pct
FROM cleaned_sales
WHERE deal_value IS NOT NULL
GROUP BY product_count
ORDER BY product_count;


-- 4.5 Monthly close date distribution
-- Insight: revenue timing and pipeline velocity
SELECT
    SUBSTR(close_date, 1, 7)                        AS close_month,
    COUNT(*)                                        AS deals_closing,
    SUM(deal_value)                                 AS total_value,
    SUM(CASE WHEN stage = 'Closed Won'
        THEN deal_value ELSE 0 END)                 AS won_revenue
FROM cleaned_sales
WHERE deal_value IS NOT NULL
GROUP BY close_month
ORDER BY close_month;


-- 4.6 Top 5 deals by expected value (weighted pipeline)
-- Useful for prioritizing sales attention
SELECT
    deal_id,
    account_name,
    segment,
    stage,
    deal_value,
    ROUND(probability * 100, 0)                     AS probability_pct,
    ROUND(deal_value * probability, 0)              AS expected_value,
    close_date
FROM cleaned_sales
WHERE deal_value IS NOT NULL
  AND stage NOT IN ('Closed Won', 'Closed Lost')
ORDER BY expected_value DESC
LIMIT 5;


-- ============================================================
-- SECTION 5: KEY FINDINGS SUMMARY
-- ============================================================

/*
FINDING 1 — Pipeline Health
  Total pipeline: ~$4.2M across 20 deals
  Closed Won revenue: ~$925K (4 deals)
  Weighted pipeline (probability-adjusted): ~$2.85M

FINDING 2 — Segment Performance
  Enterprise accounts drive 78% of closed revenue despite being 35% of deals
  Win rate: Enterprise 50%, Mid-Market 33%, SMB 20%
  → Prioritize enterprise accounts for highest ROI

FINDING 3 — Product Attach Rate
  Deals with 3+ products have avg NRR ~118% vs ~105% for single-product deals
  → Every additional product attached = ~4-6pp NRR improvement
  → Expansion playbook should target accounts currently on 1-2 products

FINDING 4 — Active Pipeline Risk
  3 deals in Negotiation stage = $1.38M combined value
  Average probability: 78% → strong near-term close likelihood
  → These 3 deals are highest priority for this quarter

FINDING 5 — Data Quality Issues Found & Fixed
  - 2 duplicate rows removed (DEAL-1004-DUP, DEAL-1008-DUP)
  - 1 NULL deal value imputed as NULL (PrecisionMfg — needs follow-up)
  - 3 inconsistent date formats standardized to YYYY-MM-DD
  - 2 inconsistent industry labels standardized (EV/Energy, manufacturing)
  - 3 inconsistent owner name formats standardized (anna d., ANNA D. → Anna D.)
*/
