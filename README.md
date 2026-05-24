# Customer Retention Analytics — D2C Fashion Brand

> Built to answer one question: *Is this brand's revenue driven by genuine loyalty, or by discounts?*

---

## Business Problem

A D2C fashion brand with **3,900 customers** and **$233K in revenue** had no way to tell which customers were actually loyal and which were just responding to promotions. Discounts were applied uniformly across all segments, acquisition decisions were based on gut feel, and there was no visibility into which customers were quietly at risk.

The project set out to answer:
- Which customers are genuinely loyal vs discount-driven?
- Which segments can handle reduced discounts without churning?
- Which customers are silently at risk?
- Which regions generate organic demand?
- What does the ideal customer profile actually look like?

---

## What Was Built

A full customer intelligence system built entirely from scratch. The raw dataset had **no loyalty score, no churn label, and no timestamps** — every signal was engineered from transactional behaviour.

| Layer | Tool | Deliverable |
|---|---|---|
| Data Cleaning & Feature Engineering | Python | Engineered dataset with loyalty scores, promo dependency, value tiers, risk flags |
| Business Analysis | SQL (MySQL) | 8 queries with inline insights and strategic actions |
| Executive Dashboard | Power BI | Founder-facing view of loyalty, risk, and geographic demand |
| Strategy Documentation | Word | Executive Summary + Retention Playbook |

---

## Project Structure

```text
customer-retention-analytics/
│
├── data/
│   ├── Dataset.csv                      # Raw transactional dataset (3,900 customers)
│   └── customer_retention_final.csv     # Cleaned & feature-engineered dataset
│
├── notebooks/
│   └── 01_data_cleaning_eda.ipynb       # EDA, feature engineering, scoring logic
│
├── sql/
│   └── sql_business_analysis.sql        # 8 business queries with inline insights
│
├── dashboard/
│   ├── founder_dashboard.pbix           # Power BI file
│   └── founder_dashboard.pdf            # Static export (no Power BI needed)
│
├── reports/
│   ├── Executive_Summary.docx
│   └── Retention_Playbook.docx
│
└── README.md
```

---

## Project Workflow

1. Data Cleaning & Preprocessing
2. Exploratory Data Analysis
3. Feature Engineering
4. Loyalty Score Modeling
5. Promo Dependency Modeling
6. Customer Segmentation
7. SQL-Based Business Analysis
8. Power BI Dashboard Development
9. Retention Playbook Creation

---

## Engineered Features

None of these existed in the raw data — all were constructed from transactional behaviour:

| Feature | Description |
|---|---|
| `loyalty_score_b` | Weighted composite: subscription (30%) + purchase history (40%) + frequency (30%) |
| `promo_dependency_score` | Weighted composite: discount applied (40%) + promo code used (40%) + frequency normalized (20%) |
| `final_loyalty_segment` | High / Medium / Low classification based on loyalty score thresholds |
| `customer_value_tier` | High / Medium / Low based on spend and purchase history |
| `at_risk_type_1` | Low loyalty + high promo dependency → discount chaser |
| `at_risk_type_2` | High loyalty score + extreme promo dependency → false loyal |
| `at_risk_customer` | Combined flag — union of Type 1 and Type 2 |

---

## Key Findings

**Discounting was completely random**
Discount usage across loyalty tiers: High → 43.53%, Medium → 42.55%, Low → 43.64%. Nearly identical. The brand was giving away margin to customers who would have bought regardless.

**Purchase frequency is a misleading metric**
High-value customers averaged **$88.06 per transaction vs $32.27** for low-value — but frequency was identical across all tiers (~2.94). Spend per transaction, not visit count, is the real signal.

**591 customers are at risk**
- **238 Type 1 (Discount Chasers)** — low loyalty score (34), near-total promo dependency (94.98). No brand attachment. Will leave the moment discounts stop.
- **353 Type 2 (False Loyals)** — high loyalty score (89.29) and strong spend ($77.84), but extreme promo dependency (85.54). They look loyal. They aren't.

**Geography separates organic from manufactured demand**
Alaska, Arizona, Tennessee, and Illinois show high spend with low promo dependency — organic demand with no deliberate targeting. Indiana and Hawaii show the opposite: high at-risk rates, heavy promo reliance.

**One segment is ready for discount removal today**
Medium Loyalty + High Value — 537 customers, $87.80 avg spend, 35.97 promo dependency, zero at-risk. This is the lowest-risk place to start recovering margin.

---

## SQL Business Questions

| Query | Business Question |
|---|---|
| Q1 | Are high-loyalty customers loyal to the brand or to the discount? |
| Q2 | What behaviours predict high customer value? |
| Q3 | Which regions show organic vs promo-driven demand? |
| Q4a | Which customer groups are safest for discount reduction? |
| Q4b | Which customers are at risk of churn or unstable loyalty? |
| Q4c | Which product categories contain the most at-risk customers? |
| Q4d | Which regions have the highest at-risk concentration? |
| Q5 | What is the ideal customer profile for acquisition? |

---

## Recommendations

1. **Stop discounting Medium Loyalty + High Value immediately** — 537 customers, zero churn risk, direct margin recovery
2. **Gradually reduce discounts for High Loyalty + High Value over 3 months** — 203 of 472 in this group are false loyals, needs a phased approach
3. **Keep discounts intact for all Low Loyalty segments** — cutting here directly hurts revenue volume
4. **Ideal acquisition profile:** 38–46 year olds, Clothing and Outerwear categories, Organic High Value states, $89–94 avg spend, 26–32 previous purchases
5. **Investigate Outerwear separately** — highest at-risk rate (19.14%) likely driven by seasonality, not brand weakness

---

## Dashboard

Open `dashboard/founder_dashboard.pbix` in Power BI Desktop.
No Power BI? Use `dashboard/founder_dashboard.pdf` for a static view.

The dashboard covers customer KPIs, loyalty segmentation, promo dependency analysis, geographic demand mapping, value distribution, and at-risk customer breakdown.

---

## Tech Stack

- Python — Pandas, NumPy, Matplotlib, Seaborn
- SQL — MySQL
- Power BI
- Jupyter Notebook

---

## How to Run

**Python**
```bash
pip install pandas numpy matplotlib seaborn jupyter
jupyter notebook notebooks/01_data_cleaning_eda.ipynb
```

**SQL**
```sql
CREATE DATABASE customer_retention_analysis;
USE customer_retention_analysis;
-- Import customer_retention_final.csv as customers_data
-- Then run sql/sql_business_analysis.sql
```

---

## Dataset

3,900 customers · 18 raw features · expanded to 38 engineered features · no PII
