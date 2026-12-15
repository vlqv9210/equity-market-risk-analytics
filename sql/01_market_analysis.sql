
-- =====================================================
-- Equity Performance & Market Risk Analytics
-- Author: Vy Vuong
-- Phase 3: SQL Database and Financial Analysis
-- =====================================================


-- 1. Create company dimension table

CREATE TABLE IF NOT EXISTS companies (
    ticker TEXT PRIMARY KEY,
    company TEXT NOT NULL,
    sector TEXT NOT NULL
);


-- 2. Create monthly returns fact table

CREATE TABLE IF NOT EXISTS monthly_returns (
    date TEXT NOT NULL,
    ticker TEXT NOT NULL,
    monthly_return REAL NOT NULL,
    year INTEGER NOT NULL,
    economic_period TEXT NOT NULL,

    PRIMARY KEY (date, ticker),

    FOREIGN KEY (ticker)
        REFERENCES companies(ticker),

    CHECK (monthly_return > -1)
);


-- 3. Create index for analytical queries

CREATE INDEX IF NOT EXISTS idx_returns_ticker_date
ON monthly_returns(ticker, date);


-- =====================================================
-- ANALYSIS 1
-- Overall financial performance
-- =====================================================

DROP VIEW IF EXISTS vw_performance_summary;

CREATE VIEW vw_performance_summary AS

SELECT
    c.ticker,
    c.company,
    c.sector,
    COUNT(*) AS observations,

    ROUND(
        AVG(r.monthly_return) * 100, 4
    ) AS avg_monthly_return_pct,

    ROUND(
        MIN(r.monthly_return) * 100, 2
    ) AS worst_month_pct,

    ROUND(
        MAX(r.monthly_return) * 100, 2
    ) AS best_month_pct,

    ROUND(
        100.0 * AVG(
            CASE
                WHEN r.monthly_return > 0 THEN 1
                ELSE 0
            END
        ), 2
    ) AS positive_month_rate_pct

FROM monthly_returns r

INNER JOIN companies c
    ON r.ticker = c.ticker

GROUP BY
    c.ticker,
    c.company,
    c.sector;


-- =====================================================
-- ANALYSIS 2
-- Monthly performance relative to the market
-- =====================================================

DROP VIEW IF EXISTS vw_market_comparison;

CREATE VIEW vw_market_comparison AS

WITH market_returns AS (

    SELECT
        date,
        monthly_return AS market_return

    FROM monthly_returns

    WHERE ticker = 'SPY'

)

SELECT
    r.date,
    r.ticker,
    c.company,
    r.year,
    r.economic_period,

    r.monthly_return,
    m.market_return,

    r.monthly_return - m.market_return
        AS return_above_market,

    CASE
        WHEN r.monthly_return > m.market_return
            THEN 1
        ELSE 0
    END AS outperformed_market

FROM monthly_returns r

INNER JOIN market_returns m
    ON r.date = m.date

INNER JOIN companies c
    ON r.ticker = c.ticker

WHERE r.ticker <> 'SPY';


-- =====================================================
-- ANALYSIS 3
-- Market outperformance summary
-- =====================================================

DROP VIEW IF EXISTS vw_outperformance_summary;

CREATE VIEW vw_outperformance_summary AS

SELECT
    ticker,
    company,

    COUNT(*) AS total_months,

    SUM(outperformed_market)
        AS months_outperformed,

    ROUND(
        AVG(outperformed_market) * 100, 2
    ) AS outperformance_rate_pct,

    ROUND(
        AVG(return_above_market) * 100, 4
    ) AS avg_return_above_market_pct

FROM vw_market_comparison

GROUP BY
    ticker,
    company;


-- =====================================================
-- ANALYSIS 4
-- Yearly performance ranking
-- =====================================================

DROP VIEW IF EXISTS vw_yearly_ranking;

CREATE VIEW vw_yearly_ranking AS

WITH yearly_performance AS (

    SELECT
        year,
        ticker,
        COUNT(*) AS months,
        AVG(monthly_return) AS avg_monthly_return

    FROM monthly_returns

    WHERE ticker <> 'SPY'

    GROUP BY
        year,
        ticker

)

SELECT
    year,
    ticker,
    months,

    ROUND(
        avg_monthly_return * 100, 4
    ) AS avg_monthly_return_pct,

    DENSE_RANK() OVER (
        PARTITION BY year
        ORDER BY avg_monthly_return DESC
    ) AS performance_rank

FROM yearly_performance;


-- =====================================================
-- ANALYSIS 5
-- Performance across economic periods
-- =====================================================

DROP VIEW IF EXISTS vw_period_performance;

CREATE VIEW vw_period_performance AS

SELECT
    r.economic_period,
    r.ticker,
    c.company,

    COUNT(*) AS observations,

    ROUND(
        AVG(r.monthly_return) * 100, 4
    ) AS avg_monthly_return_pct,

    ROUND(
        MIN(r.monthly_return) * 100, 2
    ) AS worst_month_pct,

    ROUND(
        MAX(r.monthly_return) * 100, 2
    ) AS best_month_pct

FROM monthly_returns r

INNER JOIN companies c
    ON r.ticker = c.ticker

GROUP BY
    r.economic_period,
    r.ticker,
    c.company;


-- =====================================================
-- ANALYSIS 6
-- Rolling 12-month average monthly return
-- =====================================================

DROP VIEW IF EXISTS vw_rolling_performance;

CREATE VIEW vw_rolling_performance AS

WITH rolling_returns AS (

    SELECT
        date,
        ticker,
        monthly_return,

        AVG(monthly_return) OVER (
            PARTITION BY ticker
            ORDER BY date
            ROWS BETWEEN 11 PRECEDING
                AND CURRENT ROW
        ) AS rolling_avg,

        COUNT(*) OVER (
            PARTITION BY ticker
            ORDER BY date
            ROWS BETWEEN 11 PRECEDING
                AND CURRENT ROW
        ) AS window_months

    FROM monthly_returns

)

SELECT
    date,
    ticker,
    monthly_return,

    CASE
        WHEN window_months = 12
        THEN rolling_avg
        ELSE NULL
    END AS rolling_12m_avg_return

FROM rolling_returns;
