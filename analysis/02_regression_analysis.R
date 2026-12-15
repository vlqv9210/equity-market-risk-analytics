
# =====================================================
# Equity Performance & Market Risk Analytics
# Author: Vy Vuong
# Phase 4: Regression and Hypothesis Testing
# =====================================================


# =====================================================
# 1. Load and Validate Data
# =====================================================

returns <- read.csv(
    "data/processed/monthly_returns_wide.csv"
)

returns$Date <- as.Date(returns$Date)

returns <- returns[order(returns$Date), ]

tickers <- c("MSFT", "WMT", "JPM", "XOM")

required_columns <- c("Date", tickers, "Market")

stopifnot(
    all(required_columns %in% names(returns)),
    nrow(returns) == 120,
    !anyNA(returns),
    !anyDuplicated(returns$Date),
    all(is.finite(as.matrix(
        returns[, c(tickers, "Market")]
    )))
)

cat("Dataset validation successful.\n")
cat("Monthly observations:", nrow(returns), "\n")


# =====================================================
# 2. Estimate Simple Linear Regression Models
# =====================================================

models <- setNames(
    lapply(tickers, function(ticker) {

        formula <- reformulate(
            "Market",
            response = ticker
        )

        lm(formula, data = returns)

    }),
    tickers
)


# =====================================================
# 3. Display Regression Results
# =====================================================

for (ticker in tickers) {

    cat("\n====================================\n")
    cat("REGRESSION MODEL:", ticker, "\n")
    cat("====================================\n")

    print(summary(models[[ticker]]))
}


# =====================================================
# 4. Hypothesis Testing: Beta = 1
# =====================================================

# H0: Beta = 1
# Ha: Beta != 1
# Significance level: 0.05

results <- do.call(
    rbind,
    lapply(tickers, function(ticker) {

        model <- models[[ticker]]

        model_summary <- summary(model)

        coefficients <- coef(model_summary)

        intercept <- coefficients[
            "(Intercept)", "Estimate"
        ]

        beta <- coefficients[
            "Market", "Estimate"
        ]

        standard_error <- coefficients[
            "Market", "Std. Error"
        ]

        degrees_freedom <- df.residual(model)

        # Test whether beta differs from one.

        t_statistic <- (
            beta - 1
        ) / standard_error

        p_value <- 2 * pt(
            -abs(t_statistic),
            df = degrees_freedom
        )

        confidence_interval <- confint(
            model,
            parm = "Market",
            level = 0.95
        )

        conclusion <- if (p_value < 0.05) {

            if (beta < 1) {
                "Significantly below 1"
            } else {
                "Significantly above 1"
            }

        } else {

            "Not significantly different from 1"

        }

        data.frame(
            Ticker = ticker,
            Observations = nobs(model),
            Intercept = intercept,
            Beta = beta,
            Standard_Error = standard_error,
            R_Squared = model_summary$r.squared,
            Adjusted_R_Squared =
                model_summary$adj.r.squared,
            Residual_SE = model_summary$sigma,
            Degrees_Freedom = degrees_freedom,
            T_Statistic_Beta_1 = t_statistic,
            P_Value_Beta_1 = p_value,
            CI_Lower = confidence_interval[1],
            CI_Upper = confidence_interval[2],
            Conclusion = conclusion
        )

    })
)


# =====================================================
# 5. Display Hypothesis Test Results
# =====================================================

cat("\n====================================\n")
cat("MARKET BETA HYPOTHESIS TESTS\n")
cat("====================================\n")

print(
    results[, c(
        "Ticker",
        "Beta",
        "Standard_Error",
        "R_Squared",
        "T_Statistic_Beta_1",
        "P_Value_Beta_1",
        "Conclusion"
    )],
    digits = 4,
    row.names = FALSE
)


# =====================================================
# 6. Export Regression Results
# =====================================================

write.csv(
    results,
    "data/processed/regression_results.csv",
    row.names = FALSE
)

report <- capture.output({

    for (ticker in tickers) {

        cat("\n====================================\n")
        cat("REGRESSION MODEL:", ticker, "\n")
        cat("====================================\n")

        print(summary(models[[ticker]]))
        print(confint(models[[ticker]]))

    }

    cat("\nHYPOTHESIS TESTS: BETA = 1\n")

    print(results, row.names = FALSE)

})

dir.create("reports", showWarnings = FALSE)

writeLines(
    report,
    "reports/regression_model_output.txt"
)


# =====================================================
# 7. Market Beta Visualization
# =====================================================

dir.create("visuals", showWarnings = FALSE)

png(
    "visuals/05_market_beta.png",
    width = 1800,
    height = 1100,
    res = 180
)

par(
    mar = c(5, 5, 4, 2),
    family = "sans",
    col.axis = "#475569",
    col.lab = "#475569",
    fg = "#94a3b8"
)

positions <- seq_len(nrow(results))

plot(
    results$Beta,
    positions,
    xlim = range(
        1,
        results$CI_Lower,
        results$CI_Upper
    ) + c(-0.1, 0.1),
    ylim = c(0.5, nrow(results) + 0.5),
    yaxt = "n",
    xlab = "Estimated Market Beta",
    ylab = "",
    main = "Market Beta with 95% Confidence Intervals",
    pch = 19,
    cex = 1.6,
    col = "#163b65",
    bty = "l"
)

axis(
    2,
    at = positions,
    labels = results$Ticker,
    las = 1
)

abline(
    v = 1,
    col = "#94a3b8",
    lty = 2,
    lwd = 2
)

arrows(
    x0 = results$CI_Lower,
    y0 = positions,
    x1 = results$CI_Upper,
    y1 = positions,
    angle = 90,
    code = 3,
    length = 0.07,
    col = "#24785c",
    lwd = 2
)

points(
    results$Beta,
    positions,
    pch = 19,
    cex = 1.6,
    col = "#163b65"
)

dev.off()


# =====================================================
# 8. Completion Summary
# =====================================================

cat("\n====================================\n")
cat("REGRESSION ANALYSIS COMPLETED\n")
cat("====================================\n")

cat("\nModels estimated:", length(models), "\n")

cat("\nFiles created:\n")
cat("data/processed/regression_results.csv\n")
cat("reports/regression_model_output.txt\n")
cat("visuals/05_market_beta.png\n")
