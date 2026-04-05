-- FTSE 100 Dividend Consistency & Price Stability Analysis
-- Portfolio SQL queries ordered from beginner to advanced


-- =========================================================
-- BEGINNER QUERIES
-- =========================================================

-- 1. View all companies in the sample
-- This shows every row and column in the companies table.
SELECT *
FROM companies;


-- 2. Count how many companies are in the sample
-- COUNT(*) counts the number of rows in the table.
SELECT COUNT(*) AS total_companies
FROM companies;


-- 3. Count how many different years each company paid dividends
-- strftime('%Y', ex_date) extracts the year from each dividend date.
-- DISTINCT makes sure each year is counted only once per company.
SELECT 
    ticker,
    company_name,
    COUNT(DISTINCT strftime('%Y', ex_date)) AS dividend_years
FROM dividends
GROUP BY ticker, company_name
ORDER BY dividend_years DESC, company_name;


-- 4. Find companies that paid dividends every year from 2014 to 2024
-- There are 11 years in this range, so dividend_years must equal 11.
SELECT 
    ticker,
    company_name,
    COUNT(DISTINCT strftime('%Y', ex_date)) AS dividend_years
FROM dividends
WHERE ex_date BETWEEN '2014-01-01' AND '2024-12-31'
GROUP BY ticker, company_name
HAVING COUNT(DISTINCT strftime('%Y', ex_date)) = 11
ORDER BY company_name;


-- 5. Average dividend payment by sector
-- This joins dividends to companies so we can group the results by sector.
SELECT 
    c.sector,
    ROUND(AVG(d.dividend_per_share), 4) AS avg_dividend_per_payment,
    COUNT(*) AS total_dividend_payments
FROM dividends d
JOIN companies c
    ON d.ticker = c.ticker
GROUP BY c.sector
ORDER BY avg_dividend_per_payment DESC;


-- =========================================================
-- INTERMEDIATE QUERIES
-- =========================================================

-- 6. Find companies that increased annual dividends every year
-- First, annual dividend totals are calculated.
-- Then LAG() compares each year with the previous year for the same company.
WITH annual_dividends AS (
    SELECT 
        ticker,
        company_name,
        CAST(strftime('%Y', ex_date) AS INTEGER) AS dividend_year,
        ROUND(SUM(dividend_per_share), 4) AS annual_dividend
    FROM dividends
    WHERE ex_date BETWEEN '2014-01-01' AND '2024-12-31'
    GROUP BY 
        ticker,
        company_name,
        CAST(strftime('%Y', ex_date) AS INTEGER)
),
dividend_growth_check AS (
    SELECT 
        ticker,
        company_name,
        dividend_year,
        annual_dividend,
        LAG(annual_dividend) OVER (
            PARTITION BY ticker
            ORDER BY dividend_year
        ) AS previous_year_dividend
    FROM annual_dividends
)
SELECT 
    ticker,
    company_name
FROM dividend_growth_check
GROUP BY ticker, company_name
HAVING COUNT(*) = 11
   AND SUM(
       CASE 
           WHEN previous_year_dividend IS NOT NULL 
                AND annual_dividend > previous_year_dividend
           THEN 1
           ELSE 0
       END
   ) = 10
ORDER BY company_name;


-- 7. Calculate 5-year dividend CAGR from 2019 to 2024
-- CAGR shows the average yearly growth rate over the period.
WITH annual_dividends AS (
    SELECT 
        ticker,
        company_name,
        CAST(strftime('%Y', ex_date) AS INTEGER) AS dividend_year,
        ROUND(SUM(dividend_per_share), 4) AS annual_dividend
    FROM dividends
    WHERE ex_date BETWEEN '2014-01-01' AND '2024-12-31'
    GROUP BY 
        ticker,
        company_name,
        CAST(strftime('%Y', ex_date) AS INTEGER)
),
dividend_2019_2024 AS (
    SELECT 
        ticker,
        company_name,
        MAX(CASE WHEN dividend_year = 2019 THEN annual_dividend END) AS dividend_2019,
        MAX(CASE WHEN dividend_year = 2024 THEN annual_dividend END) AS dividend_2024
    FROM annual_dividends
    GROUP BY ticker, company_name
)
SELECT 
    ticker,
    company_name,
    ROUND(dividend_2019, 4) AS dividend_2019,
    ROUND(dividend_2024, 4) AS dividend_2024,
    ROUND((POWER(dividend_2024 * 1.0 / dividend_2019, 1.0 / 5) - 1) * 100, 2) AS dividend_cagr_5y_pct
FROM dividend_2019_2024
WHERE dividend_2019 IS NOT NULL
  AND dividend_2024 IS NOT NULL
  AND dividend_2019 > 0
ORDER BY dividend_cagr_5y_pct DESC;


-- 8. Calculate 2024 dividend yield
-- Dividend yield = annual dividend / latest share price.
WITH annual_dividends_2024 AS (
    SELECT 
        ticker,
        company_name,
        ROUND(SUM(dividend_per_share), 4) AS annual_dividend_2024
    FROM dividends
    WHERE ex_date BETWEEN '2024-01-01' AND '2024-12-31'
    GROUP BY ticker, company_name
),
latest_prices_2024 AS (
    SELECT 
        ticker,
        company_name,
        date,
        close_price,
        ROW_NUMBER() OVER (
            PARTITION BY ticker
            ORDER BY date DESC
        ) AS rn
    FROM stock_prices
    WHERE date BETWEEN '2024-01-01' AND '2024-12-31'
)
SELECT 
    d.ticker,
    d.company_name,
    d.annual_dividend_2024,
    p.close_price AS latest_close_price_2024,
    ROUND((d.annual_dividend_2024 / p.close_price) * 100, 2) AS dividend_yield_pct
FROM annual_dividends_2024 d
JOIN latest_prices_2024 p
    ON d.ticker = p.ticker
WHERE p.rn = 1
ORDER BY dividend_yield_pct DESC;


-- =========================================================
-- ADVANCED QUERIES
-- =========================================================

-- 9. Calculate monthly price volatility for each company
-- Volatility is measured here using the standard deviation of monthly returns.
WITH monthly_returns AS (
    SELECT 
        ticker,
        company_name,
        date,
        close_price,
        LAG(close_price) OVER (
            PARTITION BY ticker
            ORDER BY date
        ) AS previous_close_price,
        (
            (close_price - LAG(close_price) OVER (
                PARTITION BY ticker
                ORDER BY date
            )) * 1.0
            / LAG(close_price) OVER (
                PARTITION BY ticker
                ORDER BY date
            )
        ) AS monthly_return
    FROM stock_prices
),
volatility_inputs AS (
    SELECT 
        ticker,
        company_name,
        monthly_return,
        AVG(monthly_return) OVER (
            PARTITION BY ticker
        ) AS avg_monthly_return
    FROM monthly_returns
    WHERE previous_close_price IS NOT NULL
)
SELECT 
    ticker,
    company_name,
    ROUND(
        SQRT(
            AVG(
                (monthly_return - avg_monthly_return) *
                (monthly_return - avg_monthly_return)
            )
        ) * 100,
        2
    ) AS monthly_volatility_pct
FROM volatility_inputs
GROUP BY ticker, company_name
ORDER BY monthly_volatility_pct ASC;


-- 10. Rank companies using dividend growth and price stability together
-- This combines:
-- 1) how many years dividends grew
-- 2) 5-year dividend CAGR
-- 3) monthly price volatility
-- DENSE_RANK() gives each company a rank on each measure.
WITH annual_dividends AS (
    SELECT 
        ticker,
        company_name,
        CAST(strftime('%Y', ex_date) AS INTEGER) AS dividend_year,
        ROUND(SUM(dividend_per_share), 4) AS annual_dividend
    FROM dividends
    WHERE ex_date BETWEEN '2014-01-01' AND '2024-12-31'
    GROUP BY 
        ticker,
        company_name,
        CAST(strftime('%Y', ex_date) AS INTEGER)
),
growth_flags AS (
    SELECT 
        ticker,
        company_name,
        dividend_year,
        annual_dividend,
        LAG(annual_dividend) OVER (
            PARTITION BY ticker
            ORDER BY dividend_year
        ) AS previous_year_dividend
    FROM annual_dividends
),
consistency_scores AS (
    SELECT 
        ticker,
        company_name,
        SUM(
            CASE 
                WHEN previous_year_dividend IS NOT NULL 
                     AND annual_dividend > previous_year_dividend
                THEN 1
                ELSE 0
            END
        ) AS growth_years_count
    FROM growth_flags
    GROUP BY ticker, company_name
),
cagr_inputs AS (
    SELECT 
        ticker,
        company_name,
        MAX(CASE WHEN dividend_year = 2019 THEN annual_dividend END) AS dividend_2019,
        MAX(CASE WHEN dividend_year = 2024 THEN annual_dividend END) AS dividend_2024
    FROM annual_dividends
    GROUP BY ticker, company_name
),
cagr_scores AS (
    SELECT 
        ticker,
        company_name,
        ROUND((POWER(dividend_2024 * 1.0 / dividend_2019, 1.0 / 5) - 1) * 100, 2) AS dividend_cagr_5y_pct
    FROM cagr_inputs
    WHERE dividend_2019 IS NOT NULL
      AND dividend_2024 IS NOT NULL
      AND dividend_2019 > 0
),
monthly_returns AS (
    SELECT 
        ticker,
        company_name,
        date,
        close_price,
        LAG(close_price) OVER (
            PARTITION BY ticker
            ORDER BY date
        ) AS previous_close_price,
        (
            (close_price - LAG(close_price) OVER (
                PARTITION BY ticker
                ORDER BY date
            )) * 1.0
            / LAG(close_price) OVER (
                PARTITION BY ticker
                ORDER BY date
            )
        ) AS monthly_return
    FROM stock_prices
),
volatility_inputs AS (
    SELECT 
        ticker,
        company_name,
        monthly_return,
        AVG(monthly_return) OVER (
            PARTITION BY ticker
        ) AS avg_monthly_return
    FROM monthly_returns
    WHERE previous_close_price IS NOT NULL
),
volatility_scores AS (
    SELECT 
        ticker,
        company_name,
        ROUND(
            SQRT(
                AVG(
                    (monthly_return - avg_monthly_return) *
                    (monthly_return - avg_monthly_return)
                )
            ) * 100,
            2
        ) AS monthly_volatility_pct
    FROM volatility_inputs
    GROUP BY ticker, company_name
),
combined_metrics AS (
    SELECT 
        c.ticker,
        c.company_name,
        c.growth_years_count,
        g.dividend_cagr_5y_pct,
        v.monthly_volatility_pct
    FROM consistency_scores c
    JOIN cagr_scores g
        ON c.ticker = g.ticker
    JOIN volatility_scores v
        ON c.ticker = v.ticker
),
ranked_metrics AS (
    SELECT 
        ticker,
        company_name,
        growth_years_count,
        dividend_cagr_5y_pct,
        monthly_volatility_pct,
        DENSE_RANK() OVER (ORDER BY growth_years_count DESC) AS consistency_rank,
        DENSE_RANK() OVER (ORDER BY dividend_cagr_5y_pct DESC) AS cagr_rank,
        DENSE_RANK() OVER (ORDER BY monthly_volatility_pct ASC) AS stability_rank
    FROM combined_metrics
)
SELECT 
    ticker,
    company_name,
    growth_years_count,
    dividend_cagr_5y_pct,
    monthly_volatility_pct,
    consistency_rank,
    cagr_rank,
    stability_rank,
    ROUND((consistency_rank + cagr_rank + stability_rank) * 1.0 / 3, 2) AS average_rank_score
FROM ranked_metrics
ORDER BY average_rank_score ASC, company_name;
