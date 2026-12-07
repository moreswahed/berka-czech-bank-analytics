# Berka Czech Bank — Retail Banking & Credit Risk Analytics

An end-to-end retail banking data engineering and business intelligence project analyzing **4,500 retail accounts**, **682 loan contracts**, **892 payment cards**, and **1.05M+ financial transactions** across **77 districts** in the Czech Republic (1993–1998).

**[Live Interactive Dashboard](https://<YOUR-USERNAME>.github.io/berka-czech-bank-analytics/)**

---

## Business Objectives
- **Portfolio Growth & Liquidity:** Track multi-year account acquisition, deposit inflows, withdrawal outflows, and net cash retention.
- **Credit Risk & Delinquency Diagnostics:** Identify key drivers behind non-performing loans (`Status B: Finished Unpaid` and `Status D: Running In Debt`), including loan duration, principal size, and statement frequency.
- **Customer & Card Penetration:** Evaluate account ownership structures (single-owner vs. shared accounts) and payment card adoption (`Classic`, `Junior`, `Gold`).
- **Regional Socio-Economic Impact:** Correlate district-level average salaries, unemployment rates, and crime rates with retail credit demand and default rates.

---

## Key Analytical Insights
- **11.14% Problem Loan Rate:** Out of 682 issued loans (`103.26M CZK` total principal), 76 contracts (`13.84M CZK`) are delinquent, with 60-month loans carrying the highest default risk (`15.6%`).
- **Ticket Size Risk Correlation:** Delinquent loans average `182,105 CZK` in principal—roughly 23% higher than performing loans (`147,200 CZK`).
- **Strong Net Liquidity Retention:** Cumulative inflows (`3.41B CZK`) outpace outflows (`2.83B CZK`) at a `1.20x` ratio, generating `+580.4M CZK` in net liquidity.
- **Regional Disparities:** Prague leads average regional salary (`12,541 CZK`) with the lowest default rate (`8.33%`), whereas higher-unemployment industrial regions such as North Bohemia (`5.41%` unemployment) experience elevated default rates (`14.86%`).
- **Cross-Sell Opportunity:** Card penetration stands at `19.82%`, highlighting significant upside for card cross-selling among active borrowers and high-balance accounts.

---

## Interactive 4-Page Executive Dashboard
Built with **HTML5, CSS3, JavaScript, and Chart.js**, featuring dynamic region and time-period filtering:
1. **Executive Overview:** Core banking KPIs, annual account & loan growth trajectories, and loan contract status distribution.
2. **Loan Portfolio & Credit Risk:** Delinquency rates across loan durations (`12–60 months`), average principal by contract status, and underwriting risk signals.
3. **Transactions & Cash Flow:** Annual inflows vs. outflows, operational channel breakdown, and pre-default balance drop patterns.
4. **Regional & Customer Segments:** Regional salary vs. loan volume comparison, card tier breakdown, and a full 8-region risk scorecard.

---

## Data Pipeline & Architecture
1. **Raw Ingestion (`sql/01_raw_ingestion.sql`):** Schema initialization and bulk loading of raw banking tables (`account`, `client`, `disp`, `loan`, `trans`, `card`, `order`, `district`).
2. **Data Cleansing & Standardization (`sql/02_data_cleansing.sql`):** Quote stripping, date standardization, translation of Czech categorical codes, missing-value imputation (`district`), and customer demographic parsing.
3. **Analytical Modeling (`sql/03_analytical_model.sql`):** Dimensional modeling with conformed dimensions (`dim_account_customer`, `dim_district`, `dim_date`), fact tables (`fact_loans`, `fact_transactions`), foreign key constraints, and performance indexes.
4. **Business Queries & Views (`sql/04_business_queries.sql`):** Enriched analytical views and SQL queries powering KPI extraction and regional risk scoring.

---

## Repository Structure
```text
berka-czech-bank-analytics/
├── index.html                  # Interactive 4-page executive dashboard
├── README.md                   # Project documentation
├── .gitignore                  # Git ignore rules
└── sql/
    ├── 01_raw_ingestion.sql
    ├── 02_data_cleansing.sql
    ├── 03_analytical_model.sql
    └── 04_business_queries.sql
