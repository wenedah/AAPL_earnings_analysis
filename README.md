# Apple Earnings Announcements and Stock Price Analysis


## Project Description
This project analyzes 4.7 (approx 5 years) of Apple Inc. (AAPL) quarterly earnings announcements using Python and PostgreSQL, it examines the relationship between earnings per share (EPS) and revenue surprises and short term stock price performance across 20 earnings announcements.

Developed as a proof of concept for a financial new publication, seeking to produce data driven articles on market reaction to company news,  whether Apple's earnings results relative to analyst expectations consistently correspond with stronger or weaker stock returns after an announcement.



An interactive PowerBI dashboard can be downloaded [here.]()

The SQL queries utilized to inspect and perform quality checks can be found [here.](scripts/sql_scripts/quality_check_script.sql)

Full SQL script [here.](scripts/sql_scripts/full_sql_script.sql)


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
| Earnings Surprise Analysis | Calculated EPS and revenue surprises by comparing actual results against analyst estimates. | [Earnings Surprise SQL Queries](scripts/sql_scripts/earnings_surprise_analysis.sql) |
| Stock Performance Analysis | Calculated Apple's stock returns over one, three, and five trading sessions following earnings announcements. | [Stock Performance SQL Queries](scripts/sql_scripts/Stock_Performance_sql_Queries.sql) |
| Combined Analysis | Joined the earnings and historical price datasets to examine the relationship between earnings surprises and subsequent stock returns across 20 announcements. | [Complete SQL Analysis](scripts/sql_scripts/Stock_Performance_sql_Queries.sql) |

### Earnings Surprise Calculation

The percentage surprise for each financial metric was calculated as:

**EPS Surprise (%)**
```bash
 EPS surprise = EPS(Actual - Estimate) / Estimate × 100
```

**Revenue Surprise (%)**
```bash
 Revenue surprise = Revenue(Actual - Estimate) / Estimate × 100
```

Positive values indicate results above estimates, while negative values indicate results below estimates.

### Stock Return Calculation

Post-announcement stock performance was measured using:

```
Stock return = Day_close - Announcement_close / Announcment_close
```

Returns were examined over one, three, and five trading sessions following each announcement. See the SQL scripts for the precise price references and trading-session logic.

```bash
-- 1-session return
((day1_close - announcement_close)
 / announcement_close) * 100

-- 3-session return
((day3_close - announcement_close)
 / announcement_close) * 100

-- 5-session return
((day5_close - announcement_close)
 / announcement_close) * 100
```

Post announcement stock performance was measured using the percentage change between Apple's closing price on the earnings announcement date and its closing price after one, three, and five subsequent trading sessions.

This approach measures the cumulative price change over each period relative to the announcementday closing price.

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

## Relationship Between Earnings Surprises and Stock Returns

- EPS surprise and 1-session returns showed a correlation of **0.099**.
- Revenue surprise and 1-session returns showed a correlation of **0.102**.
- Over five sessions, the correlations increased to **0.303** for EPS and **0.376** for revenue.

Revenue surprises showed the strongest observed correlation with five-session stock returns.

These findings are descriptive and do not establish causation or predictive power.

## Answer to the Business Question

No, larger positive earnings surprises did not consistently coincide with stronger short term stock returns.

The analysis showed almost no relationship between earnings surprises and stock returns over the first trading session. However, a more positive relationship was observed over five trading sessions, particularly for revenue surprises.

This suggests that the relationship between earnings performance and stock returns may become more noticeable over a longer period. 
However, earnings surprises alone do not explain Apple's stock price movements.

## Business Implications and Recommendations

The findings suggest four ways a financial news publication can improve its earnings coverage:

1. **Look beyond earnings beats**: A company beating analyst estimates does not guarantee a positive stock reaction.
2. **Track returns over multiple sessions**: Comparing one, three, and five sessions gives a broader view of market reactions.
3. **Analyse EPS and revenue separately**: Both metrics may have different relationships with stock performance.
4. **Consider other market factors**: Include market conditions, company guidance, and investor expectations when explaining price movements.

## Assumptions and Limitations

* Sample size: The analysis covers only 20 earnings announcements.
* Single company: The findings are based on Apple and may not apply to other companies.
* Short term returns: Only one, three, and five trading session returns were examined.
* Correlation: The analysis identifies relationships but does not prove cause and effect.
* Other factors: Broader market movements, company guidance, and economic conditions were not included.
* Announcement timing: Returns were calculated from the announcement day closing price, so the full market reaction may not be captured for announcements released outside trading hours.

## Conclusion

This project demonstrates how Python, PostgreSQL, SQL, and Power BI can be used to analyse financial data and answer business questions.

It also shows how combining company earnings data with stock price data can provide useful insights for financial reporting.


