
"""
Equity Performance & Market Risk Analytics
Author: Vy Vuong
Phase 6A: Risk-Free Rate Data Integration
"""

from pathlib import Path
import pandas as pd
import numpy as np


# =====================================================
# 1. Project Configuration
# =====================================================

PROJECT_ROOT = Path(__file__).resolve().parents[1]

RAW_DIR = PROJECT_ROOT / "data" / "raw"
DATA_DIR = PROJECT_ROOT / "data" / "processed"

RAW_DIR.mkdir(parents=True, exist_ok=True)
DATA_DIR.mkdir(parents=True, exist_ok=True)

INPUT_PATH = RAW_DIR / "monthly_risk_free_rates.csv"

TICKERS = ["MSFT", "WMT", "JPM", "XOM", "Market"]

EXPECTED_DATES = pd.date_range(
    "2016-01-31",
    "2025-12-31",
    freq="ME"
)


# =====================================================
# 2. Load Independently Authorized Monthly Risk-Free Returns
# =====================================================

# Supply a local CSV with Date (month end) and Risk_Free_Rate
# (decimal monthly return, not a percentage or annualized yield).
# No third-party data is included or downloaded by this public version.
if not INPUT_PATH.is_file():
    raise FileNotFoundError(
        "Provide an appropriately authorized monthly risk-free rate CSV at "
        f"{INPUT_PATH}. No data is bundled or downloaded."
    )

risk_free = pd.read_csv(INPUT_PATH, parse_dates=["Date"], index_col="Date")
risk_free = risk_free[["Risk_Free_Rate"]].sort_index()
risk_free["Risk_Free_Rate"] = pd.to_numeric(
    risk_free["Risk_Free_Rate"], errors="raise"
)
risk_free = risk_free.loc["2016-01-01":"2025-12-31"]


# =====================================================
# 5. Validate Risk-Free Data
# =====================================================

if not risk_free.index.equals(EXPECTED_DATES):
    raise ValueError("Unexpected risk-free rate dates.")

if not np.isfinite(risk_free.to_numpy()).all():
    raise ValueError("Missing or invalid risk-free rates.")

if risk_free["Risk_Free_Rate"].abs().gt(0.10).any():
    raise ValueError("Suspicious monthly risk-free rate.")

print("\nRisk-free data validation successful.")
print("Monthly observations:", len(risk_free))


# =====================================================
# 6. Load Existing Monthly Stock Returns
# =====================================================

returns = pd.read_csv(
    DATA_DIR / "monthly_returns_wide.csv",
    parse_dates=["Date"],
    index_col="Date"
).sort_index()

if not returns.index.equals(EXPECTED_DATES):
    raise ValueError("Unexpected stock return dates.")

if not set(TICKERS).issubset(returns.columns):
    raise ValueError("Missing stock return columns.")

returns = returns[TICKERS]

if not np.isfinite(returns.to_numpy()).all():
    raise ValueError("Missing or invalid stock returns.")


# =====================================================
# 7. Merge Stock Returns and Risk-Free Rates
# =====================================================

combined = returns.join(
    risk_free,
    how="left",
    validate="one_to_one"
)

if combined.shape != (120, 6):
    raise ValueError("Unexpected merged dataset dimensions.")

if combined.isna().any().any():
    raise ValueError("Missing values after data integration.")

combined.index.name = "Date"


# =====================================================
# 8. Calculate Excess Returns
# =====================================================

for ticker in TICKERS:

    combined[f"{ticker}_Excess"] = (
        combined[ticker] - combined["Risk_Free_Rate"]
    )


# =====================================================
# 9. Export Processed Datasets
# =====================================================

risk_free.to_csv(
    DATA_DIR / "risk_free_rates.csv"
)

combined.to_csv(
    DATA_DIR / "monthly_returns_with_rf.csv"
)


# =====================================================
# 10. Completion Summary
# =====================================================

print("\n" + "=" * 60)
print("RISK-FREE RATE INTEGRATION COMPLETED")
print("=" * 60)

print("\nDataset dimensions:", combined.shape)

print("\nMissing values:")
print(combined.isna().sum())

print("\nRisk-free rate summary:")
print(risk_free.describe())

print("\nFirst five observations:")
print(combined.head().to_string())

print("\nFiles created:")
print("data/processed/risk_free_rates.csv")
print("data/processed/monthly_returns_with_rf.csv")
