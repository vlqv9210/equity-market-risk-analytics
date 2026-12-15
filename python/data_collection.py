
"""
Equity Performance & Market Risk Analytics
Author: Vy Vuong
Phase 1: Data Collection and Preparation
"""

from pathlib import Path

import pandas as pd
import numpy as np


# =====================================================
# 1. Project Configuration
# =====================================================

PROJECT_ROOT = Path(__file__).resolve().parents[1]

RAW_DIR = PROJECT_ROOT / "data" / "raw"
PROCESSED_DIR = PROJECT_ROOT / "data" / "processed"

RAW_DIR.mkdir(parents=True, exist_ok=True)
PROCESSED_DIR.mkdir(parents=True, exist_ok=True)

COMPANIES = {
    "MSFT": "Microsoft",
    "WMT": "Walmart",
    "JPM": "JPMorgan Chase",
    "XOM": "ExxonMobil",
    "SPY": "S&P 500 ETF"
}

SECTORS = {
    "MSFT": "Technology",
    "WMT": "Consumer Staples",
    "JPM": "Financial Services",
    "XOM": "Energy",
    "SPY": "Market Benchmark"
}

TICKERS = list(COMPANIES.keys())

START_DATE = "2015-12-01"
END_DATE = "2026-01-01"
INPUT_PATH = RAW_DIR / "daily_adjusted_prices.csv"


# =====================================================
# 2. Load Independently Authorized Historical Stock Prices
# =====================================================

# The public version performs no network requests. Supply a local CSV
# with Date and adjusted close columns MSFT, WMT, JPM, XOM, SPY.
if not INPUT_PATH.is_file():
    raise FileNotFoundError(
        "Provide an appropriately authorized daily adjusted price CSV at "
        f"{INPUT_PATH}. No data is bundled or downloaded."
    )

print("Loading local historical stock prices...")
daily_prices = pd.read_csv(INPUT_PATH, parse_dates=["Date"], index_col="Date")
if not set(TICKERS).issubset(daily_prices.columns):
    raise ValueError("Missing required ticker columns.")

daily_prices = daily_prices[TICKERS].apply(pd.to_numeric, errors="raise")
daily_prices = daily_prices.loc[
    (daily_prices.index >= pd.Timestamp(START_DATE)) &
    (daily_prices.index < pd.Timestamp(END_DATE))
].sort_index()
daily_prices.index.name = "Date"

if daily_prices.empty or daily_prices.index.hasnans:
    raise ValueError("No valid historical dates found.")
if not np.isfinite(daily_prices.to_numpy()).all():
    raise ValueError("Missing or non-finite adjusted prices.")


# =====================================================
# 3. Data Quality Validation
# =====================================================

print("\nDaily data dimensions:")
print(daily_prices.shape)

print("\nMissing values:")
print(daily_prices.isna().sum())

print("\nDuplicate dates:")
print(daily_prices.index.duplicated().sum())

if daily_prices.index.duplicated().any():
    raise ValueError("Duplicate dates detected.")

if daily_prices.isna().any().any():
    raise ValueError("Missing stock prices detected.")

if (daily_prices <= 0).any().any():
    raise ValueError("Invalid stock prices detected.")


# =====================================================
# 4. Calculate Month-End Adjusted Prices
# =====================================================

monthly_prices = daily_prices.resample("ME").last()

monthly_prices.index.name = "Date"

expected_dates = pd.date_range(
    start="2015-12-31",
    end="2025-12-31",
    freq="ME"
)

if not monthly_prices.index.equals(expected_dates):
    raise ValueError("Unexpected monthly price dates.")


# =====================================================
# 5. Calculate Monthly Returns
# =====================================================

monthly_returns = monthly_prices.pct_change(
    fill_method=None
)

monthly_returns = monthly_returns.loc[
    "2016-01-01":"2025-12-31"
]

monthly_returns.index.name = "Date"

if len(monthly_returns) != 120:
    raise ValueError("Expected 120 monthly observations.")

if monthly_returns.isna().any().any():
    raise ValueError("Missing monthly returns detected.")


# =====================================================
# 6. Create Wide Format Dataset
# =====================================================

# Used for statistical analysis in Python, R and Excel.

wide_returns = monthly_returns.rename(
    columns={"SPY": "Market"}
)

wide_returns.to_csv(
    PROCESSED_DIR / "monthly_returns_wide.csv"
)


# =====================================================
# 7. Create Long Format Dataset
# =====================================================

# Used for SQL and Tableau.

long_returns = monthly_returns.reset_index().melt(
    id_vars="Date",
    var_name="Ticker",
    value_name="Monthly_Return"
)

long_returns["Company"] = long_returns["Ticker"].map(
    COMPANIES
)

long_returns["Sector"] = long_returns["Ticker"].map(
    SECTORS
)

long_returns["Year"] = long_returns["Date"].dt.year
long_returns["Month"] = long_returns["Date"].dt.month

long_returns["Economic_Period"] = "2022-2025"

long_returns.loc[
    long_returns["Year"] <= 2019,
    "Economic_Period"
] = "2016-2019"

long_returns.loc[
    long_returns["Year"].between(2020, 2021),
    "Economic_Period"
] = "2020-2021"

long_returns = long_returns[
    [
        "Date",
        "Ticker",
        "Company",
        "Sector",
        "Year",
        "Month",
        "Economic_Period",
        "Monthly_Return"
    ]
]

long_returns = long_returns.sort_values(
    ["Date", "Ticker"]
)

long_returns.to_csv(
    PROCESSED_DIR / "monthly_returns_long.csv",
    index=False
)


# =====================================================
# 8. Export Month-End Adjusted Prices (preserve original input)
# =====================================================

monthly_prices.to_csv(
    PROCESSED_DIR / "monthly_adjusted_prices.csv"
)


# =====================================================
# 9. Export Company Information
# =====================================================

company_information = pd.DataFrame({
    "Ticker": TICKERS,
    "Company": [COMPANIES[t] for t in TICKERS],
    "Sector": [SECTORS[t] for t in TICKERS]
})

company_information.to_csv(
    PROCESSED_DIR / "company_information.csv",
    index=False
)


# =====================================================
# 10. Data Collection Summary
# =====================================================

print("\n" + "=" * 55)
print("DATA COLLECTION COMPLETED")
print("=" * 55)

print(f"Companies and benchmark: {len(TICKERS)}")
print(f"Monthly observations: {len(monthly_returns)}")
print(f"Total monthly return records: {len(long_returns)}")

print(f"Start date: {monthly_returns.index.min().date()}")
print(f"End date: {monthly_returns.index.max().date()}")

print("\nFirst five monthly observations:")
print(wide_returns.head())

print("\nDescriptive statistics:")
print(wide_returns.describe())

print("\nFiles created:")

for file in sorted(RAW_DIR.glob("*.csv")):
    print(file.relative_to(PROJECT_ROOT))

for file in sorted(PROCESSED_DIR.glob("*.csv")):
    print(file.relative_to(PROJECT_ROOT))
