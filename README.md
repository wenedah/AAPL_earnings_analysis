# Apple Earnings Announcements and Stock Price Analysis


## Project Description
This project analyzes 4.7 (approx 5 years) of Apple Inc. (AAPL) quarterly earnings announcements using Python and PostgreSQL, it examines the relationship between earnings per share (EPS) and revenue surprises and short term stock price performance across 20 earnings announcements.

Developed as a proof of concept for a financial new publication, seeking to produce data driven articles on market reaction to company news,  whether Apple's earnings results relative to analyst expectations consistently correspond with stronger or weaker stock returns after an announcement.



An interactive PowerBI dashboard can be downloaded [here.]()

The SQL queries utilized to inspect and perform quality checks can be found [here.](scripts/sql_scripts/quality_check_script.sql)

Targeted SQL queries regarding various questions can be found [here.]()


## Business Context and Problem

A financial news publication wants to create a new content section featuring data driven articles on market reactions to company news. This project serves as a proof of concept, demonstrating how the relationship between company earnings announcements and stock price performance can be investigated using historical financial data.

Quarterly earnings announcements provide investors and financial analysts with important information about a company’s financial performance. Two commonly evaluated metrics are earnings per share (EPS) and revenue, which are compared against analysts estimates to determine whether a company has exceeded or fallen short of expectations.

However, reporting better than expected financial results does not necessarily explain how the stock market will react. A company’s share price may rise or fall following an earnings announcement, even when its reported results exceed expectations.

The publication therefore needs an evidence based approach to compare earnings surprises with subsequent stock returns and determine whether stronger than expected financial results consistently coincide with stronger short term stock performance.

## Project Objective

Analyze 20 Apple earnings announcements to examine the relationship between EPS and revenue surprises and subsequent stock returns over one, three, and five trading sessions.

## Business Question

Do larger positive earnings surprises consistently coincide/ lead to stronger short-term stock returns following Apple's quarterly earnings announcements?


## Data Sources and Data Structure

### Data Sources

The project uses historical financial data obtained from
[Financial Modeling Prep (FMP)](https://site.financialmodelingprep.com/).

**1. Earnings Data**

- Source: [FMP Earnings API](YOUR_FMP_SOURCE_LINK)
- Dataset: [Download Apple Earnings Dataset](Data/appl_earnings_report.csv)

**2. Historical Stock Price Data**

- Source: [FMP Historical Price API](YOUR_FMP_SOURCE_LINK)
- Dataset: [Download Historical Stock Price Dataset](Data/appl_historical_prices.csv)


## Analytical Approach

The analysis was carried out using Python for data extraction and PostgreSQL for data validation, transformation, and analysis.

| Stage | Description | Supporting Files |
|---|---|---|
| Data Extraction | Retrieved earnings announcements and historical stock prices from the Financial Modeling Prep API. | [Python Extraction Script](scripts/python_scripts/earnings_extraction_script.py) |
| Data Preparation and Validation |Quality check, checked for missing values, duplicates and inconsistencies, and investigated identified anomalies. | [Data Preparation / Validation Queries](scripts/sql_scripts/quality_check_script.sql) |
| Earnings Surprise Analysis | Calculated EPS and revenue surprises by comparing actual results against analyst estimates. | [Earnings Surprise SQL Queries](ADD_SQL_SCRIPT_LINK) |
| Stock Performance Analysis | Calculated Apple's stock returns over one, three, and five trading sessions following earnings announcements. | [Stock Performance SQL Queries](ADD_SQL_SCRIPT_LINK) |
| Combined Analysis | Joined the earnings and historical price datasets to examine the relationship between earnings surprises and subsequent stock returns across 20 announcements. | [Complete SQL Analysis](ADD_COMPLETE_SQL_SCRIPT_LINK) |

### Earnings Surprise Calculation

The percentage surprise for each financial metric was calculated as:

**EPS Surprise (%)**
```bash
-- EPS surprise = EPS(Actual - Estimate) / Estimate × 100
SELECT
    symbol,
    earnings_date,
    eps_actual,
    eps_estimated,
   ROUND ((eps_actual - eps_estimated)/ ABS(eps_estimated) * 100, 2) AS eps_surprise_percentage
FROM earnings
WHERE earnings_date IN ('2021-10-28', '2022-01-27', '2022-04-28', '2022-07-28',
						'2022-10-27','2023-02-02', '2023-05-04', '2023-08-03', 
						'2023-11-02', '2024-02-01', '2024-05-02', '2024-08-01',
						'2024-10-31', '2025-01-30','2025-05-01', '2025-07-31', 
						'2025-10-30', '2026-01-29', '2026-04-30', '2026-07-30')
ORDER BY earnings_date DESC;
```

**Revenue Surprise (%)**
```bash
 Revenue surprise = Revenue(Actual - Estimate) / Estimate × 100
```

Positive values indicate results above estimates, while negative values indicate results below estimates.

### Stock Return Calculation

Post-announcement stock performance was measured using:

\[
\text{Return (\%)}=
\frac{\text{Ending Price}-\text{Starting Price}}
{\text{Starting Price}}\times100
\]

Returns were examined over one, three, and five trading sessions following each announcement. See the SQL scripts for the precise price references and trading-session logic.

## Executive Summary and Key Findings

**Overview of Findings**

The analysis revealed that Apple’s earnings surprises had almost no linear relationship with its immediate next session stock returns. However, more positive relationships were observed over five trading sessions, particularly between revenue surprises and subsequent stock performance. These findings suggest that exceeding analyst expectations does not necessarily translate into an immediate positive market reaction.

Below is the overview dashboard from the Power BI analysis, highlighting the key performance indicators, stock price reactions, and relationships between earnings surprises and subsequent returns.


![Power BI dashboard](images/powerbi_dashboard.png)

### Key Observations

**Earnings and Stock Performance**

- Apple's average EPS surprise across the 20 announcements was **4.29%**, while its average revenue surprise was **1.11%**.
- The average 1-session stock return following earnings announcements was **0.40%**.
- The strongest 5-session return was **8.59%**, following the January 27, 2022 announcement.
- The weakest 5-session return was **-7.42%**, following the May 1, 2025 announcement.

## Relationship Between Earnings Surprises and Stock Returns**

- EPS surprise and 1-session returns showed a correlation of **0.099**.
- Revenue surprise and 1-session returns showed a correlation of **0.102**.
- Over five sessions, the correlations increased to **0.303** for EPS and **0.376** for revenue.

Revenue surprises showed the strongest observed correlation with five-session stock returns.

These findings are descriptive and do not establish causation or predictive power.


