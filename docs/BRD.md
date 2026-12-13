# Business Requirements Document (BRD)
## Loan Default Risk & Portfolio Performance Analytics

| Item | Detail |
|---|---|
| Author | Ajay Samuel, Business Data Analyst |
| Stakeholders | Chief Risk Officer, Credit Policy Team, Lending Operations, Finance |
| Data source | LendingClub accepted loans 2007–2018 (public, ~2.2M loans) |
| Tools | Python (pandas), MySQL, Power BI, Tableau Public, GitHub |
| Version | 1.0 |

---

### 1. Business Problem
The lending business is growing, but **charged-off (defaulted) loans are eroding portfolio profit**. Leadership has no single view that shows *where* default risk is concentrated (by grade, purpose, income, geography, term) or *how much money* it costs. Credit policy decisions are made on gut feel instead of data.

### 2. Business Objectives
1. Measure the portfolio's current health: volume, funded amount, repayments, default rate.
2. Identify the borrower and loan segments that drive most of the losses.
3. Quantify the financial impact of defaults ($ lost principal).
4. Recommend 3–5 data-backed credit policy changes, with estimated $ savings.

### 3. Key Business Questions
| # | Question | Owner |
|---|---|---|
| Q1 | What is the overall default rate and how has it trended by issue year/month? | CRO |
| Q2 | How does default rate change across loan grade (A–G) and interest rate bands? | Credit Policy |
| Q3 | Which loan purposes (debt consolidation, small business, etc.) are riskiest? | Credit Policy |
| Q4 | Do 60-month loans default more than 36-month loans? | Product |
| Q5 | How do income, DTI (debt-to-income) and employment length affect default? | Credit Policy |
| Q6 | Which US states have the highest default rates and losses? | Operations |
| Q7 | What is the total principal lost to charge-offs, and which segments cause 80% of it? | Finance |
| Q8 | If we tighten approval for the riskiest segments, how much loss is avoided vs. volume lost? | CRO |

### 4. KPI Definitions
| KPI | Formula |
|---|---|
| Total Loan Applications (funded) | COUNT(loan id) |
| Total Funded Amount | SUM(funded_amnt) |
| Total Amount Received | SUM(total_pymnt) |
| Default Rate % | Charged Off loans / (Fully Paid + Charged Off loans) |
| Good Loan % | Fully Paid loans / total completed loans |
| Net Loss ($) | SUM(funded_amnt − total_rec_prncp) for Charged Off loans |
| Avg Interest Rate | AVG(int_rate) |
| Avg DTI | AVG(dti) |
| Loss Rate % | Net Loss / Total Funded Amount |

### 5. Scope
**In scope:** completed loans (status = Fully Paid or Charged Off), issue years 2014–2017, ~25 key columns.
**Out of scope:** current/active loans, rejected applications, real-time scoring system.

### 6. Deliverables
1. Cleaned dataset + data dictionary
2. MySQL database with analysis queries (`sql/`)
3. Python EDA & risk-segmentation notebook (`notebooks/`)
4. Power BI dashboard: Executive Summary, Risk Drivers, Geography & Loss
5. Tableau Public dashboard (public link)
6. Insights & recommendations deck/summary in README

### 7. Assumptions & Constraints
- Public dataset is used as a proxy for an internal loan book.
- "Default" = loan_status "Charged Off".
- Amounts are in USD.

### 8. Success Criteria
- Stakeholders can answer Q1–Q8 from the dashboard in under 2 minutes.
- At least 3 recommendations with quantified $ impact.
