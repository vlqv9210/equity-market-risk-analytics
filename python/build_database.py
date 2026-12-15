
"""
Equity Performance & Market Risk Analytics
Author: Vy Vuong
Phase 3: Database Integration and SQL Analysis
"""

from pathlib import Path
from contextlib import closing

import sqlite3
import pandas as pd


# =====================================================
# 1. Project Configuration
# =====================================================

PROJECT_ROOT = Path(__file__).resolve().parents[1]

DATA_DIR = PROJECT_ROOT / "data" / "processed"
SQL_DIR = PROJECT_ROOT / "sql"

DB_PATH = PROJECT_ROOT / "data" / "market_analytics.db"

OUTPUT_DIR = DATA_DIR / "sql_results"

OUTPUT_DIR.mkdir(parents=True, exist_ok=True)


# =====================================================
# 2. Load Processed Datasets
# =====================================================

companies = pd.read_csv(
    DATA_DIR / "company_information.csv"
)

returns = pd.read_csv(
    DATA_DIR / "monthly_returns_long.csv"
)

expected_tickers = {
    "MSFT", "WMT", "JPM", "XOM", "SPY"
}

if len(companies) != 5:
    raise ValueError("Expected five securities.")

if set(companies["Ticker"]) != expected_tickers:
    raise ValueError("Unexpected ticker symbols.")

if len(returns) != 600:
    raise ValueError("Expected 600 monthly records.")

if returns.duplicated(["Date", "Ticker"]).any():
    raise ValueError("Duplicate monthly records.")

if returns.isna().any().any():
    raise ValueError("Missing values detected.")

if set(returns["Ticker"]) != expected_tickers:
    raise ValueError("Unexpected return tickers.")

if not returns.groupby("Ticker").size().eq(120).all():
    raise ValueError("Expected 120 records per ticker.")


# =====================================================
# 3. Create Database
# =====================================================

with closing(sqlite3.connect(DB_PATH)) as conn:

    conn.execute("PRAGMA foreign_keys = ON")

    print("Connected to SQLite database.")


    # =================================================
    # 4. Execute SQL Schema and Views
    # =================================================

    sql_script = (
        SQL_DIR / "01_market_analysis.sql"
    ).read_text(encoding="utf-8")

    conn.executescript(sql_script)


    # =================================================
    # 5. Insert Data
    # =================================================

    company_records = companies[
        ["Ticker", "Company", "Sector"]
    ].itertuples(index=False, name=None)

    return_records = returns[
        [
            "Date",
            "Ticker",
            "Monthly_Return",
            "Year",
            "Economic_Period"
        ]
    ].itertuples(index=False, name=None)

    # Transaction prevents partial data replacement.

    with conn:

        conn.execute("DELETE FROM monthly_returns")
        conn.execute("DELETE FROM companies")

        conn.executemany(
            """
            INSERT INTO companies (
                ticker,
                company,
                sector
            )
            VALUES (?, ?, ?)
            """,
            company_records
        )

        conn.executemany(
            """
            INSERT INTO monthly_returns (
                date,
                ticker,
                monthly_return,
                year,
                economic_period
            )
            VALUES (?, ?, ?, ?, ?)
            """,
            return_records
        )


    # =================================================
    # 6. Database Validation
    # =================================================

    company_count = conn.execute(
        "SELECT COUNT(*) FROM companies"
    ).fetchone()[0]

    return_count = conn.execute(
        "SELECT COUNT(*) FROM monthly_returns"
    ).fetchone()[0]

    integrity = conn.execute(
        "PRAGMA integrity_check"
    ).fetchone()[0]

    foreign_key_errors = conn.execute(
        "PRAGMA foreign_key_check"
    ).fetchall()

    if (
        company_count != 5
        or return_count != 600
        or integrity != "ok"
        or foreign_key_errors
    ):
        raise ValueError("Database validation failed.")

    print("\nDATABASE VALIDATION")
    print("Companies:", company_count)
    print("Monthly records:", return_count)
    print("Integrity check:", integrity)
    print("Foreign key errors:", len(foreign_key_errors))


    # =================================================
    # 7. Run Analytical Queries
    # =================================================

    queries = {

        "performance_summary": """
            SELECT *
            FROM vw_performance_summary
            ORDER BY avg_monthly_return_pct DESC
        """,

        "market_comparison": """
            SELECT *
            FROM vw_market_comparison
            ORDER BY date, ticker
        """,

        "outperformance_summary": """
            SELECT *
            FROM vw_outperformance_summary
            ORDER BY outperformance_rate_pct DESC
        """,

        "yearly_ranking": """
            SELECT *
            FROM vw_yearly_ranking
            ORDER BY year, performance_rank
        """,

        "period_performance": """
            SELECT *
            FROM vw_period_performance
            ORDER BY
                economic_period,
                avg_monthly_return_pct DESC
        """,

        "rolling_performance": """
            SELECT *
            FROM vw_rolling_performance
            ORDER BY date, ticker
        """

    }


    # =================================================
    # 8. Export Query Results
    # =================================================

    for name, query in queries.items():

        result = pd.read_sql_query(query, conn)

        output_file = OUTPUT_DIR / f"{name}.csv"

        result.to_csv(output_file, index=False)

        print("\n" + "=" * 60)
        print(name.upper())
        print("=" * 60)

        print(result.head(15).to_string(index=False))

        print(f"\nTotal rows: {len(result)}")
        print(f"Saved: {output_file.name}")


print("\n" + "=" * 60)
print("SQL ANALYSIS COMPLETED")
print("=" * 60)

print("\nDatabase:", DB_PATH)
print("SQL results:", OUTPUT_DIR)
