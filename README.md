# Equity Performance & Market Risk Analytics

An end-to-end financial analytics project combining data engineering, advanced SQL, statistical modeling, financial econometrics, and business intelligence to evaluate historical equity performance and market risk.

**Python · SQL · R · SQLite · Tableau · Econometrics**

## Project Highlights

| Metric | Scope |
|---|---|
| Research period | January 2016 – December 2025 |
| Securities | 4 equities and 1 market benchmark |
| Monthly observations | 600 |
| SQL analytical views | 6 |
| Rolling regression window | 36 months |
| Tableau dashboard | 4 visualizations and 4 dynamic KPIs |

Developed a modular analytical pipeline that transforms historical financial data into structured datasets, evaluates investment performance, estimates market sensitivity, and communicates financial risk through statistical visualizations and an interactive executive dashboard.

## 1. Business Objectives

The project addresses four primary financial research questions:

- **Performance:** How do individual equities perform relative to the market benchmark?
- **Risk:** How do volatility, downside exposure, and risk-adjusted performance differ across securities?
- **Market sensitivity:** Are individual equity betas statistically different from the market beta of one?
- **Economic conditions:** Does market exposure change across different economic periods?

### Research Scope

| Ticker | Company | Sector |
|---|---|---|
| MSFT | Microsoft | Technology |
| WMT | Walmart | Consumer Staples |
| JPM | JPMorgan Chase | Financial Services |
| XOM | ExxonMobil | Energy |
| SPY | SPDR S&P 500 ETF | Market Benchmark |

## 2. Project Architecture

```mermaid
flowchart TD
    A[Historical Adjusted Prices] --> B[Python ETL and Validation]
    B --> C[Monthly Return Datasets]
    C --> D[SQLite Database]
    D --> E[Advanced SQL Analytics]
    C --> F[Exploratory Data Analysis]
    C --> G[OLS Regression]
    G --> H[Regression Diagnostics]
    C --> I[Risk-Free Rate Integration]
    M[Monthly Risk-Free Rates] --> I
    I --> J[CAPM and Advanced Risk Analytics]
    E --> K[Tableau Executive Dashboard]
    F --> K
    H --> L[Research Reports]
    J --> L
    K --> L
```

The modular architecture separates data preparation, database management, statistical modeling, and visualization, supporting reproducibility and maintainability.

## 3. Technical Stack

| Technology | Application |
|---|---|
| Python - Pandas, NumPy | ETL, validation, time-series processing, financial calculations |
| Matplotlib, Seaborn | Exploratory and statistical visualization |
| SQL, SQLite | Relational database design, analytical queries, window functions |
| R - lmtest, sandwich | Econometric modeling, diagnostic tests, robust inference |
| Tableau | Executive dashboard, calculated fields, KPIs, interactive visualizations |
| Git, GitHub | Version control, documentation, data governance |

## 4. Data Engineering & SQL Analytics

### Data Processing

The Python pipeline ingests historical adjusted closing prices and monthly risk-free returns from authorized local files.

Processing includes:

- Missing-value, duplicate, and data integrity validation.
- Daily-to-monthly time-series resampling.
- Monthly return calculation and wide-to-long transformation.
- Company, sector, and economic period classification.
- Monthly risk-free rate alignment and excess return calculation.

### Relational Database

The SQLite database separates security information from monthly financial observations.

| Table | Description |
|---|---|
| `companies` | Security identifiers, company names, and sector classifications |
| `monthly_returns` | Monthly observations, ticker symbols, returns, and economic periods |

Primary keys, foreign keys, integrity constraints, and indexes support consistent and structured data management.

### SQL Analytical Views

| View | Business Application |
|---|---|
| `vw_performance_summary` | Summarize historical monthly performance |
| `vw_market_comparison` | Compare equity returns against the benchmark |
| `vw_outperformance_summary` | Measure market outperformance frequency |
| `vw_yearly_ranking` | Rank equities by calendar-year arithmetic mean monthly returns |
| `vw_period_performance` | Compare performance across economic periods |
| `vw_rolling_performance` | Calculate rolling 12-month average monthly returns |

**SQL techniques:** CTEs, joins, conditional aggregation, CASE expressions, window functions, ranking functions, and rolling calculations.

## 5. Financial & Statistical Methodology

### Exploratory Financial Analysis

Historical performance is evaluated using arithmetic and geometric returns, annualized volatility, cumulative investment growth, maximum drawdown, positive-month frequency, and correlation analysis.

Selected financial formulas:

**Monthly return**

$$
R_t = \frac{P_t}{P_{t-1}} - 1
$$

where $P_t$ represents the month-end adjusted closing price.

**Compound annualized return**

$$
R_{\text{annual}} =
\left[\prod_{t=1}^{n}(1+R_t)\right]^{12/n}-1
$$

**Annualized volatility**

$$
\sigma_{\text{annual}}=\sigma_{\text{monthly}}\sqrt{12}
$$

**Maximum drawdown**

$$
MDD=\min_t\left(\frac{V_t}{\max_{j\leq t}V_j}-1\right)
$$

These measures distinguish compound investment performance from volatility and historical downside exposure.

### Market Regression

Ordinary Least Squares (OLS) models estimate individual equity sensitivity to market movements.

$$
R_{i,t}=\alpha_i+\beta_iR_{m,t}+\varepsilon_{i,t}
$$

The primary hypothesis evaluates whether market beta differs from one:

$$
H_0:\beta_i=1,\qquad H_1:\beta_i\neq1
$$

Regression analysis includes coefficient estimation, confidence intervals, two-sided hypothesis testing, statistical significance assessment, and model goodness of fit.

### Regression Diagnostics & Robust Inference

| Diagnostic | Purpose |
|---|---|
| Breusch–Pagan | Detect heteroskedasticity |
| Breusch–Godfrey | Detect serial correlation |
| Shapiro–Wilk | Assess residual normality |
| Residual plots | Examine model behavior |
| Cook's Distance | Identify potentially influential observations |

Statistical inference is compared across conventional OLS, HC3 robust standard errors, and Newey–West HAC standard errors with four monthly lags and a twelve-lag sensitivity analysis.

Potentially influential observations are flagged and retained rather than automatically removed.

### Capital Asset Pricing Model (CAPM)

Risk-free returns are integrated to estimate the relationship between individual security and market excess returns.

$$
R_{i,t}-R_{f,t}
=\alpha_i+\beta_i(R_{m,t}-R_{f,t})+\varepsilon_{i,t}
$$

The model estimates risk-adjusted alpha and market beta, with HAC-adjusted confidence intervals and hypothesis tests.

### Risk-Adjusted Performance

Let $ER_t=R_t-R_{f,t}$ represent monthly excess returns.

**Annualized Sharpe ratio**

$$
Sharpe=\frac{\overline{ER}}{s(ER)}\sqrt{12}
$$

**Annualized Sortino ratio**

$$
Sortino=
\frac{\overline{ER}}
{\sqrt{\frac{1}{n}\sum_{t=1}^{n}\min(ER_t,0)^2}}
\sqrt{12}
$$

The Sharpe ratio measures excess return relative to overall excess return volatility, while the Sortino ratio focuses on downside deviation.

### Advanced Risk Modeling

The analysis extends traditional regression through:

- **Risk decomposition:** Separates systematic market-related variance from residual variance.
- **Rolling beta:** Uses a 36-month moving regression window to estimate time-varying market exposure.
- **Interaction regression:** Estimates different market sensitivities across the 2016–2019, 2020–2021, and 2022–2025 economic periods.
- **Joint Wald tests:** Evaluates whether market beta coefficients differ significantly across periods.

Calendar-based economic comparisons identify statistical associations rather than causal relationships.

## 6. Tableau Executive Dashboard

Developed an interactive executive dashboard to translate financial and statistical analysis into accessible business intelligence.

| Visualization | Analytical Purpose |
|---|---|
| Cumulative Investment Growth | Compare historical growth of a hypothetical $100 investment |
| Risk vs. Return | Evaluate annualized performance relative to volatility |
| Annualized Returns | Rank securities by compound annualized return |
| Market Outperformance | Compare the frequency of monthly benchmark outperformance |

The dashboard includes four dynamic KPI cards, benchmark reference lines, calculated fields, interactive tooltips, and a structured executive layout.

The completed Tableau workbook is retained locally because it contains financial data and derived analytical outputs.

## 7. Source Code Guide

| File | Implementation |
|---|---|
| [`python/data_collection.py`](python/data_collection.py) | Ingests local historical prices, validates observations, and generates monthly financial datasets. |
| [`python/build_database.py`](python/build_database.py) | Builds the SQLite database, validates relational integrity, and exports SQL analytical results. |
| [`python/risk_free_collection.py`](python/risk_free_collection.py) | Aligns monthly risk-free returns and calculates security and market excess returns. |
| [`analysis/01_descriptive_analysis.py`](analysis/01_descriptive_analysis.py) | Calculates descriptive statistics, investment growth, drawdown, volatility, and correlations. |
| [`analysis/02_regression_analysis.R`](analysis/02_regression_analysis.R) | Estimates OLS market models, beta coefficients, confidence intervals, and hypothesis tests. |
| [`analysis/03_regression_diagnostics.R`](analysis/03_regression_diagnostics.R) | Performs diagnostic tests, influence analysis, and robust covariance estimation. |
| [`analysis/04_advanced_financial_analysis.R`](analysis/04_advanced_financial_analysis.R) | Implements CAPM, Sharpe and Sortino ratios, risk decomposition, rolling beta, and interaction regression. |
| [`sql/01_market_analysis.sql`](sql/01_market_analysis.sql) | Defines relational tables, integrity constraints, indexes, and six analytical views. |
| [`requirements.txt`](requirements.txt) | Defines Python environment dependencies. |
| [`.gitignore`](.gitignore) | Excludes financial datasets, private outputs, and temporary development files. |

## 8. Repository Structure

```text
equity-market-risk-analytics/
├── python/
│   ├── data_collection.py
│   ├── build_database.py
│   └── risk_free_collection.py
├── analysis/
│   ├── 01_descriptive_analysis.py
│   ├── 02_regression_analysis.R
│   ├── 03_regression_diagnostics.R
│   └── 04_advanced_financial_analysis.R
├── sql/
│   └── 01_market_analysis.sql
├── requirements.txt
├── .gitignore
└── README.md
```

## 9. Reproducibility

### Environment Setup

Requires Python 3 with pandas 2.2 or newer, R, SQLite, and Tableau Desktop for dashboard reconstruction.

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
mkdir -p data/raw reports visuals dashboard
```

Install the required R packages in an R session:

```r
install.packages(c("lmtest", "sandwich"))
```

### Required Local Inputs

Users must independently obtain financial data with appropriate access and usage rights.

| Input File | Required Columns | Format |
|---|---|---|
| `data/raw/daily_adjusted_prices.csv` | Date, MSFT, WMT, JPM, XOM, SPY | Daily adjusted closes, Dec 2015–Dec 2025 |
| `data/raw/monthly_risk_free_rates.csv` | Date, Risk_Free_Rate | Month-end dates, Jan 2016–Dec 2025; decimal monthly returns |

### Execute the Analytical Pipeline

Run the following commands from the repository root after preparing authorized local inputs:

```bash
python python/data_collection.py
python python/build_database.py
python analysis/01_descriptive_analysis.py
Rscript analysis/02_regression_analysis.R
Rscript analysis/03_regression_diagnostics.R
python python/risk_free_collection.py
Rscript analysis/04_advanced_financial_analysis.R
```

The SQL schema and views are executed through `build_database.py`.

The Tableau dashboard can be reconstructed locally using the generated descriptive statistics, cumulative investment growth, and market outperformance datasets.

## 10. Research Limitations

- Historical performance does not guarantee future outcomes.
- The limited security selection may introduce selection and survivorship bias.
- Monthly observations may not capture intramonth volatility and drawdowns.
- SPY serves as a proxy for the broader market portfolio.
- Single-factor models may omit relevant financial risk factors.
- Annualized risk measures rely on scaling assumptions.
- Multiple statistical tests require cautious interpretation.
- Economic period comparisons do not establish causality.
- Transaction costs and taxes are excluded.

## 11. Data Sources & Governance

The original private research utilized two financial data sources:

| Source | Information Used |
|---|---|
| [Yahoo Finance](https://finance.yahoo.com/) | Historical adjusted closing prices |
| [Kenneth R. French Data Library](https://mba.tuck.dartmouth.edu/pages/faculty/ken.french/data_library.html) | Monthly RF column from the Fama/French 3 Factors dataset |

This public repository preserves the analytical methodology but replaces the original provider-specific download routines with local-file ingestion. The analytical scripts do not automatically access either provider.

The following directories are intentionally excluded from version control:

```text
data/
reports/
visuals/
dashboard/
```

No original financial datasets, processed financial observations, databases, generated financial results, research reports, or Tableau workbooks are distributed through this repository.

Users must comply with applicable data provider terms and obtain any required permissions before accessing, using, or distributing third-party financial information.

This project is intended for educational and analytical demonstration purposes, not investment recommendations.

## Author

**Vy Vuong**

Graduate Student — Business Analytics  
Seattle University

[Portfolio](https://vlqv9210.github.io/vyvuong2_portfolio/) | [LinkedIn](https://www.linkedin.com/in/vy-vuong-b29a17287/) | [GitHub](https://github.com/vlqv9210)
