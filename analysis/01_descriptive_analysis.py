
"""
Equity Performance & Market Risk Analytics
Author: Vy Vuong
Phase 2: Exploratory Data Analysis
"""

from pathlib import Path

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns


# =====================================================
# 1. Project Configuration
# =====================================================

PROJECT_ROOT = Path(__file__).resolve().parents[1]

DATA_DIR = PROJECT_ROOT / "data" / "processed"
VISUALS_DIR = PROJECT_ROOT / "visuals"

VISUALS_DIR.mkdir(parents=True, exist_ok=True)

COLORS = {
    "MSFT": "#163b65",
    "WMT": "#24785c",
    "JPM": "#5689a6",
    "XOM": "#c58b47",
    "Market": "#94a3b8"
}

sns.set_theme(style="whitegrid")

plt.rcParams.update({
    "figure.dpi": 150,
    "axes.titleweight": "bold",
    "axes.labelcolor": "#475569",
    "text.color": "#10243e",
    "axes.spines.top": False,
    "axes.spines.right": False
})


# =====================================================
# 2. Load Monthly Returns
# =====================================================

returns = pd.read_csv(
    DATA_DIR / "monthly_returns_wide.csv",
    parse_dates=["Date"],
    index_col="Date"
)

returns = returns.sort_index()

print("Dataset dimensions:", returns.shape)

print("\nFirst five observations:")
print(returns.head())

print("\nMissing values:")
print(returns.isna().sum())


# =====================================================
# 3. Validate Dataset
# =====================================================

expected_dates = pd.date_range(
    "2016-01-31",
    "2025-12-31",
    freq="ME"
)

if not returns.index.equals(expected_dates):
    raise ValueError("Unexpected observation dates.")

if set(returns.columns) != set(COLORS):
    raise ValueError("Unexpected securities.")

returns = returns[list(COLORS)]

if not np.isfinite(returns.to_numpy()).all():
    raise ValueError("Missing or invalid returns.")

if (returns <= -1).any().any():
    raise ValueError("Invalid monthly return detected.")

print("\nData validation successful.")


# =====================================================
# 4. Descriptive Statistics
# =====================================================

summary = pd.DataFrame(index=returns.columns)

# Number of monthly observations
summary["Observations"] = returns.count()

# Arithmetic mean
summary["Arithmetic_Mean"] = returns.mean()

# Geometric mean
summary["Geometric_Mean"] = (
    np.exp(np.log1p(returns).mean()) - 1
)

# Sample standard deviation
summary["Monthly_Volatility"] = returns.std(ddof=1)

# Coefficient of variation
summary["Coefficient_of_Variation"] = (
    returns.std(ddof=1) /
    returns.mean().where(returns.mean() > 0)
)

# Minimum and maximum monthly returns
summary["Worst_Month"] = returns.min()
summary["Best_Month"] = returns.max()

# Median monthly return
summary["Median_Return"] = returns.median()

# Percentage of positive months
summary["Positive_Month_Rate"] = (
    returns.gt(0).mean()
)


# =====================================================
# 5. Annualized Performance
# =====================================================

summary["Annualized_Return"] = (
    (1 + summary["Geometric_Mean"]) ** 12 - 1
)

summary["Annualized_Volatility"] = (
    summary["Monthly_Volatility"] * np.sqrt(12)
)


# =====================================================
# 6. Cumulative Growth
# =====================================================

# Assume each security starts with $100.

growth = 100 * (1 + returns).cumprod()

# Include the original $100 investment.
initial_date = returns.index[0] - pd.offsets.MonthEnd(1)

initial_value = pd.DataFrame(
    100.0,
    index=[initial_date],
    columns=returns.columns
)

growth = pd.concat([initial_value, growth])
growth.index.name = "Date"

summary["Cumulative_Return"] = (
    growth.iloc[-1] / 100 - 1
)

summary["Final_Investment_Value"] = growth.iloc[-1]


# =====================================================
# 7. Maximum Drawdown
# =====================================================

running_peak = growth.cummax()

drawdown = growth / running_peak - 1

summary["Maximum_Drawdown"] = drawdown.min()


# =====================================================
# 8. Correlation Matrix
# =====================================================

correlation = returns.corr()


# =====================================================
# 9. Export Analysis Results
# =====================================================

summary.index.name = "Ticker"

summary.to_csv(
    DATA_DIR / "descriptive_statistics.csv"
)

correlation.to_csv(
    DATA_DIR / "correlation_matrix.csv"
)

growth.to_csv(
    DATA_DIR / "cumulative_growth.csv"
)

drawdown.to_csv(
    DATA_DIR / "drawdown_analysis.csv"
)

# Convert percentage metrics for terminal display.
display_summary = summary.copy()

percentage_columns = [
    "Arithmetic_Mean",
    "Geometric_Mean",
    "Monthly_Volatility",
    "Worst_Month",
    "Best_Month",
    "Median_Return",
    "Positive_Month_Rate",
    "Annualized_Return",
    "Annualized_Volatility",
    "Cumulative_Return",
    "Maximum_Drawdown"
]

for column in percentage_columns:
    display_summary[column] = (
        display_summary[column]
        .map(lambda value: f"{value:.2%}")
    )

display_summary["Coefficient_of_Variation"] = (
    display_summary["Coefficient_of_Variation"]
    .round(3)
)

display_summary["Final_Investment_Value"] = (
    display_summary["Final_Investment_Value"]
    .map(lambda value: f"${value:,.2f}")
)

print("\nDESCRIPTIVE STATISTICS")
print(display_summary.T.to_string())

print("\nCORRELATION MATRIX")
print(correlation.round(3))


# =====================================================
# 10. Visualization: Cumulative Investment Growth
# =====================================================

fig, ax = plt.subplots(figsize=(12, 6))

for ticker in growth.columns:

    ax.plot(
        growth.index,
        growth[ticker],
        label=ticker,
        color=COLORS[ticker],
        linewidth=2.2,
        linestyle="--" if ticker == "Market" else "-"
    )

ax.set_title(
    "Growth of a $100 Investment",
    fontsize=17,
    loc="left",
    pad=18
)

ax.set_xlabel("Year")
ax.set_ylabel("Investment Value ($)")
ax.legend(frameon=False, ncol=5)

fig.tight_layout()

fig.savefig(
    VISUALS_DIR / "01_cumulative_growth.png",
    dpi=300,
    bbox_inches="tight"
)

plt.close(fig)


# =====================================================
# 11. Visualization: Risk vs. Return
# =====================================================

fig, ax = plt.subplots(figsize=(10, 6))

for ticker in summary.index:

    risk = summary.loc[
        ticker, "Annualized_Volatility"
    ] * 100

    annual_return = summary.loc[
        ticker, "Annualized_Return"
    ] * 100

    ax.scatter(
        risk,
        annual_return,
        color=COLORS[ticker],
        s=150,
        edgecolor="white",
        linewidth=1.5
    )

    ax.annotate(
        ticker,
        (risk, annual_return),
        xytext=(8, 8),
        textcoords="offset points",
        fontweight="bold"
    )

ax.set_title(
    "Annualized Risk vs. Return",
    fontsize=17,
    loc="left",
    pad=18
)

ax.set_xlabel("Annualized Volatility (%)")
ax.set_ylabel("Annualized Return (%)")
ax.margins(0.15)

fig.tight_layout()

fig.savefig(
    VISUALS_DIR / "02_risk_return.png",
    dpi=300,
    bbox_inches="tight"
)

plt.close(fig)


# =====================================================
# 12. Visualization: Correlation Heatmap
# =====================================================

fig, ax = plt.subplots(figsize=(8, 6))

sns.heatmap(
    correlation,
    annot=True,
    fmt=".2f",
    cmap="vlag",
    center=0,
    vmin=-1,
    vmax=1,
    square=True,
    linewidths=0.5,
    ax=ax
)

ax.set_title(
    "Monthly Return Correlation",
    fontsize=17,
    loc="left",
    pad=18
)

fig.tight_layout()

fig.savefig(
    VISUALS_DIR / "03_correlation_heatmap.png",
    dpi=300,
    bbox_inches="tight"
)

plt.close(fig)


# =====================================================
# 13. Visualization: Maximum Drawdown
# =====================================================

fig, ax = plt.subplots(figsize=(12, 6))

for ticker in drawdown.columns:

    ax.plot(
        drawdown.index,
        drawdown[ticker] * 100,
        label=ticker,
        color=COLORS[ticker],
        linewidth=1.8
    )

ax.axhline(
    0,
    color="#64748b",
    linewidth=1
)

ax.set_title(
    "Historical Investment Drawdowns",
    fontsize=17,
    loc="left",
    pad=18
)

ax.set_xlabel("Year")
ax.set_ylabel("Decline from Previous Peak (%)")
ax.legend(frameon=False, ncol=5)

fig.tight_layout()

fig.savefig(
    VISUALS_DIR / "04_drawdown_analysis.png",
    dpi=300,
    bbox_inches="tight"
)

plt.close(fig)


# =====================================================
# 14. Completion Summary
# =====================================================

print("\n" + "=" * 60)
print("DESCRIPTIVE ANALYSIS COMPLETED")
print("=" * 60)

print("\nAnalysis files:")

for filename in [
    "descriptive_statistics.csv",
    "correlation_matrix.csv",
    "cumulative_growth.csv",
    "drawdown_analysis.csv"
]:
    print(DATA_DIR / filename)

print("\nVisualizations:")

for file in sorted(VISUALS_DIR.glob("*.png")):
    print(file.name)
