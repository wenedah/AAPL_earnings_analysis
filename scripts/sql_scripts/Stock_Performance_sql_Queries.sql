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
