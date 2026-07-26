#  Telecom Customer Attrition & Revenue Leakage Analytics

> **End-to-End Enterprise Data Architecture & Intelligence Solution**  
> Transforming raw operational data into proactive revenue protection.

---

##  Overview

This project demonstrates the complete lifecycle of an enterprise Business Intelligence initiative — from raw data ingestion to executive-grade dashboard delivery. Built on a 7,043-record telecom dataset, the solution engineers a production-ready relational model to diagnose and actively mitigate **Monthly Recurring Revenue (MRR) leakage**.

The focus deliberately shifts from retrospective reporting (*"what happened"*) to proactive operational intelligence (*"where is our revenue at risk right now"*).

**Lead Analyst:** Muhammad Muneeb Rasool  
**Core Stack:** SQL (MySQL) · Python · Power BI · DAX

---

## 🏗️ Architecture Overview

```
Raw CSV (Flat File)
      │
      ▼
┌─────────────────────┐
│  Staging Layer      │  ← stg_Raw_Churn (all fields as VARCHAR)
│  (Buffer Zone)      │
└─────────────────────┘
      │
      ▼
┌─────────────────────────────────────────────┐
│              Star Schema (MySQL)            │
│                                             │
│  Dim_Customer    Dim_Location               │
│  Dim_Contract    Dim_Services               │
│            ↘         ↙                      │
│           Fact_Billing                      │
│        (Transactional Hub)                  │
└─────────────────────────────────────────────┘
      │
      ▼
┌─────────────────────┐
│  Power BI Semantic  │  ← Strict 1:* relationships, DAX measures
│  Layer              │
└─────────────────────┘
      │
      ▼
┌─────────────────────┐
│  Dashboard (2-Page) │  ← Executive Summary + Risk Diagnostics
└─────────────────────┘
```

---

## 🗄️ Data Engineering (SQL Layer)

### Staging Environment
All raw records are loaded into an isolated staging table (`stg_Raw_Churn`) with all columns cast as strings. This buffer zone enables safe data profiling before any downstream transformation.

### Star Schema Normalization
The flat file is refactored into a normalized Star Schema to eliminate redundancy and optimize query performance:

| Table | Type | Description |
|---|---|---|
| `Dim_Customer` | Dimension | Customer demographics & profile |
| `Dim_Location` | Dimension | Geographic segmentation |
| `Dim_Contract` | Dimension | Contract type & terms |
| `Dim_Services` | Dimension | Subscribed service bundles |
| `Fact_Billing` | Fact | Granular transactional & churn metrics |

### Idempotent Pipeline Design
To prevent surrogate key inflation on pipeline re-runs, all insertion scripts were re-architected to be fully idempotent:

```sql
-- Idempotent Reset Protocol
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE Fact_Billing;
TRUNCATE TABLE Dim_Contract;
TRUNCATE TABLE Dim_Location;
TRUNCATE TABLE Dim_Services;
TRUNCATE TABLE Dim_Customer;
SET FOREIGN_KEY_CHECKS = 1;
```

This guarantees exactly **7,043 unique accounts** regardless of how many times the pipeline is executed.

---

## 📊 Semantic Modeling & DAX (Power BI Layer)

### Relationship Architecture
Default bi-directional cross-filtering was manually overridden. All relationships follow strict **One-to-Many (1:\*)**, single-directional flows from dimension tables into the fact table — eliminating circular dependencies and ensuring fast render times.

### Key DAX Measures

**Global Churn Rate %**
```dax
-- Uses DIVIDE() to safely handle division-by-zero across all filter contexts
Churn Rate % = DIVIDE([Churned Customers], [Total Customers])
```

**Revenue At Risk** *(Strategic Diagnostic Measure)*
```dax
Revenue At Risk =
CALCULATE(
    SUM(Fact_Billing[Monthly_Charges]),
    Dim_Contract[Contract_Type] = "Month-to-month",
    Fact_Billing[Churn_Value] = 0,
    Fact_Billing[Churn_Score] > 75
)
```
> Isolates active, high-propensity accounts on volatile contract structures — the most fragile segment of the revenue base.

**Average Revenue Per User (ARPU)**
```dax
ARPU = DIVIDE(SUM(Fact_Billing[Monthly_Charges]), [Total Customers])
```

---

## 📈 Dashboard Design

The final interface follows a strict **Z-Pattern reading layout** with a corporate color palette: Deep Navy, Slate Grey, and muted Crimson for critical alerts.

### Page 1 — Executive Revenue Summary
*Audience: C-Suite (CFO, VP of Sales)*

- **Hero KPI Row** — Total Contracted Revenue ($16.06M), Active Subscribers (7,043), Global Churn Rate
- **Lifecycle Attrition Map** — Horizontal bar chart revealing a sharp churn spike in the `0–6 Months` tenure cohort
- **Revenue Leakage TreeMap** — Maps churn reasons to explicit dollar losses; competitor speed and support attitudes flagged as top drivers

### Page 2 — Risk & Attrition Diagnostics
*Audience: Retention Managers & Operations Teams*

- **Operational Header** — Average Churn Propensity Score and live Fragile MRR exposure
- **Financial Leakage Matrix** — Contract type × Payment method cross-tab with gradient conditional formatting (scaling to red)
- **Root-Cause Bar Chart** — Descending priority ranking of post-exit feedback, serving as an actionable operations checklist

---

## 💡 Strategic Recommendations

Three data-backed directives emerged from the analysis:

### 1. 💳 Fix Structural Payment Vulnerabilities
Month-to-month contracts on manual Electronic Check payment show systemically elevated churn.  
**Action:** Launch a targeted credit-incentive campaign to migrate these accounts onto automated ACH/bank transfers.

### 2. 🛡️ Deploy Onboarding Firewalls
Attrition probability drops exponentially after the first six months — the critical risk window.  
**Action:** Implement mandatory **30-day and 90-day health-check protocols** for all new customers via the Customer Success team.

### 3. 🌐 Prioritize Network Infrastructure
Inferior download speeds account for over **$318K in lost contracted value**.  
**Action:** Product and Infrastructure teams must fast-track network upgrades in identified high-churn geographic segments.

---




---

## 📌 Key Results at a Glance

| Metric | Value |
|---|---|
| Total Dataset Size | 7,043 customer accounts |
| Total Contracted Revenue | $16.06M |
| Revenue At Risk (Fragile MRR) | Isolated via DAX measure |
| Top Churn Driver (Financial) | Competitor network speed → $318K+ lost |
| Highest-Risk Tenure Window | 0–6 months post-acquisition |
| Highest-Risk Contract Type | Month-to-month + Electronic Check |

---

*Built as a full end-to-end BI portfolio project — from raw CSV to boardroom-ready intelligence.*
