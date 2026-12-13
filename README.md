# 🏦 Bank Loan Default Risk & Portfolio Analytics

**End-to-end credit risk analysis of 1M+ LendingClub loans ($15.4B funded), built with Python, MySQL, Power BI and Tableau.**

🔗 **Live Tableau dashboard:** [Loan Risk Dashboard on Tableau Public](https://public.tableau.com/app/profile/ajay.samuel.darsis.king/viz/LoanDefaultRiskAnalytics/LoanRiskDashboard)

---

## 📌 Business Problem
A consumer lender is losing money to loan defaults. The credit risk team needs to know:
- Which borrowers and loan types default the most?
- Where (states, purposes, grades) are the biggest losses coming from?
- What lending policy change would cut losses with the least impact on loan volume?

Full requirements: [`docs/BRD.md`](docs/BRD.md)

## 🎯 Key Results

| KPI | Value |
|---|---|
| Loans analyzed (2014–2017, completed) | **1,060,827** |
| Total funded | **$15.41B** |
| Default rate | **21.14%** |
| Net credit loss | **$2.24B** (14.56% loss rate) |
| Avg interest rate / Avg DTI | 13.09% / 18.61 |

### 💡 Headline Recommendation
**Stop issuing 60-month loans to grade E, F and G borrowers.**
This segment is only **6.6% of loan volume** but has a **47.3% default rate**. Removing it would have avoided **$506M (22.6%) of total credit losses**.

### Other Findings
- Default rate climbs steadily with grade: **A 6.2% → G 52.8%**.
- 60-month loans default **2x** more than 36-month loans (34.6% vs 16.9%).
- Borrowers with DTI above 40 default at **33.3%** vs 15.7% for DTI under 10.
- **Debt consolidation** loans drive **$1.45B (65%)** of all net losses.
- Default rate peaked in the **2016** vintage (23.3%).

### Recommendations
1. Decline 60-month loans for grades E–G.
2. Cap debt-to-income (DTI) at 35%.
3. Review risk-based pricing for loans above 25% interest and FICO below 680.

---

## 📊 Dashboards

### Power BI – Executive Summary
![Executive Summary](images/01_executive_summary.png)

### Power BI – Risk Drivers
![Risk Drivers](images/02_risk_drivers_dashboard.png)

### Power BI – Geography & Policy Impact
![Geography & Policy](images/03_geography_policy.png)

### Tableau – Loan Risk Dashboard
![Tableau Dashboard](images/04_tableau_dashboard.png)

### Python EDA – Risk Drivers
![Python EDA](images/python_eda_risk_drivers.png)

---

## 🛠️ Tools & Workflow

| Step | Tool | What was done |
|---|---|---|
| 1. Requirements | Markdown | Business Requirements Document with 8 business questions and KPI definitions |
| 2. Cleaning & EDA | Python (pandas, numpy, matplotlib, seaborn) | Chunked load of a 1.6 GB / 2.2M-row file, cleaning, feature engineering (risk bands, net loss, default flag) |
| 3. Database | MySQL 8 | Loaded 1M+ rows, added primary key and indexes |
| 4. Analysis | SQL | 13 queries: CTEs, window functions (LAG, RANK, running totals), Pareto, policy simulation |
| 5. Dashboard | Power BI | 3-page interactive report, DAX measures, custom theme, what-if policy impact |
| 6. Dashboard | Tableau Public | US risk map, grade, trend and purpose analysis |

## 📁 Repository Structure
```
loan-default-risk-analytics/
├── docs/BRD.md                         # Business requirements
├── notebooks/
│   ├── 01_data_cleaning_eda.ipynb      # Cleaning + EDA
│   └── 02_load_to_mysql.ipynb          # Load clean data into MySQL
├── sql/loan_analysis.sql               # 13 business queries
├── dashboards/
│   ├── Loan_Default_Risk_Dashboard.pbix
│   ├── Loan_Default_Risk_Tableau.twbx
│   ├── midnight_story_theme.json       # Power BI theme
│   └── backgrounds/                    # Dashboard background images
└── images/                             # Dashboard screenshots
```

## ▶️ How to Reproduce
1. Download `accepted_2007_to_2018Q4.csv` from [Kaggle – Lending Club](https://www.kaggle.com/datasets/wordsforthewise/lending-club) into `data/raw/`.
2. Run `notebooks/01_data_cleaning_eda.ipynb` to create `data/processed/loans_clean.csv`.
3. Run `notebooks/02_load_to_mysql.ipynb` (asks for your MySQL password; nothing is stored).
4. Run `sql/loan_analysis.sql` in MySQL Workbench.
5. Open the `.pbix` in Power BI Desktop or the `.twbx` in Tableau Public.

> Data files are not included in this repo because of their size.

---

**Author:** Ajay Samuel Darsis King · Business Data Analyst
