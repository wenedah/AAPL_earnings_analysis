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
