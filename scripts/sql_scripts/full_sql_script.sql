-- =====================================================
-- PROJECT: Apple Earnings and Stock Price Analysis
-- BUSINESS QUESTION:
-- =====================================================

-- Creating Tables to import the data set into posqreSQL

CREATE TABLE stock_historical_prices (
 symbol VARCHAR(10),
 date	 DATE,
 open  NUMERIC,
 high  NUMERIC,
 low   NUMERIC,
 close  NUMERIC,
 volume  BIGINT,
 change  NUMERIC,
 changepercent NUMERIC,
 vwap 	NUMERIC
);

CREATE TABLE earnings (
    id SERIAL PRIMARY KEY,
    symbol VARCHAR(10),
    earnings_date DATE,
    eps_actual NUMERIC,
    eps_estimated NUMERIC,
    revenue_actual NUMERIC,
    revenue_estimated NUMERIC,
    last_updated DATE
);

SELECT *
FROM earnings
limit 5;

-- counting rows to ensure a camplete dataset 
SELECT COUNT(*)
FROM earnings;
-- result = 165 rows

SELECT *
FROM earnings
limit 5;

SELECT *
FROM stock_historical_prices
limit 5;

-- renaming stock price table
ALTER TABLE stock_historical_prices RENAME TO daily_stock_prices;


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


SELECT *
FROM daily_stock_prices;

--checking earliest date and the latest date since AAPL started releasing earnings report, and total years. 
SELECT
    MIN(earnings_date) AS earliest_earnings_date,
    MAX(earnings_date) AS latest_earnings_date,
	EXTRACT (YEAR FROM MAX(earnings_date)) - EXTRACT (YEAR FROM MIN (earnings_date)) AS Total_years,
    COUNT(*) AS total_records
FROM earnings;
-- "1985-09-30"	- "2026-10-29" = 41 years in total

-- aapl daily stock prices total years 
SELECT
    MIN(date) AS earliest_price_date,
    MAX(date) AS latest_price_date,
	EXTRACT (YEAR FROM MAX(date)) - EXTRACT (YEAR FROM MIN (date)) AS Total_years,
    COUNT(*) AS total_records
FROM daily_stock_prices;
-- "2021-10-05"	- "2026-10-02" = 5years in total


--Identifying the latest 20 earnings
SELECT
    symbol,
    earnings_date,
    eps_actual,
    eps_estimated,
    revenue_actual,
    revenue_estimated
FROM earnings
WHERE earnings_date <= CURRENT_DATE
  AND eps_actual IS NOT NULL
  AND revenue_actual IS NOT NULL
ORDER BY earnings_date DESC
LIMIT 20;
-- Result = '2021-10-28', '2022-01-27', '2022-04-28', '2022-07-28',
		--	'2022-10-27','2023-02-02', '2023-05-04', '2023-08-03', 
		--	'2023-11-02', '2024-02-01', '2024-05-02', '2024-08-01'
		--	'2024-10-31', '2025-01-30','2025-05-01', '2025-07-31', 
		--	'2025-10-30', '2026-01-29', '2026-04-30', '2026-07-30'


-- Identifying the latest 20 earnings events and connecting each event to the surrounding stock-price data.
SELECT
    symbol,
    earnings_date,
    eps_actual,
    eps_estimated,
    revenue_actual,
    revenue_estimated
FROM earnings
WHERE (eps_actual, revenue_actual) is NOT NULL
ORDER BY earnings_date DESC
LIMIT 20;

-- using the 20 earnings report dates & connecting them to the surrounding daily_stock_prices data.
--'2021-10-28', '2022-01-27', '2022-04-28', '2022-07-28', '2022-10-27', 
--'2023-02-02', '2023-05-04', '2023-08-03', '2023-11-02', '2024-02-01', 
--'2024-05-02', '2024-08-01', '2024-10-31', '2025-01-30', '2025-05-01', 
--'2025-07-31', '2025-10-30', '2026-01-29', '2026-04-30', '2026-07-30'

-- total of rows between both dates in daily_stock_prices 
SELECT COUNT(*) AS total_rows 
FROM daily_stock_prices
WHERE date BETWEEN '2021-10-28' AND '2026-07-30';
-- Result = 1192 

-- Checking whether stock price records exist around these dates
-- We need to see the trading sessions around the four announcements, not just the announcement dates themselves.
-- The query covers several calendar days before and after the events. That helps us
-- see which dates have stock-price records and whether the data includes the surrounding trading sessions.
SELECT
    symbol,
    date,
    open,
    close
FROM daily_stock_prices
WHERE date BETWEEN '2021-10-25' AND  '2026-08-04'
ORDER BY date  desc;

-- Identifying the latest 20 earnings events with its stock-price data.
SELECT
    symbol,
    date,
	open,
    close
FROM daily_stock_prices
WHERE 
	date in ('2021-10-28', '2022-01-27', '2022-04-28', '2022-07-28', '2022-10-27', 
'2023-02-02', '2023-05-04', '2023-08-03', '2023-11-02', '2024-02-01', 
'2024-05-02', '2024-08-01', '2024-10-31', '2025-01-30', '2025-05-01', 
'2025-07-31', '2025-10-30', '2026-01-29', '2026-04-30', '2026-07-30')
ORDER BY date;

-- checking the years betwen the lastest 20 earnings announcement

SELECT (MAX(earnings_date) - MIN(earnings_date)) / 365.25 AS total_years
FROM earnings
WHERE earnings_date IN ( '2021-10-28', '2022-01-27', '2022-04-28', '2022-07-28',
						'2022-10-27','2023-02-02', '2023-05-04', '2023-08-03', 
						'2023-11-02', '2024-02-01', '2024-05-02', '2024-08-01',
						'2024-10-31', '2025-01-30','2025-05-01', '2025-07-31', 
						'2025-10-30', '2026-01-29', '2026-04-30', '2026-07-30');
-- total = 4.7 approx - 5years


-- SECTION 1: Calculate EPS Surprise

--We're calculating the difference between Apple's actual EPS and the analysts' EPS.
-- Measures how much actual earnings per share exceeded or fell below analysts' estimates.

SELECT
    symbol,
    earnings_date,
    eps_actual,
    eps_estimated,
    eps_actual - eps_estimated AS eps_surprise 
FROM earnings
WHERE earnings_date IN ('2021-10-28', '2022-01-27', '2022-04-28', '2022-07-28',
						'2022-10-27','2023-02-02', '2023-05-04', '2023-08-03', 
						'2023-11-02', '2024-02-01', '2024-05-02', '2024-08-01',
						'2024-10-31', '2025-01-30','2025-05-01', '2025-07-31', 
						'2025-10-30', '2026-01-29', '2026-04-30', '2026-07-30')
ORDER BY earnings_date DESC;
-- EPS surprise = EPS Actual - EPS Estimate


--Calculate the EPS surprise percentage 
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



-- Calculating Revenue Surprise
-- Measures the difference between actual revenue and analysts revenue estimates
SELECT
    symbol,
    earnings_date,
    revenue_actual,
    revenue_estimated,
    revenue_actual - revenue_estimated AS revenue_surprise 
FROM earnings
WHERE earnings_date IN ('2021-10-28', '2022-01-27', '2022-04-28', '2022-07-28',
						'2022-10-27','2023-02-02', '2023-05-04', '2023-08-03', 
						'2023-11-02', '2024-02-01', '2024-05-02', '2024-08-01',
						'2024-10-31', '2025-01-30','2025-05-01', '2025-07-31', 
						'2025-10-30', '2026-01-29', '2026-04-30', '2026-07-30')
ORDER BY earnings_date DESC;

-- Calculating Revenue Surprise
SELECT
    symbol,
    earnings_date,
    revenue_actual,
    revenue_estimated,
   ROUND ((revenue_actual - revenue_estimated)/ ABS(revenue_estimated) * 100, 2) AS revenue_surprise_percentage
FROM earnings
WHERE earnings_date IN ('2021-10-28', '2022-01-27', '2022-04-28', '2022-07-28',
						'2022-10-27','2023-02-02', '2023-05-04', '2023-08-03', 
						'2023-11-02', '2024-02-01', '2024-05-02', '2024-08-01',
						'2024-10-31', '2025-01-30','2025-05-01', '2025-07-31', 
						'2025-10-30', '2026-01-29', '2026-04-30', '2026-07-30')
ORDER BY earnings_date DESC;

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


--Question we're answering: Did Apple beat or miss expectations on EPS and revenue in each quarter?
SELECT
    symbol,
    earnings_date,
	eps_actual,
    eps_estimated,
   ROUND ((eps_actual - eps_estimated)/ ABS(eps_estimated) * 100, 2) AS eps_surprise_pct,
    revenue_actual,
    revenue_estimated,
   ROUND ((revenue_actual - revenue_estimated)/ ABS(revenue_estimated) * 100, 2) AS revenue_surprise_pct
FROM earnings
WHERE earnings_date IN ('2021-10-28', '2022-01-27', '2022-04-28', '2022-07-28',
						'2022-10-27','2023-02-02', '2023-05-04', '2023-08-03', 
						'2023-11-02', '2024-02-01', '2024-05-02', '2024-08-01',
						'2024-10-31', '2025-01-30','2025-05-01', '2025-07-31', 
						'2025-10-30', '2026-01-29', '2026-04-30', '2026-07-30')
ORDER BY earnings_date DESC;

--Result = Revenur suprise (beat)18 out of 20  | EPS suprise (beat)19 out of 20 in the past 4.7 years(20 earnings report).


SELECT (MAX(earnings_date) - MIN(earnings_date)) / 365.25 AS total_years
FROM earnings
WHERE earnings_date IN ('2021-10-28', '2022-01-27', '2022-04-28', '2022-07-28',
						'2022-10-27','2023-02-02', '2023-05-04', '2023-08-03', 
						'2023-11-02', '2024-02-01', '2024-05-02', '2024-08-01',
						'2024-10-31', '2025-01-30','2025-05-01', '2025-07-31', 
						'2025-10-30', '2026-01-29', '2026-04-30', '2026-07-30');


--  Analyzing Stock Price Reactions
-- to examine subsequent price movements.
----------------------------------------------------------------------------------

-- Calculating the stock's price opening gap & Calculating 1-Day Returns:   
-- (opening gap) Basically the difference & %difference between the, earnings event close price and the next trading day open price 
-- Since Earnings was announced at the end of regular trading hours,
-- (so we want to see how much the price got affected betwween the close and next day open) like CME GAP 

WITH price_sessions AS (
    SELECT
        symbol,
        date,
        open,
        close,
        LEAD(date) OVER (
            PARTITION BY symbol
            ORDER BY date
        ) AS next_trading_date,
        LEAD(open) OVER (PARTITION BY symbol ORDER BY date) AS next_open,
        LEAD(close) OVER (PARTITION BY symbol ORDER BY date) AS next_close
    FROM daily_stock_prices
    WHERE date BETWEEN '2021-10-28' AND '2026-08-03')
SELECT
    p.symbol,
    date AS earnings_date,
	ROUND ((eps_actual - eps_estimated)/ ABS(eps_estimated) * 100, 2) AS eps_surprise_pct,
   ROUND ((revenue_actual - revenue_estimated)/ ABS(revenue_estimated) * 100, 2) AS revenue_surprise_pct,
    close AS announcement_day_close,
    next_trading_date,
    next_open,
    next_close,
    ROUND(
        ((next_open - close) / NULLIF(close, 0)) * 100,2) AS opening_gap_pct,
    ROUND(
        ((next_close - close) / NULLIF(close, 0)) * 100,2) AS next_session_return_pct
FROM price_sessions p
join earnings e
	ON p.symbol = e.symbol
       AND p.date = e.earnings_date
WHERE date IN ('2021-10-28', '2022-01-27', '2022-04-28', '2022-07-28',
				'2022-10-27','2023-02-02', '2023-05-04', '2023-08-03', 
				'2023-11-02', '2024-02-01', '2024-05-02', '2024-08-01',
				'2024-10-31', '2025-01-30','2025-05-01', '2025-07-31', 
				'2025-10-30', '2026-01-29', '2026-04-30', '2026-07-30')
ORDER BY date desc;

-- so i just added recenue suprise and eps suprise see if the ones with negative opening gap percentage 
-- had higher eps and revenue suprise 


-- OBSERVATION  Despite having higer EPS_SUPRISE on almost all, just a few had higher trading prices the next day opening 
-- while most had negetive opening_gap_pct 
-- Despite having higer EPS_SUPRISE on almost all


-- Calculating 3-Day and 5-Day Returns
-- Measures cumulative stock returns after each announcement.
-- What are we measuring?
-- comparing Apple's closing price on the earnings announcement date with its closing price after 3 and 5 subsequent trading sessions.
-- WHY?? : Measuring these periods helps us investigate the difference between the immediate and short-term reactions.

WITH earnings_events AS (
    SELECT
        symbol,
        earnings_date
    FROM earnings
    WHERE earnings_date IN (
        '2021-10-28', '2022-01-27', '2022-04-28', '2022-07-28',
		'2022-10-27','2023-02-02', '2023-05-04', '2023-08-03', 
		'2023-11-02', '2024-02-01', '2024-05-02', '2024-08-01',
		'2024-10-31', '2025-01-30','2025-05-01', '2025-07-31', 
		'2025-10-30', '2026-01-29', '2026-04-30', '2026-07-30'
    )
),
event_prices AS (
    SELECT
        e.symbol,
        e.earnings_date,
        p.close AS announcement_close,

        day3.date AS day3_date,
        day3.close AS day3_close,

        day5.date AS day5_date,
        day5.close AS day5_close

    FROM earnings_events e

    JOIN daily_stock_prices p
        ON p.symbol = e.symbol
       AND p.date = e.earnings_date

    JOIN LATERAL (
        SELECT
            d.date,
            d.close
        FROM daily_stock_prices d
        WHERE d.symbol = e.symbol
          AND d.date > e.earnings_date
        ORDER BY d.date
        OFFSET 2
        LIMIT 1
    ) day3 ON TRUE

    JOIN LATERAL (
        SELECT
            d.date,
            d.close
        FROM daily_stock_prices d
        WHERE d.symbol = e.symbol
          AND d.date > e.earnings_date
        ORDER BY d.date
        OFFSET 4
        LIMIT 1
    ) day5 ON TRUE
)
SELECT
    symbol,
    earnings_date,
    announcement_close,

    day3_date,
    day3_close,

    ROUND(
        ((day3_close - announcement_close)
        / NULLIF(announcement_close, 0)) * 100,
        2
    ) AS return_after_3_sessions_pct,

    day5_date,
    day5_close,

    ROUND(
        ((day5_close - announcement_close)
        / NULLIF(announcement_close, 0)) * 100,
        2
    ) AS return_after_5_sessions_pct

FROM event_prices
ORDER BY earnings_date DESC;


-- adding all Calculations of stock returns after 1, 3, and 5 trading sessions.
WITH earnings_events AS (
    SELECT
        symbol,
        earnings_date,
        eps_actual,
        eps_estimated,
        revenue_actual,
        revenue_estimated
    FROM earnings
    WHERE earnings_date IN (
        '2021-10-28', '2022-01-27', '2022-04-28', '2022-07-28',
		'2022-10-27','2023-02-02', '2023-05-04', '2023-08-03', 
		'2023-11-02', '2024-02-01', '2024-05-02', '2024-08-01',
		'2024-10-31', '2025-01-30','2025-05-01', '2025-07-31', 
		'2025-10-30', '2026-01-29', '2026-04-30', '2026-07-30')
),
event_prices AS (
    SELECT
        e.symbol,
        e.earnings_date,
        p.close AS announcement_close,

        d1.date AS day1_date,
        d1.open AS day1_open,
        d1.close AS day1_close,

        d3.date AS day3_date,
        d3.close AS day3_close,

        d5.date AS day5_date,
        d5.close AS day5_close

    FROM earnings_events e

    JOIN daily_stock_prices p
        ON p.symbol = e.symbol
       AND p.date = e.earnings_date

    JOIN LATERAL (
        SELECT date, open, close
        FROM daily_stock_prices d
        WHERE d.symbol = e.symbol
          AND d.date > e.earnings_date
        ORDER BY d.date
        OFFSET 0 LIMIT 1
    ) d1 ON TRUE

    JOIN LATERAL (
        SELECT date, close
        FROM daily_stock_prices d
        WHERE d.symbol = e.symbol
          AND d.date > e.earnings_date
        ORDER BY d.date
        OFFSET 2 LIMIT 1
    ) d3 ON TRUE

    JOIN LATERAL (
        SELECT date, close
        FROM daily_stock_prices d
        WHERE d.symbol = e.symbol
          AND d.date > e.earnings_date
        ORDER BY d.date
        OFFSET 4 LIMIT 1
    ) d5 ON TRUE
)
SELECT
    e.symbol,
    e.earnings_date,

    e.eps_actual,
    e.eps_estimated,
    ROUND(
        ((e.eps_actual - e.eps_estimated)
        / NULLIF(ABS(e.eps_estimated), 0)) * 100,
        2
    ) AS eps_surprise_pct,

    e.revenue_actual,
    e.revenue_estimated,
    ROUND(
        ((e.revenue_actual - e.revenue_estimated)
        / NULLIF(e.revenue_estimated, 0)) * 100,
        2
    ) AS revenue_surprise_pct,

    p.announcement_close,

    p.day1_date,
    p.day1_open,
    p.day1_close,

    ROUND(
        ((p.day1_open - p.announcement_close)
        / NULLIF(p.announcement_close, 0)) * 100,
        2
    ) AS opening_gap_pct,

    ROUND(
        ((p.day1_close - p.announcement_close)
        / NULLIF(p.announcement_close, 0)) * 100,
        2
    ) AS return_1_session_pct,

    p.day3_date,
    p.day3_close,
    ROUND(
        ((p.day3_close - p.announcement_close)
        / NULLIF(p.announcement_close, 0)) * 100,
        2
    ) AS return_3_sessions_pct,

    p.day5_date,
    p.day5_close,
    ROUND(
        ((p.day5_close - p.announcement_close)
        / NULLIF(p.announcement_close, 0)) * 100,
        2
    ) AS return_5_sessions_pct

FROM earnings_events e
JOIN event_prices p
    ON p.symbol = e.symbol
   AND p.earnings_date = e.earnings_date
ORDER BY e.earnings_date DESC;

-- Building the main earnings-impact table : 
--combining everything into one SQL query: EPS surprise, revenue surprise, opening gap, 
-- and stock returns after 1, 3, and 5 trading sessions.

CREATE TABLE earnings_performance_report AS
WITH earnings_events AS (
    SELECT
        symbol,
        earnings_date,
        eps_actual,
        eps_estimated,
        revenue_actual,
        revenue_estimated
    FROM earnings
    WHERE earnings_date IN (
        '2021-10-28', '2022-01-27', '2022-04-28', '2022-07-28',
		'2022-10-27','2023-02-02', '2023-05-04', '2023-08-03', 
		'2023-11-02', '2024-02-01', '2024-05-02', '2024-08-01',
		'2024-10-31', '2025-01-30','2025-05-01', '2025-07-31', 
		'2025-10-30', '2026-01-29', '2026-04-30', '2026-07-30')
),
event_prices AS (
    SELECT
        e.symbol,
        e.earnings_date,
        p.close AS announcement_close,

        d1.date AS day1_date,
        d1.open AS day1_open,
        d1.close AS day1_close,

        d3.date AS day3_date,
        d3.close AS day3_close,

        d5.date AS day5_date,
        d5.close AS day5_close

    FROM earnings_events e

    JOIN daily_stock_prices p
        ON p.symbol = e.symbol
       AND p.date = e.earnings_date

    JOIN LATERAL (
        SELECT date, open, close
        FROM daily_stock_prices d
        WHERE d.symbol = e.symbol
          AND d.date > e.earnings_date
        ORDER BY d.date
        OFFSET 0 LIMIT 1
    ) d1 ON TRUE

    JOIN LATERAL (
        SELECT date, close
        FROM daily_stock_prices d
        WHERE d.symbol = e.symbol
          AND d.date > e.earnings_date
        ORDER BY d.date
        OFFSET 2 LIMIT 1
    ) d3 ON TRUE

    JOIN LATERAL (
        SELECT date, close
        FROM daily_stock_prices d
        WHERE d.symbol = e.symbol
          AND d.date > e.earnings_date
        ORDER BY d.date
        OFFSET 4 LIMIT 1
    ) d5 ON TRUE
)
SELECT
    e.symbol,
    e.earnings_date,

    e.eps_actual,
    e.eps_estimated,
    ROUND(
        ((e.eps_actual - e.eps_estimated)
        / NULLIF(ABS(e.eps_estimated), 0)) * 100,
        2
    ) AS eps_surprise_pct,

    e.revenue_actual,
    e.revenue_estimated,
    ROUND(
        ((e.revenue_actual - e.revenue_estimated)
        / NULLIF(e.revenue_estimated, 0)) * 100,
        2
    ) AS revenue_surprise_pct,

    p.announcement_close,

    p.day1_date,
    p.day1_open,
    p.day1_close,

    ROUND(
        ((p.day1_open - p.announcement_close)
        / NULLIF(p.announcement_close, 0)) * 100,
        2
    ) AS opening_gap_pct,

    ROUND(
        ((p.day1_close - p.announcement_close)
        / NULLIF(p.announcement_close, 0)) * 100,
        2
    ) AS return_1_session_pct,

    p.day3_date,
    p.day3_close,
    ROUND(
        ((p.day3_close - p.announcement_close)
        / NULLIF(p.announcement_close, 0)) * 100,
        2
    ) AS return_3_sessions_pct,

    p.day5_date,
    p.day5_close,
    ROUND(
        ((p.day5_close - p.announcement_close)
        / NULLIF(p.announcement_close, 0)) * 100,
        2
    ) AS return_5_sessions_pct

FROM earnings_events e
JOIN event_prices p
    ON p.symbol = e.symbol
   AND p.earnings_date = e.earnings_date
ORDER BY e.earnings_date DESC;

-- This is the core dataset for this portfolio project.

SELECT *
FROM earnings_performance_report
order by earnings_date desc;
LIMIT ;
