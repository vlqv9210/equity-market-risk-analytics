
# =====================================================
# Equity Performance & Market Risk Analytics
# Author: Vy Vuong
# Phase 6B: Advanced Financial Analytics
# =====================================================

library(lmtest)
library(sandwich)


# =====================================================
# 1. Project Configuration
# =====================================================

data_dir <- "data/processed"
visuals_dir <- "visuals"
reports_dir <- "reports"

dir.create(visuals_dir, showWarnings = FALSE)
dir.create(reports_dir, showWarnings = FALSE)

tickers <- c("MSFT", "WMT", "JPM", "XOM")
securities <- c(tickers, "Market")

colors <- c(
    MSFT = "#163b65",
    WMT = "#24785c",
    JPM = "#5689a6",
    XOM = "#c58b47",
    Market = "#94a3b8"
)

hac_lag <- 4
rolling_window <- 36


# =====================================================
# 2. Load and Validate Data
# =====================================================

returns <- read.csv(
    file.path(data_dir, "monthly_returns_with_rf.csv")
)

returns$Date <- as.Date(returns$Date)
returns <- returns[order(returns$Date), ]

excess_columns <- paste0(securities, "_Excess")

expected_months <- format(
    seq(
        as.Date("2016-01-01"),
        as.Date("2025-12-01"),
        by = "month"
    ),
    "%Y-%m"
)

stopifnot(
    nrow(returns) == 120,
    !anyNA(returns),
    !anyDuplicated(returns$Date),
    identical(
        format(returns$Date, "%Y-%m"),
        expected_months
    ),
    all(is.finite(as.matrix(
        returns[, c(
            securities,
            "Risk_Free_Rate",
            excess_columns
        )]
    )))
)

cat("Dataset validation successful.\n")


# =====================================================
# 3. Assign Economic Periods
# =====================================================

year <- as.integer(format(returns$Date, "%Y"))

returns$Period <- factor(

    ifelse(
        year <= 2019,
        "2016-2019",
        ifelse(
            year <= 2021,
            "2020-2021",
            "2022-2025"
        )
    ),

    levels = c(
        "2016-2019",
        "2020-2021",
        "2022-2025"
    )
)


# =====================================================
# 4. Risk-Adjusted Performance Metrics
# =====================================================

risk_metrics <- do.call(
    rbind,
    lapply(securities, function(ticker) {

        stock_return <- returns[[ticker]]

        excess_return <- returns[[
            paste0(ticker, "_Excess")
        ]]

        downside_deviation <- sqrt(
            mean(pmin(excess_return, 0)^2)
        )

        sharpe <- mean(excess_return) /
            sd(excess_return) * sqrt(12)

        sortino <- if (downside_deviation > 0) {

            mean(excess_return) /
                downside_deviation * sqrt(12)

        } else {

            NA_real_

        }

        data.frame(
            Ticker = ticker,
            Observations = length(stock_return),

            Mean_Monthly_Return =
                mean(stock_return),

            Mean_Monthly_Excess_Return =
                mean(excess_return),

            Annualized_Return =
                exp(mean(log1p(stock_return)) * 12) - 1,

            Annualized_Volatility =
                sd(stock_return) * sqrt(12),

            Annualized_Excess_Volatility =
                sd(excess_return) * sqrt(12),

            Annualized_Downside_Deviation =
                downside_deviation * sqrt(12),

            Sharpe_Ratio = sharpe,
            Sortino_Ratio = sortino
        )
    })
)

cat("\nRISK-ADJUSTED PERFORMANCE\n")
print(risk_metrics, digits = 4, row.names = FALSE)


# =====================================================
# 5. Estimate CAPM Models
# =====================================================

capm_models <- setNames(
    lapply(tickers, function(ticker) {

        formula <- reformulate(
            "Market_Excess",
            response = paste0(ticker, "_Excess")
        )

        lm(formula, data = returns)

    }),
    tickers
)


# =====================================================
# 6. CAPM Results with HAC Standard Errors
# =====================================================

capm_results <- do.call(
    rbind,
    lapply(tickers, function(ticker) {

        model <- capm_models[[ticker]]

        covariance <- NeweyWest(
            model,
            lag = hac_lag,
            prewhite = FALSE,
            adjust = TRUE
        )

        coefficients <- coef(model)
        errors <- sqrt(diag(covariance))

        alpha <- unname(coefficients[1])
        beta <- unname(coefficients[2])

        alpha_se <- unname(errors[1])
        beta_se <- unname(errors[2])

        df <- df.residual(model)
        critical_value <- qt(0.975, df)

        alpha_t <- alpha / alpha_se
        beta_t <- (beta - 1) / beta_se

        alpha_p <- 2 * pt(-abs(alpha_t), df)
        beta_p <- 2 * pt(-abs(beta_t), df)

        data.frame(
            Ticker = ticker,
            Observations = nobs(model),

            Monthly_Alpha = alpha,
            Annualized_Alpha_Approx = alpha * 12,

            Alpha_HAC_SE = alpha_se,
            Alpha_T_Statistic = alpha_t,
            Alpha_P_Value = alpha_p,

            Alpha_CI_Lower =
                alpha - critical_value * alpha_se,

            Alpha_CI_Upper =
                alpha + critical_value * alpha_se,

            Beta = beta,
            Beta_HAC_SE = beta_se,

            Beta_T_Statistic_1 = beta_t,
            Beta_P_Value_1 = beta_p,

            Beta_CI_Lower =
                beta - critical_value * beta_se,

            Beta_CI_Upper =
                beta + critical_value * beta_se,

            R_Squared = summary(model)$r.squared
        )
    })
)

cat("\nCAPM RESULTS: NEWEY-WEST HAC\n")

print(
    capm_results[, c(
        "Ticker",
        "Monthly_Alpha",
        "Alpha_P_Value",
        "Beta",
        "Beta_P_Value_1",
        "R_Squared"
    )],
    digits = 4,
    row.names = FALSE
)


# =====================================================
# 7. Systematic and Residual Risk
# =====================================================

risk_decomposition <- do.call(
    rbind,
    lapply(tickers, function(ticker) {

        model <- capm_models[[ticker]]

        beta <- unname(coef(model)["Market_Excess"])

        stock_excess <- returns[[
            paste0(ticker, "_Excess")
        ]]

        total_variance <- var(stock_excess)

        systematic_variance <- (
            beta^2 * var(returns$Market_Excess)
        )

        residual_variance <- var(residuals(model))

        # Validate the OLS variance decomposition.
        stopifnot(
            isTRUE(all.equal(
                total_variance,
                systematic_variance + residual_variance,
                tolerance = 1e-8
            ))
        )

        data.frame(
            Ticker = ticker,

            Total_Variance = total_variance,

            Systematic_Variance =
                systematic_variance,

            Residual_Variance =
                residual_variance,

            Systematic_Risk_Share =
                systematic_variance / total_variance,

            Residual_Risk_Share =
                residual_variance / total_variance
        )
    })
)

cat("\nRISK DECOMPOSITION\n")
print(risk_decomposition, digits = 4, row.names = FALSE)


# =====================================================
# 8. Calculate 36-Month Rolling Beta
# =====================================================

rolling_results <- do.call(
    rbind,
    lapply(tickers, function(ticker) {

        stock_excess <- returns[[
            paste0(ticker, "_Excess")
        ]]

        market_excess <- returns$Market_Excess

        beta_values <- rep(NA_real_, nrow(returns))

        for (i in rolling_window:nrow(returns)) {

            window <- (i - rolling_window + 1):i

            beta_values[i] <- (
                cov(
                    stock_excess[window],
                    market_excess[window]
                ) /
                var(market_excess[window])
            )
        }

        data.frame(
            Date = returns$Date,
            Ticker = ticker,
            Rolling_Beta = beta_values
        )
    })
)

rolling_results <- rolling_results[
    !is.na(rolling_results$Rolling_Beta),
]

cat("\nROLLING BETA ANALYSIS\n")

print(
    aggregate(
        Rolling_Beta ~ Ticker,
        data = rolling_results,
        FUN = mean
    ),
    row.names = FALSE
)


# =====================================================
# 9. Economic Period Interaction Models
# =====================================================

interaction_models <- setNames(
    lapply(tickers, function(ticker) {

        formula <- as.formula(
            paste0(
                ticker,
                "_Excess ~ Market_Excess * Period"
            )
        )

        lm(formula, data = returns)

    }),
    tickers
)


# =====================================================
# 10. Estimate Beta for Each Economic Period
# =====================================================

period_results <- do.call(
    rbind,
    lapply(tickers, function(ticker) {

        model <- interaction_models[[ticker]]

        covariance <- NeweyWest(
            model,
            lag = hac_lag,
            prewhite = FALSE,
            adjust = TRUE
        )

        coefficients <- coef(model)
        df <- df.residual(model)

        do.call(
            rbind,
            lapply(levels(returns$Period), function(period) {

                # Construct the coefficient contrast
                # for the slope in this period.

                new_data <- data.frame(
                    Market_Excess = c(0, 1),
                    Period = factor(
                        rep(period, 2),
                        levels = levels(returns$Period)
                    )
                )

                design <- model.matrix(
                    delete.response(terms(model)),
                    new_data,
                    contrasts.arg = model$contrasts
                )

                contrast <- design[2, ] - design[1, ]

                beta <- sum(contrast * coefficients)

                standard_error <- sqrt(
                    drop(
                        t(contrast) %*%
                        covariance %*%
                        contrast
                    )
                )

                critical_value <- qt(0.975, df)

                data.frame(
                    Ticker = ticker,
                    Period = period,

                    Observations = sum(
                        returns$Period == period
                    ),

                    Beta = beta,
                    HAC_SE = standard_error,

                    CI_Lower =
                        beta - critical_value *
                        standard_error,

                    CI_Upper =
                        beta + critical_value *
                        standard_error
                )
            })
        )
    })
)

cat("\nBETA BY ECONOMIC PERIOD\n")
print(period_results, digits = 4, row.names = FALSE)


# =====================================================
# 11. Joint Test for Changes in Market Beta
# =====================================================

# H0: Market beta is the same across all three periods.
# Ha: At least one period has a different market beta.

period_tests <- do.call(
    rbind,
    lapply(tickers, function(ticker) {

        model <- interaction_models[[ticker]]

        covariance <- NeweyWest(
            model,
            lag = hac_lag,
            prewhite = FALSE,
            adjust = TRUE
        )

        coefficients <- coef(model)

        interaction_positions <- grep(
            ":",
            names(coefficients),
            fixed = TRUE
        )

        interaction_coefficients <- coefficients[
            interaction_positions
        ]

        interaction_covariance <- covariance[
            interaction_positions,
            interaction_positions,
            drop = FALSE
        ]

        wald_statistic <- drop(
            t(interaction_coefficients) %*%
            solve(
                interaction_covariance,
                interaction_coefficients
            )
        )

        df <- length(interaction_positions)

        p_value <- pchisq(
            wald_statistic,
            df = df,
            lower.tail = FALSE
        )

        data.frame(
            Ticker = ticker,
            Wald_Statistic = wald_statistic,
            Degrees_Freedom = df,
            P_Value = p_value,

            Conclusion = ifelse(
                p_value < 0.05,
                "Evidence of changing beta",
                "Insufficient evidence of changing beta"
            )
        )
    })
)

cat("\nJOINT TEST: CHANGES IN MARKET BETA\n")
print(period_tests, digits = 4, row.names = FALSE)


# =====================================================
# 12. Export Results
# =====================================================

outputs <- list(
    risk_adjusted_metrics = risk_metrics,
    capm_results = capm_results,
    risk_decomposition = risk_decomposition,
    rolling_beta = rolling_results,
    economic_period_beta = period_results,
    economic_period_tests = period_tests
)

for (name in names(outputs)) {

    write.csv(
        outputs[[name]],
        file.path(data_dir, paste0(name, ".csv")),
        row.names = FALSE
    )
}


# =====================================================
# 13. Visualization: Sharpe and Sortino Ratios
# =====================================================

png(
    file.path(visuals_dir, "08_risk_adjusted_returns.png"),
    width = 2000,
    height = 1200,
    res = 180
)

par(mar = c(5, 5, 4, 2))

ratio_matrix <- rbind(
    risk_metrics$Sharpe_Ratio,
    risk_metrics$Sortino_Ratio
)

barplot(
    ratio_matrix,
    beside = TRUE,
    names.arg = risk_metrics$Ticker,
    col = c("#163b65", "#24785c"),
    border = NA,
    ylim = range(0, ratio_matrix, na.rm = TRUE) *
        c(1.15, 1.15),
    main = "Risk-Adjusted Historical Performance",
    ylab = "Annualized Ratio"
)

abline(h = 0, col = "#94a3b8")

legend(
    "topleft",
    legend = c("Sharpe Ratio", "Sortino Ratio"),
    fill = c("#163b65", "#24785c"),
    bty = "n"
)

dev.off()


# =====================================================
# 14. Visualization: Risk Decomposition
# =====================================================

png(
    file.path(visuals_dir, "09_risk_decomposition.png"),
    width = 2000,
    height = 1200,
    res = 180
)

par(mar = c(5, 5, 4, 2))

risk_matrix <- rbind(
    risk_decomposition$Systematic_Risk_Share,
    risk_decomposition$Residual_Risk_Share
) * 100

positions <- barplot(
    risk_matrix,
    names.arg = tickers,
    col = c("#163b65", "#9ed7bd"),
    border = NA,
    ylim = c(0, 120),
    main = "Market-Related and Residual Risk",
    ylab = "Share of Total Excess-Return Variance (%)"
)

text(
    positions,
    risk_matrix[1, ] / 2,
    labels = sprintf("%.1f%%", risk_matrix[1, ]),
    col = "white"
)

text(
    positions,
    risk_matrix[1, ] + risk_matrix[2, ] / 2,
    labels = sprintf("%.1f%%", risk_matrix[2, ]),
    col = "#10243e"
)

legend(
    "top",
    legend = c("Systematic Risk", "Residual Risk"),
    fill = c("#163b65", "#9ed7bd"),
    horiz = TRUE,
    bty = "n"
)

dev.off()


# =====================================================
# 15. Visualization: Rolling Market Beta
# =====================================================

png(
    file.path(visuals_dir, "10_rolling_beta.png"),
    width = 2200,
    height = 1200,
    res = 180
)

par(mar = c(5, 5, 4, 2))

plot(
    rolling_results$Date,
    rolling_results$Rolling_Beta,
    type = "n",
    ylim = range(1, rolling_results$Rolling_Beta),
    main = "36-Month Rolling Market Beta",
    xlab = "Window Ending Date",
    ylab = "Estimated Market Beta"
)

grid()

abline(
    h = 1,
    col = "#94a3b8",
    lty = 2,
    lwd = 2
)

for (ticker in tickers) {

    subset_data <- rolling_results[
        rolling_results$Ticker == ticker,
    ]

    lines(
        subset_data$Date,
        subset_data$Rolling_Beta,
        col = colors[ticker],
        lwd = 2.5
    )
}

legend(
    "topleft",
    legend = tickers,
    col = colors[tickers],
    lwd = 2.5,
    bty = "n",
    horiz = TRUE
)

dev.off()


# =====================================================
# 16. Visualization: Economic Period Beta
# =====================================================

png(
    file.path(visuals_dir, "11_period_beta.png"),
    width = 2200,
    height = 1400,
    res = 180
)

par(mar = c(6, 5, 4, 2))

period_names <- levels(returns$Period)

plot(
    NA,
    xlim = c(0.5, 3.5),
    ylim = range(
        1,
        period_results$CI_Lower,
        period_results$CI_Upper
    ),
    xaxt = "n",
    xlab = "Economic Period",
    ylab = "Estimated Market Beta",
    main = "Market Sensitivity Across Economic Periods"
)

axis(
    1,
    at = 1:3,
    labels = period_names
)

abline(
    h = 1,
    col = "#94a3b8",
    lty = 2
)

offsets <- seq(-0.24, 0.24, length.out = 4)

for (i in seq_along(tickers)) {

    ticker <- tickers[i]

    rows <- period_results[
        period_results$Ticker == ticker,
    ]

    x <- 1:3 + offsets[i]

    arrows(
        x0 = x,
        y0 = rows$CI_Lower,
        x1 = x,
        y1 = rows$CI_Upper,
        angle = 90,
        code = 3,
        length = 0.04,
        col = colors[ticker]
    )

    points(
        x,
        rows$Beta,
        col = colors[ticker],
        pch = 19,
        cex = 1.4
    )
}

legend(
    "topleft",
    legend = tickers,
    col = colors[tickers],
    pch = 19,
    bty = "n"
)

dev.off()


# =====================================================
# 17. Save Technical Report
# =====================================================

report <- capture.output({

    for (name in names(outputs)) {

        cat("\n====================================\n")
        cat(toupper(name), "\n")
        cat("====================================\n")

        print(outputs[[name]], row.names = FALSE)

    }

    cat("\nCAPM MODEL SUMMARIES\n")

    for (ticker in tickers) {

        cat("\n", ticker, "\n")
        print(summary(capm_models[[ticker]]))

    }

    cat("\nR SESSION INFORMATION\n")
    print(sessionInfo())

})

writeLines(
    report,
    file.path(reports_dir, "advanced_financial_output.txt")
)


# =====================================================
# 18. Completion Summary
# =====================================================

cat("\n====================================\n")
cat("ADVANCED FINANCIAL ANALYSIS COMPLETED\n")
cat("====================================\n")

cat("\nCAPM models:", length(capm_models))
cat("\nInteraction models:", length(interaction_models))
cat("\nRolling beta records:", nrow(rolling_results))
cat("\nEconomic period estimates:", nrow(period_results))
cat("\nAnalytical datasets exported:", length(outputs))
cat("\nVisualizations created: 4\n")
