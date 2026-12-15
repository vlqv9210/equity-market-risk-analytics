# Equity Performance & Market Risk Analytics

An end-to-end financial analytics project integrating automated data ingestion, relational database management, statistical modeling, econometric analysis, and business intelligence.

**Python | SQL | R | Tableau | SQLite | Financial Analytics**

## 1. Project Overview

This project investigates historical equity performance, risk-adjusted returns, and market sensitivity across four publicly traded companies representing different industries.

The project combines data engineering, exploratory data analysis, advanced SQL, econometric modeling, and interactive visualization to develop a comprehensive framework for evaluating financial performance and market risk.

### Research Scope

- **Analysis period:** January 2016 – December 2025
- **Frequency:** Monthly returns
- **Study duration:** 10 years
- **Observations per security:** 120
- **Market benchmark:** SPDR S&P 500 ETF (SPY)

### Selected Securities

| Ticker | Company | Sector |
|---|---|---|
| MSFT | Microsoft | Technology |
| WMT | Walmart | Consumer Staples |
| JPM | JPMorgan Chase | Financial Services |
| XOM | ExxonMobil | Energy |
| SPY | SPDR S&P 500 ETF | Market Benchmark |

## 2. Business Objectives

The project addresses the following research questions:

- How does historical investment performance differ across industries?
- How do individual securities compare with the market benchmark?
- Does higher historical volatility correspond to higher returns?
- Which securities demonstrate stronger risk-adjusted performance?
- Are individual equity betas statistically different from the market beta of one?
- Does market sensitivity change across economic periods?
- How much return variability is explained by systematic market risk?

## 3. Technical Stack

| Technology | Application |
|---|---|
| Python | Local data ingestion, ETL, validation and exploratory analysis |
| Pandas | Data cleaning, transformation and aggregation |
| NumPy | Numerical and financial calculations |
| Matplotlib | Statistical and financial visualization |
| Seaborn | Exploratory visualization |
| SQL | Data querying, aggregation and performance analysis |
| SQLite | Relational database management |
| R | Regression modeling and econometric analysis |
| lmtest | Statistical diagnostic testing |
| sandwich | Heteroskedasticity-consistent and HAC covariance estimation |
| Tableau | Interactive executive dashboard |
| Git and GitHub | Version control and project documentation |

## 4. Project Architecture

```text
Historical Financial Data
          |
          v
Python Local Data Ingestion & ETL
          |
          v
Data Cleaning & Validation
          |
          +------------------------+
          |                        |
          v                        v
    SQLite Database          Exploratory Analysis
          |                        |
          v                        |
    Advanced SQL                   |
          |                        |
          +------------+-----------+
                       |
                       v
             R Statistical Modeling
                       |
                       v
             Advanced Risk Analytics
                       |
                       v
              Tableau Dashboard
                       |
                       v
             Research Documentation
```

## 5. Data Engineering

The data processing pipeline was developed to automate the preparation of historical financial information for statistical analysis.

### Data Processing Workflow

- Historical adjusted price ingestion from authorized local files
- Monthly time-series resampling
- Monthly return calculation
- Wide-to-long data transformation
- Security and industry classification
- Economic period classification
- Missing-value and duplicate validation
- Risk-free rate integration
- Structured analytical dataset generation

Adjusted closing prices are used to account for corporate actions reflected in the provider's adjustment methodology.

Monthly returns are calculated as:

```text
Monthly Return = (Current Adjusted Price / Previous Adjusted Price) - 1
```

## 6. Relational Database & SQL Analysis

A SQLite relational database was developed to support structured financial analysis.

The database separates company information from monthly return observations and uses primary and foreign keys to maintain relational integrity.

### SQL Techniques

- INNER JOIN
- Common Table Expressions (CTEs)
- GROUP BY
- Conditional aggregation
- CASE expressions
- Window functions
- Ranking functions
- Rolling averages
- Database views

### Analytical Queries

1. Security performance summaries
2. Monthly market benchmark comparisons
3. Market outperformance frequency
4. Annual security rankings
5. Economic period performance
6. Rolling 12-month average returns

## 7. Exploratory Data Analysis

The exploratory analysis evaluates historical return distributions, investment growth, volatility, and relationships between securities.

### Financial Performance Metrics

- Arithmetic mean return
- Geometric mean return
- Annualized compound return
- Annualized volatility
- Coefficient of variation
- Cumulative return
- Maximum drawdown
- Positive-month frequency
- Correlation coefficients
- Hypothetical investment growth

The analysis distinguishes compound investment performance from arithmetic average returns.

## 8. Regression & Econometric Analysis

Ordinary Least Squares (OLS) regression models were developed to estimate the relationship between individual security returns and market returns.

### Market Model

```text
R(i,t) = alpha(i) + beta(i) × R(m,t) + error(i,t)
```

Where:

- R(i,t) represents the return of security i in month t.
- R(m,t) represents the market return.
- Alpha represents the regression intercept.
- Beta measures sensitivity to market movements.
- Error represents unexplained return variation.

### Hypothesis Testing

The primary market sensitivity hypothesis evaluates whether an individual security's beta differs from one.

```text
H0: Beta = 1
H1: Beta ≠ 1
```

The analysis incorporates:

- Two-sided hypothesis testing
- Regression coefficient interpretation
- Standard error estimation
- Confidence intervals
- Statistical significance assessment
- R-squared and adjusted R-squared

## 9. Regression Diagnostics & Robust Inference

Regression assumptions were evaluated using graphical diagnostics and formal statistical tests.

| Diagnostic Method | Purpose |
|---|---|
| Breusch–Pagan Test | Evaluate heteroskedasticity |
| Breusch–Godfrey Test | Evaluate serial correlation |
| Shapiro–Wilk Test | Assess residual normality |
| Residual Plots | Identify potential model misspecification |
| Standardized Residuals | Examine unusual observations |
| Studentized Residuals | Evaluate potential outliers |
| Cook's Distance | Identify potentially influential observations |

### Robust Standard Errors

Alternative covariance estimators were applied to assess the sensitivity of statistical inference:

- Conventional OLS standard errors
- HC3 robust standard errors
- Newey–West HAC standard errors (4 monthly lags; 12-lag sensitivity analysis)

The analysis compares inference across different covariance specifications rather than relying exclusively on conventional OLS standard errors.

Potentially influential observations are flagged and retained rather than automatically removed.

## 10. Advanced Financial Risk Analytics

The project extends traditional return analysis through risk-adjusted performance measurement and financial econometrics.

### Capital Asset Pricing Model (CAPM)

```text
R(i,t) - R(f,t) =
alpha(i) + beta(i) × [R(m,t) - R(f,t)] + error(i,t)
```

Risk-free rates are incorporated to calculate security and market excess returns.

CAPM analysis includes:

- Alpha estimation
- Market beta estimation
- HAC-adjusted standard errors
- Confidence intervals
- Statistical significance testing

### Risk-Adjusted Performance

**Sharpe Ratio**

Measures average excess return relative to the volatility of excess returns.

**Sortino Ratio**

Measures average excess return relative to downside deviation.

### Risk Decomposition

The single-factor market model decomposes historical return variance into:

- Systematic market-related variance
- Residual variance

Residual variance may reflect company-specific influences, omitted risk factors, and other unexplained movements.

### Rolling Beta

A 36-month rolling regression framework evaluates changes in estimated market sensitivity throughout the research period.

### Economic Period Analysis

The study separates observations into three economic periods:

| Period | Timeframe |
|---|---|
| Pre-pandemic | 2016–2019 |
| Pandemic-era | 2020–2021 |
| Post-pandemic study period | 2022–2025 |

Interaction regression models and joint Wald tests evaluate whether estimated market sensitivities differ across these periods.

These calendar-based classifications support comparative analysis but do not establish causal relationships.

## 11. Tableau Executive Dashboard

An interactive Tableau dashboard was developed to communicate historical financial performance and market risk.

### Dashboard Components

**Executive KPI Cards**

- Securities analyzed
- Months analyzed
- Highest annualized return
- Highest ending investment value

**Interactive Visualizations**

- Cumulative investment growth
- Annualized risk versus return
- Annualized return comparison
- Monthly market outperformance rate

The dashboard incorporates benchmark reference lines, dynamic calculated fields, comparative charts, and interactive tooltips.

The Tableau workbook is maintained locally because it contains financial data and derived analytical outputs.

## 12. Source Code Documentation

The project follows a modular architecture that separates data engineering, database management, exploratory analysis, econometric modeling, and advanced financial risk analysis. Each script has a specific responsibility within the analytical pipeline.

### 1. Data Engineering

#### `python/data_collection.py`

Serves as the foundation of the analytical pipeline by transforming authorized local historical financial data into structured datasets.

**Key functionalities:**

- Historical adjusted price ingestion.
- Missing-value, duplicate, and data integrity validation.
- Daily-to-monthly time-series resampling.
- Monthly return calculation.
- Wide-to-long data transformation.
- Company, sector, and economic period classification.

**Technical concepts:** ETL, data cleaning, feature engineering, Pandas, NumPy, and time-series processing.

#### `python/build_database.py`

Creates and populates a SQLite relational database using processed financial datasets.

**Key functionalities:**

- Relational database initialization.
- Company and monthly return table population.
- Primary and foreign key enforcement.
- Transactional data loading.
- Database integrity and record-count validation.
- SQL analytical result extraction.

**Technical concepts:** Relational database design, Python-SQL integration, transactions, and data integrity.

#### `python/risk_free_collection.py`

Integrates authorized monthly risk-free rates with historical security and market returns to support advanced financial modeling.

**Key functionalities:**

- Risk-free rate validation.
- Monthly time-series alignment.
- One-to-one dataset merging.
- Security and market excess return calculation.
- Preparation of CAPM input datasets.

**Technical concepts:** Multi-source data integration, financial mathematics, time-series alignment, and feature engineering.

### 2. Exploratory Data Analysis

#### `analysis/01_descriptive_analysis.py`

Evaluates the historical performance and statistical characteristics of individual securities and the market benchmark.

**Key functionalities:**

- Arithmetic and geometric mean returns.
- Annualized compound returns and volatility.
- Coefficient of variation.
- Cumulative investment growth.
- Maximum drawdown analysis.
- Correlation analysis.
- Statistical and financial visualizations.

**Technical concepts:** Descriptive statistics, exploratory data analysis, financial performance measurement, Matplotlib, and Seaborn.

### 3. Statistical Modeling and Econometrics

#### `analysis/02_regression_analysis.R`

Implements Ordinary Least Squares (OLS) regression to estimate the relationship between individual equity returns and market returns.

**Key functionalities:**

- Individual market regression models.
- Market beta estimation.
- Two-sided hypothesis testing against a benchmark beta of one.
- Standard error and confidence interval calculation.
- Statistical significance assessment.
- Model goodness-of-fit evaluation.

**Technical concepts:** Linear regression, econometrics, hypothesis testing, statistical inference, and coefficient interpretation.

#### `analysis/03_regression_diagnostics.R`

Evaluates regression assumptions and examines the reliability of statistical inference under alternative covariance estimators.

**Key functionalities:**

- Breusch–Pagan test for heteroskedasticity.
- Breusch–Godfrey test for serial correlation.
- Shapiro–Wilk test for residual normality.
- Standardized and studentized residual analysis.
- Cook's Distance for influential observations.
- HC3 heteroskedasticity-consistent standard errors.
- Newey–West HAC standard errors with 4- and 12-month lags.
- Comparison of conventional and robust statistical inference.

**Technical concepts:** Regression diagnostics, robust covariance estimation, model evaluation, residual analysis, and sensitivity analysis.

#### `analysis/04_advanced_financial_analysis.R`

Extends the traditional market regression framework through advanced financial risk measurement and econometric modeling.

**Key functionalities:**

- Capital Asset Pricing Model (CAPM).
- Alpha and beta estimation.
- Sharpe and Sortino ratios.
- Annualized downside deviation.
- Systematic and residual risk decomposition.
- 36-month rolling beta estimation.
- Economic period interaction regression.
- Joint Wald hypothesis testing.
- HAC-adjusted confidence intervals and statistical inference.

**Technical concepts:** Financial econometrics, risk-adjusted performance, variance decomposition, rolling-window regression, interaction models, and time-series inference.

### 4. SQL and Relational Analytics

#### `sql/01_market_analysis.sql`

Defines the relational database structure and six analytical views supporting financial performance and market risk analysis.

| Analytical View | Purpose |
|---|---|
| `vw_performance_summary` | Summarizes historical monthly performance by security. |
| `vw_market_comparison` | Compares individual security returns against the market benchmark. |
| `vw_outperformance_summary` | Measures market outperformance frequency and average return differences. |
| `vw_yearly_ranking` | Ranks equities within each calendar year based on their arithmetic mean monthly returns.|
| `vw_period_performance` | Compares performance across predefined economic periods. |
| `vw_rolling_performance` | Calculates rolling 12-month average monthly returns. |

**Technical concepts:** Common Table Expressions (CTEs), joins, conditional aggregation, window functions, ranking functions, database views, indexing, and relational integrity.

### 5. Project Configuration and Documentation

| File | Purpose |
|---|---|
| `requirements.txt` | Specifies Python dependencies supporting the analytical environment. |
| `.gitignore` | Excludes financial datasets, databases, reports, visualizations, Tableau workbooks, and temporary files from normal Git tracking. |
| `README.md` | Documents project objectives, methodology, architecture, implementation, reproduction instructions, and data governance. |

### 6. Analytical Workflow

```mermaid
flowchart TD
    A[Authorized Local Financial Data] --> B[Python Data Ingestion and Validation]
    B --> C[Processed Financial Datasets]
    C --> D[SQLite Database]
    D --> E[Advanced SQL Analytics]
    C --> F[Exploratory Data Analysis]
    C --> G[OLS Regression]
    G --> H[Regression Diagnostics]
    C --> I[Risk-Free Rate Integration]
    I --> J[Advanced Financial Analytics]
    E --> K[Local Tableau Dashboard]
    F --> K
    H --> L[Research Reports]
    J --> L
    K --> L
```

The modular architecture separates data preparation from analytical implementation, supporting maintainability, reproducibility, and structured financial research.

All third-party financial inputs, generated analytical results, databases, Tableau workbooks, and research reports are intentionally excluded from the public repository.

## 13. Repository Structure

```text
equity-market-risk-analytics/
|
|-- analysis/
|   |-- 01_descriptive_analysis.py
|   |-- 02_regression_analysis.R
|   |-- 03_regression_diagnostics.R
|   |-- 04_advanced_financial_analysis.R
|
|-- python/
|   |-- data_collection.py
|   |-- build_database.py
|   |-- risk_free_collection.py
|
|-- sql/
|   |-- 01_market_analysis.sql
|
|-- .gitignore
|-- requirements.txt
|-- README.md
```

### Local-Only Components

The following directories are intentionally excluded from the public repository:

```text
data/
dashboard/
reports/
visuals/
```

These directories contain downloaded financial datasets, processed records, database files, analytical results, generated visualizations, Tableau workbooks, and research reports.

## 14. Reproducibility

The analytical pipeline is organized into modular scripts to support reproducible research.

### Environment

- Python 3 with pandas 2.2 or newer
- R
- SQLite
- Tableau Desktop
- Python dependencies listed in requirements.txt
- R packages including lmtest and sandwich

### Required local inputs

Only use data for which you have appropriate access and usage rights. The public code makes no network requests and includes no financial observations or example results.

| Local path | Required columns | Input convention |
|---|---|---|
| `data/raw/daily_adjusted_prices.csv` | `Date,MSFT,WMT,JPM,XOM,SPY` | Daily adjusted closes covering Dec 2015–Dec 2025; positive prices, one row per trading date |
| `data/raw/monthly_risk_free_rates.csv` | `Date,Risk_Free_Rate` | Month-end dates Jan 2016–Dec 2025; decimal monthly returns, not annualized yields |

### Analytical Execution Order

From the repository root, create an environment and prepare the ignored input and output folders:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
mkdir -p data/raw reports visuals dashboard
```

Install R and its required packages (in an R session):

```r
install.packages(c("lmtest", "sandwich"))
```

After independently obtaining authorized data in the specified formats, run:

```bash
python python/data_collection.py
python python/build_database.py
python analysis/01_descriptive_analysis.py
Rscript analysis/02_regression_analysis.R
Rscript analysis/03_regression_diagnostics.R
python python/risk_free_collection.py
Rscript analysis/04_advanced_financial_analysis.R
```

The SQL schema and views are executed by `build_database.py`. R scripts should be run from the repository root. The Tableau dashboard can be reconstructed locally using the generated descriptive statistics, cumulative growth and market outperformance files; no workbook or data is distributed here. Keep all generated outputs private unless appropriate publication rights have been established.

## 15. Research Limitations

- Historical performance does not predict future investment outcomes.
- The study covers a limited selection of securities.
- Retrospective security selection may introduce selection and survivorship bias.
- Monthly observations may not capture intramonth price fluctuations.
- SPY is used as a proxy for the market portfolio.
- Single-factor models may omit relevant risk factors.
- Annualized volatility and risk-adjusted measures rely on scaling assumptions.
- Multiple hypothesis tests require cautious interpretation.
- Economic period comparisons do not establish causality.
- Transaction costs and taxes are excluded.

## 16. Data Governance & Responsible Usage

The original private research used historical financial information from Yahoo Finance and risk-free rate information from the Kenneth R. French Data Library. This publication copy preserves the analysis methodology but replaces the original provider-specific download routines with local-file input adapters. It does not access either service or redistribute its data.

This repository is intended to demonstrate analytical methodology and technical implementation. It does not grant rights to access, use or redistribute third-party data.

To minimize unauthorized redistribution:

- Original financial datasets are not included.
- Processed financial observations are not included.
- Financial database files are not included.
- Derived analytical datasets and financial results are retained locally.
- Tableau workbooks and research reports are retained locally.
- Git ignore rules exclude sensitive project outputs.

No ownership or redistribution rights over third-party financial data are claimed. Users are responsible for complying with applicable data provider terms and obtaining any necessary permissions before accessing, reproducing, or distributing financial information.

This project is intended for educational and analytical demonstration purposes and does not provide investment recommendations.

## 17. Skills Demonstrated

**Data Engineering**

ETL, automated local data processing, data validation, relational database design and time-series transformation.

**Data Analytics**

Exploratory analysis, advanced SQL, performance measurement, statistical visualization and business intelligence.

**Statistics & Econometrics**

OLS regression, hypothesis testing, robust inference, diagnostic testing, interaction models and rolling regression.

**Financial Analytics**

CAPM, market sensitivity, risk-adjusted performance, drawdown analysis and variance decomposition.

**Business Intelligence**

Tableau dashboard development, calculated fields, KPI design and analytical storytelling.

## Author

**Vy Vuong**

Graduate Student — Business Analytics  
Seattle University

[LinkedIn](https://www.linkedin.com/in/vy-vuong-b29a17287/) | [GitHub](https://github.com/vlqv9210)

---

Independent educational research project demonstrating the integration of data engineering, financial analytics, econometrics, and business intelligence.