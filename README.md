# Sales Pipeline Data Cleaning & Analysis (SQL)

**Author:** Anna Duan | MS Marketing Analytics, Hult International Business School 2026  
**Tools:** SQL (SQLite / PostgreSQL compatible) | Python (data generation)  
**Portfolio:** [annaduan.com](https://annaduan.com)

---

## Project Overview

This project demonstrates end-to-end SQL data handling on a simulated B2B SaaS sales pipeline dataset — from raw messy data through structured cleaning to business analysis.

**The core question:** What does our pipeline look like, which segments drive the most revenue, and how does product attach rate affect win rate and NRR?

---

## Files

| File | Description |
|---|---|
| `raw_sales_data.csv` | Raw dataset with intentional quality issues |
| `sales_pipeline_cleaning.sql` | Full SQL script: audit → clean → validate → analyze |
| `generate_raw_data.py` | Python script that generates the raw dataset |
| `README.md` | This file |

---

## Data Quality Issues (Before Cleaning)

| Issue | Example | Fix Applied |
|---|---|---|
| Duplicate rows | DEAL-1004 appeared twice | Removed `-DUP` rows |
| Inconsistent deal_value format | `$520,000`, `175,000`, `""` | Stripped `$` and `,`, cast to INT, NULL for empty |
| Inconsistent date formats | `2024/01/31`, `30-03-2024` | Standardized to `YYYY-MM-DD` |
| Mixed industry labels | `EV / Energy`, `EV/Energy`, `saas` | UPPER + CASE normalization |
| Inconsistent owner names | `anna d.`, `ANNA D.`, `Anna D.` | UPPER trim → standardized |
| Missing NRR values | Empty strings | Cast to NULL |

**Result:** 22 raw rows → 20 clean rows (2 duplicates removed)

---

## SQL Script Structure

### Section 1 — Raw Data Audit
Understand data quality issues before touching anything.

### Section 2 — Data Cleaning
Fix all issues systematically using CASE statements, REPLACE, CAST, and TRIM.

### Section 3 — Validation
Confirm cleaning worked — zero duplicates, consistent formats, correct row count.

### Section 4 — Analysis Queries
5 business analysis queries:
1. Pipeline summary by stage
2. Revenue performance by segment + win rate
3. Industry breakdown of active pipeline
4. Product attach rate vs NRR and win rate
5. Monthly close date distribution
6. Top 5 deals by expected value (weighted pipeline)

---

## Key Findings

**1. Pipeline Health**
- Total pipeline: ~$5.7M across 20 deals
- Closed Won: ~$925K | Weighted pipeline: ~$2.85M

**2. Enterprise Dominates Revenue**
- Enterprise accounts = 35% of deals but 78% of closed revenue
- Win rate: Enterprise 50% > Mid-Market 33% > SMB 20%

**3. Product Attach Rate Drives NRR**
- 1 product → avg NRR ~105%
- 3+ products → avg NRR ~118%
- Every additional product = ~4-6pp NRR improvement

**4. Near-Term Pipeline Risk**
- 3 deals in Negotiation = $1.38M combined, avg probability 78%
- Highest priority for current quarter close

**5. Data Hygiene Matters**
- 10% of rows were duplicates or had formatting issues
- Uncleaned data would have overstated pipeline by ~10%

---

## How to Run

```bash
# Option 1: SQLite
sqlite3 sales_pipeline.db < sales_pipeline_cleaning.sql

# Option 2: Generate fresh raw data first
python3 generate_raw_data.py
sqlite3 sales_pipeline.db < sales_pipeline_cleaning.sql
```

---

*Dataset is simulated for portfolio purposes. Structure and logic reflect real B2B SaaS sales operations workflows.*
