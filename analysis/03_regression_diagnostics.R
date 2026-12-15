
# =====================================================
# Equity Performance & Market Risk Analytics
# Author: Vy Vuong
# Phase 5: Regression Diagnostics and Robust Inference
# =====================================================

library(lmtest)
library(sandwich)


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

dir.create("visuals", showWarnings = FALSE)
dir.create("reports", showWarnings = FALSE)

significance_level <- 0.05

# Use four monthly lags as the baseline HAC specification.
# A 12-lag specification is included for sensitivity analysis.

hac_lag <- 4


# =====================================================
# 2. Estimate Regression Models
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
# 3. Diagnostic Tests
# =====================================================

diagnostics <- do.call(
    rbind,
    lapply(tickers, function(ticker) {

        model <- models[[ticker]]

        # Heteroskedasticity
        bp_test <- bptest(model)

        # Serial correlation through four monthly lags
        bg_test <- bgtest(
            model,
            order = 4
        )

        # Residual normality
        normality_test <- shapiro.test(
            residuals(model)
        )

        # Influential observations
        cook <- cooks.distance(model)

        cook_threshold <- 4 / nobs(model)

        data.frame(
            Ticker = ticker,

            BP_Statistic =
                unname(bp_test$statistic),

            BP_P_Value =
                bp_test$p.value,

            Heteroskedasticity =
                bp_test$p.value < significance_level,

            BG_Statistic =
                unname(bg_test$statistic),

            BG_P_Value =
                bg_test$p.value,

            Autocorrelation =
                bg_test$p.value < significance_level,

            Shapiro_Statistic =
                unname(normality_test$statistic),

            Shapiro_P_Value =
                normality_test$p.value,

            Normality_Rejected =
                normality_test$p.value < significance_level,

            Max_Cooks_Distance =
                max(cook),

            Influential_Observations =
                sum(cook > cook_threshold)
        )

    })
)

cat("\n====================================\n")
cat("REGRESSION DIAGNOSTIC RESULTS\n")
cat("====================================\n")

print(
    diagnostics,
    digits = 4,
    row.names = FALSE
)


# =====================================================
# 4. Compare Standard Error Methods
# =====================================================

calculate_beta_test <- function(
    model,
    covariance_matrix,
    ticker,
    method
) {

    beta <- unname(coef(model)["Market"])

    standard_error <- sqrt(
        covariance_matrix["Market", "Market"]
    )

    df <- df.residual(model)

    # H0: Beta = 1
    # Ha: Beta != 1

    t_statistic <- (beta - 1) / standard_error

    p_value <- 2 * pt(
        -abs(t_statistic),
        df = df
    )

    critical_value <- qt(
        0.975,
        df = df
    )

    ci_lower <- beta -
        critical_value * standard_error

    ci_upper <- beta +
        critical_value * standard_error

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
        Method = method,
        Observations = nobs(model),
        Intercept = unname(
            coef(model)["(Intercept)"]
        ),
        Beta = beta,
        Standard_Error = standard_error,
        R_Squared = summary(model)$r.squared,
        T_Statistic_Beta_1 = t_statistic,
        P_Value_Beta_1 = p_value,
        CI_Lower = ci_lower,
        CI_Upper = ci_upper,
        Conclusion = conclusion
    )
}


# =====================================================
# 5. OLS, HC3 and Newey-West Estimates
# =====================================================

robust_results <- do.call(
    rbind,
    lapply(tickers, function(ticker) {

        model <- models[[ticker]]

        ols_covariance <- vcov(model)

        hc3_covariance <- vcovHC(
            model,
            type = "HC3"
        )

        hac_covariance <- NeweyWest(
            model,
            lag = hac_lag,
            prewhite = FALSE,
            adjust = TRUE
        )

        hac_12_covariance <- NeweyWest(
            model,
            lag = 12,
            prewhite = FALSE,
            adjust = TRUE
        )

        rbind(

            calculate_beta_test(
                model,
                ols_covariance,
                ticker,
                "OLS"
            ),

            calculate_beta_test(
                model,
                hc3_covariance,
                ticker,
                "HC3"
            ),

            calculate_beta_test(
                model,
                hac_covariance,
                ticker,
                "HAC_4"
            ),

            calculate_beta_test(
                model,
                hac_12_covariance,
                ticker,
                "HAC_12"
            )

        )

    })
)

cat("\n====================================\n")
cat("ROBUST STANDARD ERROR COMPARISON\n")
cat("====================================\n")

print(
    robust_results[, c(
        "Ticker",
        "Method",
        "Beta",
        "Standard_Error",
        "P_Value_Beta_1",
        "Conclusion"
    )],
    digits = 4,
    row.names = FALSE
)


# =====================================================
# 6. Primary Results: Newey-West HAC
# =====================================================

hac_results <- subset(
    robust_results,
    Method == "HAC_4"
)

cat("\n====================================\n")
cat("PRIMARY RESULTS: NEWEY-WEST HAC\n")
cat("====================================\n")

print(
    hac_results[, c(
        "Ticker",
        "Beta",
        "Standard_Error",
        "R_Squared",
        "T_Statistic_Beta_1",
        "P_Value_Beta_1",
        "CI_Lower",
        "CI_Upper",
        "Conclusion"
    )],
    digits = 4,
    row.names = FALSE
)


# =====================================================
# 7. Export Influential Observations
# =====================================================

influence_results <- do.call(
    rbind,
    lapply(tickers, function(ticker) {

        model <- models[[ticker]]

        cook <- cooks.distance(model)

        data.frame(
            Date = returns$Date,
            Ticker = ticker,
            Actual_Return = returns[[ticker]],
            Fitted_Return = fitted(model),
            Residual = residuals(model),
            Standardized_Residual = rstandard(model),
            Studentized_Residual = rstudent(model),
            Cooks_Distance = cook,
            Potentially_Influential =
                cook > (4 / nobs(model))
        )

    })
)

write.csv(
    influence_results,
    "data/processed/influence_analysis.csv",
    row.names = FALSE
)


# =====================================================
# 8. Generate Regression Diagnostic Plots
# =====================================================

for (ticker in tickers) {

    model <- models[[ticker]]

    filename <- paste0(
        "visuals/06_diagnostics_",
        tolower(ticker),
        ".png"
    )

    png(
        filename,
        width = 2400,
        height = 1600,
        res = 180
    )

    par(
        mfrow = c(2, 3),
        mar = c(4, 4, 3, 1),
        oma = c(0, 0, 3, 0),
        family = "sans"
    )

    # Residuals vs fitted
    plot(
        model,
        which = 1,
        col = "#163b65",
        pch = 19,
        cex = 0.6
    )

    # Normal Q-Q plot
    plot(
        model,
        which = 2,
        col = "#24785c",
        pch = 19,
        cex = 0.6
    )

    # Scale-location plot
    plot(
        model,
        which = 3,
        col = "#163b65",
        pch = 19,
        cex = 0.6
    )

    # Cook's distance
    plot(
        cooks.distance(model),
        type = "h",
        col = "#24785c",
        main = "Cook's Distance",
        xlab = "Observation",
        ylab = "Cook's Distance"
    )

    abline(
        h = 4 / nobs(model),
        col = "#c58b47",
        lty = 2
    )

    # Residuals over time
    plot(
        returns$Date,
        residuals(model),
        type = "l",
        col = "#163b65",
        main = "Residuals Over Time",
        xlab = "Date",
        ylab = "Residual"
    )

    abline(
        h = 0,
        col = "#94a3b8",
        lty = 2
    )

    # Residual autocorrelation
    acf(
        residuals(model),
        lag.max = 24,
        main = "Residual Autocorrelation",
        col = "#24785c"
    )

    mtext(
        paste(ticker, "| Regression Diagnostics"),
        outer = TRUE,
        font = 2,
        cex = 1.3,
        col = "#10243e"
    )

    dev.off()
}


# =====================================================
# 9. Plot HAC Beta Confidence Intervals
# =====================================================

png(
    "visuals/07_robust_market_beta.png",
    width = 1800,
    height = 1100,
    res = 180
)

par(
    mar = c(5, 5, 4, 2),
    family = "sans"
)

positions <- seq_len(nrow(hac_results))

plot(
    hac_results$Beta,
    positions,
    xlim = range(
        1,
        hac_results$CI_Lower,
        hac_results$CI_Upper
    ) + c(-0.1, 0.1),
    ylim = c(0.5, nrow(hac_results) + 0.5),
    yaxt = "n",
    xlab = "Estimated Market Beta",
    ylab = "",
    main = "Market Beta: Newey-West 95% Confidence Intervals",
    pch = 19,
    cex = 1.5,
    col = "#163b65",
    bty = "l"
)

axis(
    2,
    at = positions,
    labels = hac_results$Ticker,
    las = 1
)

abline(
    v = 1,
    col = "#94a3b8",
    lty = 2,
    lwd = 2
)

arrows(
    x0 = hac_results$CI_Lower,
    y0 = positions,
    x1 = hac_results$CI_Upper,
    y1 = positions,
    angle = 90,
    code = 3,
    length = 0.07,
    col = "#24785c",
    lwd = 2
)

points(
    hac_results$Beta,
    positions,
    pch = 19,
    cex = 1.5,
    col = "#163b65"
)

dev.off()


# =====================================================
# 10. Export Analytical Results
# =====================================================

write.csv(
    diagnostics,
    "data/processed/regression_diagnostics.csv",
    row.names = FALSE
)

write.csv(
    robust_results,
    "data/processed/robust_regression_results.csv",
    row.names = FALSE
)

write.csv(
    hac_results,
    "data/processed/hac_regression_results.csv",
    row.names = FALSE
)

report <- capture.output({

    cat("REGRESSION DIAGNOSTICS\n\n")
    print(diagnostics, row.names = FALSE)

    cat("\nSTANDARD ERROR COMPARISON\n\n")
    print(robust_results, row.names = FALSE)

    cat("\nPRIMARY HAC RESULTS\n\n")
    print(hac_results, row.names = FALSE)

    cat("\nR SESSION INFORMATION\n\n")
    print(sessionInfo())

})

writeLines(
    report,
    "reports/regression_diagnostics_output.txt"
)


# =====================================================
# 11. Completion Summary
# =====================================================

cat("\n====================================\n")
cat("REGRESSION DIAGNOSTICS COMPLETED\n")
cat("====================================\n")

cat("\nModels analyzed:", length(models), "\n")
cat("Standard error specifications: 4\n")

cat("\nFiles created:\n")
cat("data/processed/regression_diagnostics.csv\n")
cat("data/processed/robust_regression_results.csv\n")
cat("data/processed/hac_regression_results.csv\n")
cat("data/processed/influence_analysis.csv\n")
cat("reports/regression_diagnostics_output.txt\n")
cat("visuals/06_diagnostics_*.png\n")
cat("visuals/07_robust_market_beta.png\n")
