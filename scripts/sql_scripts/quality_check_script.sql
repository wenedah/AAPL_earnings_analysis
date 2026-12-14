--------------------------------------------------------------------------------------------------------------------
--- Data quality check

-- Missing values / Duplicate rows 
SELECT 
	count (*) as total_rows,
	count (*) FILTER (WHERE symbol IS NULL) AS missing_symbol, -- = 0
    count (*) FILTER (WHERE earnings_date IS NULL) AS missing_earnings_date, -- = 0
	count (*) FILTER (WHERE eps_actual IS NULL) AS missing_eps_actual , -- = 1
    count (*) FILTER (WHERE eps_estimated IS NULL) AS missing_eps_estimated, -- = 54
    count (*) FILTER (WHERE revenue_actual IS NULL) AS missing_revenue_actual, -- = 1
    count (*) FILTER (WHERE revenue_estimated IS NULL) AS missing_revenue_estimated -- = 48 -- missing values
FROM earnings;


SELECT *
FROM earnings;

-- identifying the dates with missing valiues 
SELECT
    symbol,
    earnings_date,
    eps_actual,
    eps_estimated,
    revenue_actual,
    revenue_estimated
FROM earnings
WHERE
    eps_actual IS NULL
    OR eps_estimated IS NULL
    OR revenue_actual IS NULL
    OR revenue_estimated IS NULL
ORDER BY earnings_date DESC;
-- 2026-10-29 - missing eps_actual & revenue_actual (not published yet, as of the time of this project)
-- from 2003 - 1985 - missing a lot of eps_estimated & revenue estimated these are the most sections()

--Checking for duplicate earnings records
SELECT
    symbol,
    earnings_date,
    COUNT(*) AS record_count
FROM earnings
GROUP BY
    symbol,
    earnings_date
HAVING COUNT(*) > 1
ORDER BY earnings_date DESC; 
-- 0 Duplicate found

-- Checking for duplicate in daily_stock_prices
SELECT
    symbol,
    date,
    COUNT(*) AS record_count
FROM daily_stock_prices
GROUP BY
    symbol,
    date
HAVING COUNT(*) > 1
ORDER BY date DESC; 
-- 0 Duplicate found

------------------------------------------------------------------------------------------------------------------------------------

-- source reconciliation for an unusual revenue suprise of (-24%) spotted on ('2021-10-28')
-- previous estimate ($117.99B) verified estimate ($84.85B)
UPDATE earnings 
SET revenue_estimated = 84850000000
WHERE symbol = 'AAPL'
	AND earnings_date = '2021-10-28';
 
-- Recalculateing revenue suprise
SELECT 
    ROUND(
        ((revenue_actual - revenue_estimated) / NULLIF(revenue_estimated, 0)) * 100, 2) 
			AS  revenue_surprise_pct 
FROM earnings
WHERE symbol = 'AAPL'
  AND earnings_date = '2021-10-28';
-- Result = (-1.7%) instead of (-24%)
