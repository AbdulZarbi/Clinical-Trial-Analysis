# ==============================================================================
# Clinical Trial Statistical Analysis Script
# ==============================================================================
# Author: Abdul Zarbi
# Date: February 2026 (fixed December 2026)
# Purpose: Answer 4 research questions using appropriate statistical tests, then
#          check whether other reasonable choices change the conclusions
# Input: clinical_clean.rds, output/tables/out_of_range_log.csv (both from script 01)
# Output: Statistical results saved to output/tables/
# ==============================================================================

# Load required packages -------------------------------------------------------
library(dplyr)

# Helper functions (base R, so no extra packages are needed) -------------------
# Cohen's d for two independent groups: mean difference / pooled SD
cohens_d_ind <- function(x, y) {
  x <- x[!is.na(x)]
  y <- y[!is.na(y)]
  nx <- length(x)
  ny <- length(y)
  sd_pooled <- sqrt(((nx - 1) * var(x) + (ny - 1) * var(y)) / (nx + ny - 2))
  (mean(x) - mean(y)) / sd_pooled
}

# Cohen's d_z for paired data: mean of the differences / SD of the differences
cohens_dz <- function(before, after) {
  d <- before - after
  mean(d) / sd(d)
}

# Cohen's (1988) labels: < 0.2 negligible, 0.2 small, 0.5 medium, 0.8 large
d_magnitude <- function(d) {
  as.character(cut(abs(d), c(-Inf, 0.2, 0.5, 0.8, Inf),
                   labels = c("negligible", "small", "medium", "large"),
                   right = FALSE))
}

# Show very small p-values as "< 0.001" instead of rounding them to 0
fmt_p <- function(p) ifelse(p < 0.001, "< 0.001", sprintf("%.3f", p))

# Load cleaned data ------------------------------------------------------------
cat("\n=== LOADING CLEANED DATA ===\n")
clinical <- readRDS("data/clean/clinical_clean.rds")
cat("Dataset loaded:", nrow(clinical), "participants\n\n")

# Create output directories if they don't exist --------------------------------
dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)

# ==============================================================================
# RESEARCH QUESTION 1: Age and Psychological Symptoms at Intake
# ==============================================================================
cat("========================================\n")
cat("RESEARCH QUESTION 1\n")
cat("========================================\n")
cat("Is respondents' age related to their psychological symptoms at intake?\n\n")

# Remove missing values for this analysis
q1_data <- clinical %>% filter(!is.na(AGE) & !is.na(INTAKE))
cat("Sample size (complete cases):", nrow(q1_data), "\n\n")

# Pearson correlation test
q1_result <- cor.test(q1_data$AGE, q1_data$INTAKE, method = "pearson")

cat("RESULTS:\n")
cat("Correlation coefficient (r):", round(q1_result$estimate, 3), "\n")
cat("p-value:", fmt_p(q1_result$p.value), "\n")
cat("95% CI: [", round(q1_result$conf.int[1], 3), ",",
    round(q1_result$conf.int[2], 3), "]\n\n")

# Interpretation
if(q1_result$p.value < 0.05) {
  cat("INTERPRETATION: Statistically significant correlation found (p < 0.05)\n")
  if(q1_result$estimate > 0) {
    cat("Direction: Positive - older participants had higher intake symptoms\n")
  } else {
    cat("Direction: Negative - older participants had lower intake symptoms\n")
  }
} else {
  cat("INTERPRETATION: No statistically significant correlation found (p ≥ 0.05)\n")
  cat("Age does not appear to be related to psychological symptoms at intake.\n")
}

# Save results
q1_summary <- data.frame(
  Research_Question = "Q1: Age vs. Intake Symptoms",
  Test = "Pearson Correlation",
  Sample_Size = nrow(q1_data),
  Correlation = round(q1_result$estimate, 3),
  # Store the unrounded p-value; round only when displaying it
  P_Value = q1_result$p.value,
  CI_Lower = round(q1_result$conf.int[1], 3),
  CI_Upper = round(q1_result$conf.int[2], 3),
  Significant = ifelse(q1_result$p.value < 0.05, "Yes", "No")
)
write.csv(q1_summary, "output/tables/q1_age_intake_correlation.csv", row.names = FALSE)
cat("\n✓ Results saved to: output/tables/q1_age_intake_correlation.csv\n\n")

# ==============================================================================
# RESEARCH QUESTION 2: Torture History and Psychological Symptoms at Intake
# ==============================================================================
cat("========================================\n")
cat("RESEARCH QUESTION 2\n")
cat("========================================\n")
cat("Is respondents' torture history related to their psychological symptoms at intake?\n\n")

# Drop rows missing either variable first, so every N below counts the same rows
q2_data <- clinical %>% filter(!is.na(TORTURE) & !is.na(INTAKE))

# Group statistics
q2_summary_stats <- q2_data %>%
  group_by(TORTURE) %>%
  summarise(
    N = n(),
    Mean = round(mean(INTAKE), 2),
    SD = round(sd(INTAKE), 2),
    SE = round(sd(INTAKE) / sqrt(n()), 2)
  )

cat("Descriptive Statistics by Torture History:\n")
print(q2_summary_stats)
cat("\n")

# Welch t-test (does not assume equal variances; group sizes are unequal)
torture_no <- q2_data %>% filter(TORTURE == "No") %>% pull(INTAKE)
torture_yes <- q2_data %>% filter(TORTURE == "Yes") %>% pull(INTAKE)

q2_result <- t.test(torture_yes, torture_no, var.equal = FALSE)

cat("RESULTS:\n")
cat("t-statistic:", round(q2_result$statistic, 3), "\n")
cat("Degrees of freedom:", round(q2_result$parameter, 1), "\n")
cat("p-value:", fmt_p(q2_result$p.value), "\n")
cat("Mean difference (Yes - No):", round(q2_result$estimate[1] - q2_result$estimate[2], 2), "\n")
cat("95% CI: [", round(q2_result$conf.int[1], 2), ",",
    round(q2_result$conf.int[2], 2), "]\n\n")

# Effect size (Cohen's d, pooled SD)
q2_effect <- cohens_d_ind(torture_yes, torture_no)
cat("Effect size (Cohen's d):", round(q2_effect, 3), "\n")
cat("Magnitude:", d_magnitude(q2_effect), "\n\n")

# Interpretation
if(q2_result$p.value < 0.05) {
  cat("INTERPRETATION: Statistically significant difference found (p < 0.05)\n")
  cat("Torture history is associated with different intake symptom levels.\n")
} else {
  cat("INTERPRETATION: No statistically significant difference found (p ≥ 0.05)\n")
  cat("Torture history is not significantly associated with intake symptom levels.\n")
}

# Save results
q2_summary <- data.frame(
  Research_Question = "Q2: Torture vs. Intake Symptoms",
  Test = "Welch t-test",
  N_No_Torture = length(torture_no),
  N_Yes_Torture = length(torture_yes),
  Mean_No_Torture = round(mean(torture_no), 2),
  Mean_Yes_Torture = round(mean(torture_yes), 2),
  Mean_Diff = round(q2_result$estimate[1] - q2_result$estimate[2], 2),
  CI_Lower = round(q2_result$conf.int[1], 2),
  CI_Upper = round(q2_result$conf.int[2], 2),
  T_Statistic = round(q2_result$statistic, 3),
  P_Value = q2_result$p.value,
  Cohens_d = round(q2_effect, 3),
  Significant = ifelse(q2_result$p.value < 0.05, "Yes", "No")
)
write.csv(q2_summary, "output/tables/q2_torture_intake_ttest.csv", row.names = FALSE)
cat("\n✓ Results saved to: output/tables/q2_torture_intake_ttest.csv\n\n")

# ==============================================================================
# RESEARCH QUESTION 3: Group 2 Symptom Improvement
# ==============================================================================
cat("========================================\n")
cat("RESEARCH QUESTION 3\n")
cat("========================================\n")
cat("Did the symptoms of Group 2 participants improve, on average?\n")
cat("How would you characterize the size and significance of this group's symptom changes?\n\n")

# Filter to Group 2 only with complete data
q3_data <- clinical %>% 
  filter(GROUP == "New" & !is.na(INTAKE) & !is.na(FUA))

cat("Sample size (Group 2 complete cases):", nrow(q3_data), "\n\n")

# Descriptive statistics
cat("Descriptive Statistics for Group 2:\n")
cat("Mean INTAKE score:", round(mean(q3_data$INTAKE), 2), 
    "(SD =", round(sd(q3_data$INTAKE), 2), ")\n")
cat("Mean FUA score:", round(mean(q3_data$FUA), 2), 
    "(SD =", round(sd(q3_data$FUA), 2), ")\n")
cat("Mean symptom change:", round(mean(q3_data$SYMPTOM_CHANGE), 2), 
    "(SD =", round(sd(q3_data$SYMPTOM_CHANGE), 2), ")\n\n")

# Paired samples t-test
q3_result <- t.test(q3_data$INTAKE, q3_data$FUA, paired = TRUE)

cat("RESULTS:\n")
cat("t-statistic:", round(q3_result$statistic, 3), "\n")
cat("Degrees of freedom:", q3_result$parameter, "\n")
cat("p-value:", fmt_p(q3_result$p.value), "\n")
cat("Mean difference:", round(q3_result$estimate, 2), "\n")
cat("95% CI: [", round(q3_result$conf.int[1], 2), ",",
    round(q3_result$conf.int[2], 2), "]\n\n")

# Effect size for paired data: d_z = mean change / SD of change
q3_effect <- cohens_dz(q3_data$INTAKE, q3_data$FUA)
cat("Effect size (Cohen's d_z):", round(q3_effect, 3), "\n")
cat("Magnitude:", d_magnitude(q3_effect), "\n\n")

# Clinical significance
pct_improved <- mean(q3_data$SYMPTOM_CHANGE > 0) * 100
# Denominator = people with a defined percent change (excludes INTAKE = 0)
pct_clinical <- mean(q3_data$CLINICAL_IMPROVEMENT == "Yes", na.rm = TRUE) * 100

cat("Clinical Significance:\n")
cat("Participants who improved:", round(pct_improved, 1), "%\n")
cat("Participants with ≥30% improvement (assumed cut-off):", round(pct_clinical, 1), "%\n\n")

# Interpretation (wording follows the numbers; nothing hard-coded)
if(q3_result$p.value < 0.05) {
  cat("INTERPRETATION: Statistically significant symptom improvement in Group 2 (p",
      ifelse(q3_result$p.value < 0.001, "< 0.001", paste("=", fmt_p(q3_result$p.value))), ")\n")
  cat("Effect size is", toupper(d_magnitude(q3_effect)), "by Cohen's guidelines.\n")
} else {
  cat("INTERPRETATION: No statistically significant improvement found (p ≥ 0.05)\n")
}

# Save results
q3_summary <- data.frame(
  Research_Question = "Q3: Group 2 Symptom Change",
  Test = "Paired Samples t-test",
  Sample_Size = nrow(q3_data),
  Mean_Intake = round(mean(q3_data$INTAKE), 2),
  Mean_FUA = round(mean(q3_data$FUA), 2),
  Mean_Change = round(mean(q3_data$SYMPTOM_CHANGE), 2),
  CI_Lower = round(q3_result$conf.int[1], 2),
  CI_Upper = round(q3_result$conf.int[2], 2),
  T_Statistic = round(q3_result$statistic, 3),
  DF = q3_result$parameter,
  P_Value = q3_result$p.value,
  Cohens_dz = round(q3_effect, 3),
  Pct_Improved = round(pct_improved, 1),
  Pct_Clinical_Improvement = round(pct_clinical, 1),
  Significant = ifelse(q3_result$p.value < 0.05, "Yes", "No")
)
write.csv(q3_summary, "output/tables/q3_group2_paired_ttest.csv", row.names = FALSE)
cat("\n✓ Results saved to: output/tables/q3_group2_paired_ttest.csv\n\n")

# ==============================================================================
# RESEARCH QUESTION 4: Comparing Intervention Effectiveness
# ==============================================================================
cat("========================================\n")
cat("RESEARCH QUESTION 4\n")
cat("========================================\n")
cat("Is there a difference in the effectiveness of interventions 1 and 2?\n")
cat("If so, how would you characterize the difference?\n\n")

# Filter to complete cases only
q4_data <- clinical %>% 
  filter(!is.na(SYMPTOM_CHANGE))

cat("Sample size (complete cases):", nrow(q4_data), "\n\n")

# Descriptive statistics by group
q4_summary_stats <- q4_data %>%
  group_by(GROUP) %>%
  summarise(
    N = n(),
    Mean_Change = round(mean(SYMPTOM_CHANGE), 2),
    SD_Change = round(sd(SYMPTOM_CHANGE), 2),
    SE_Change = round(sd(SYMPTOM_CHANGE) / sqrt(n()), 2)
  )

cat("Symptom Change by Treatment Group:\n")
print(q4_summary_stats)
cat("\n")

# Independent samples t-test
group1_change <- q4_data %>% filter(GROUP == "Established") %>% pull(SYMPTOM_CHANGE)
group2_change <- q4_data %>% filter(GROUP == "New") %>% pull(SYMPTOM_CHANGE)

q4_result <- t.test(group1_change, group2_change, var.equal = FALSE)

cat("RESULTS:\n")
cat("t-statistic:", round(q4_result$statistic, 3), "\n")
cat("Degrees of freedom:", round(q4_result$parameter, 1), "\n")
cat("p-value:", fmt_p(q4_result$p.value), "\n")
cat("Mean difference (Established - New):", round(q4_result$estimate[1] - q4_result$estimate[2], 2), "\n")
cat("95% CI: [", round(q4_result$conf.int[1], 2), ",",
    round(q4_result$conf.int[2], 2), "]\n\n")

# Effect size (Cohen's d, pooled SD)
q4_effect <- cohens_d_ind(group1_change, group2_change)
cat("Effect size (Cohen's d):", round(q4_effect, 3), "\n")
cat("Magnitude:", d_magnitude(q4_effect), "\n\n")

# Interpretation
if(q4_result$p.value < 0.05) {
  cat("INTERPRETATION: Statistically significant difference in effectiveness (p < 0.05)\n")
  if(q4_result$estimate[1] > q4_result$estimate[2]) {
    cat("Group 1 (Established) showed greater symptom reduction than Group 2 (New).\n")
  } else {
    cat("Group 2 (New) showed greater symptom reduction than Group 1 (Established).\n")
  }
} else {
  # A non-significant test is NOT evidence that the two are equally effective.
  # The confidence interval shows which differences the data can't rule out.
  cat("INTERPRETATION: No statistically significant difference detected (p ≥ 0.05)\n")
  cat("This does not show the interventions are equally effective: the 95% CI\n")
  cat("for the difference runs from", round(q4_result$conf.int[1], 2), "to",
      round(q4_result$conf.int[2], 2), "points, so differences that size can't be ruled out.\n")
}

# Save results
q4_summary <- data.frame(
  Research_Question = "Q4: Intervention Comparison",
  Test = "Welch t-test",
  N_Established = sum(q4_data$GROUP == "Established"),
  N_New = sum(q4_data$GROUP == "New"),
  Mean_Change_Established = round(mean(group1_change, na.rm = TRUE), 2),
  Mean_Change_New = round(mean(group2_change, na.rm = TRUE), 2),
  Mean_Diff = round(q4_result$estimate[1] - q4_result$estimate[2], 2),
  CI_Lower = round(q4_result$conf.int[1], 2),
  CI_Upper = round(q4_result$conf.int[2], 2),
  T_Statistic = round(q4_result$statistic, 3),
  P_Value = q4_result$p.value,
  Cohens_d = round(q4_effect, 3),
  Significant = ifelse(q4_result$p.value < 0.05, "Yes", "No")
)
write.csv(q4_summary, "output/tables/q4_intervention_comparison.csv", row.names = FALSE)
cat("\n✓ Results saved to: output/tables/q4_intervention_comparison.csv\n\n")

# ==============================================================================
# COMPREHENSIVE SUMMARY TABLE
# ==============================================================================
cat("========================================\n")
cat("CREATING COMPREHENSIVE SUMMARY\n")
cat("========================================\n\n")

all_results <- bind_rows(
  data.frame(
    Question = "Q1",
    Description = "Age vs. Intake Symptoms",
    Test = "Pearson Correlation",
    Statistic = paste0("r = ", round(q1_result$estimate, 3)),
    P_Value = fmt_p(q1_result$p.value),
    Effect_Size = "-",
    Significant = ifelse(q1_result$p.value < 0.05, "Yes", "No"),
    Interpretation = ifelse(q1_result$p.value < 0.05, 
                           "Significant correlation found", 
                           "No significant correlation")
  ),
  data.frame(
    Question = "Q2",
    Description = "Torture vs. Intake Symptoms",
    Test = "Welch t-test",
    Statistic = paste0("t = ", round(q2_result$statistic, 3)),
    P_Value = fmt_p(q2_result$p.value),
    Effect_Size = paste0("d = ", round(q2_effect, 3)),
    Significant = ifelse(q2_result$p.value < 0.05, "Yes", "No"),
    Interpretation = ifelse(q2_result$p.value < 0.05, 
                           "Significant difference found", 
                           "No significant difference")
  ),
  data.frame(
    Question = "Q3",
    Description = "Group 2 Symptom Change",
    Test = "Paired t-test",
    Statistic = paste0("t = ", round(q3_result$statistic, 3)),
    P_Value = fmt_p(q3_result$p.value),
    Effect_Size = paste0("d_z = ", round(q3_effect, 3)),
    Significant = ifelse(q3_result$p.value < 0.05, "Yes", "No"),
    Interpretation = ifelse(q3_result$p.value < 0.05,
                           "Significant improvement",
                           "No significant improvement")
  ),
  data.frame(
    Question = "Q4",
    Description = "Intervention Comparison",
    Test = "Welch t-test",
    Statistic = paste0("t = ", round(q4_result$statistic, 3)),
    P_Value = fmt_p(q4_result$p.value),
    Effect_Size = paste0("d = ", round(q4_effect, 3)),
    Significant = ifelse(q4_result$p.value < 0.05, "Yes", "No"),
    Interpretation = ifelse(q4_result$p.value < 0.05,
                           "Significant difference in effectiveness",
                           "No difference detected (not proof of equivalence)")
  )
)

print(all_results)
write.csv(all_results, "output/tables/comprehensive_results_summary.csv", row.names = FALSE)
cat("\n✓ Comprehensive summary saved to: output/tables/comprehensive_results_summary.csv\n\n")

# ==============================================================================
# ROBUSTNESS CHECKS: do the conclusions survive other reasonable choices?
# ==============================================================================
# The tests above stay the main results. The checks below ask whether another
# choice would change a conclusion. They are not extra chances to find p < 0.05.
# The missing-value and out-of-range checks do not apply to Q2: TORTURE and INTAKE
# are complete and in range, so Q2 gets only a rank-based check.
cat("========================================\n")
cat("ROBUSTNESS CHECKS\n")
cat("========================================\n\n")

# Helpers ----------------------------------------------------------------------
# Average-SD effect size: mean change / average of the two SDs. Unlike d_z, it
# does not depend on how strongly the before and after scores are correlated
cohens_dav <- function(before, after) {
  mean(before - after) / ((sd(before) + sd(after)) / 2)
}

# One coefficient from a linear model with HC3 robust standard errors, which do
# not assume the two groups vary equally (the same reason Q4 uses Welch)
robust_coef <- function(model, term) {
  X <- model.matrix(model)
  bread <- solve(crossprod(X))
  # HC3 scales each residual up by its leverage (how unusual that row's inputs are)
  e <- resid(model) / (1 - hatvalues(model))
  se <- sqrt(diag(bread %*% crossprod(X * e) %*% bread))[term]
  est <- coef(model)[term]
  df <- df.residual(model)
  list(estimate = unname(est),
       conf.int = unname(est + c(-1, 1) * qt(0.975, df) * se),
       p.value = unname(2 * pt(-abs(est / se), df)))
}

# One row of the results table. Values stay unrounded here: rounding twice (to 3
# decimals, then to 2 in the report) can give a wrong last digit
check_row <- function(question, check, test, n, measure, estimate, ci, p, effect = "-") {
  data.frame(Question = question, Check = check, Test = test, N = n,
             Measure = measure, Estimate = estimate,
             CI_Lower = ci[1], CI_Upper = ci[2],
             P_Value = p, Effect_Size = effect)
}

# Alternative versions of the data ---------------------------------------------
# Version A: keep the out-of-range score that 01_data_cleaning.R set to missing
oor <- read.csv("output/tables/out_of_range_log.csv")
# The code below expects at least one logged score, all of them follow-up scores
stopifnot(nrow(oor) > 0, all(oor$VARIABLE == "FUA"), all(oor$ID %in% clinical$ID))
kept_label <- paste0("Keep FUA = ", paste(oor$VALUE, collapse = ", "),
                     " (ID ", paste(oor$ID, collapse = ", "), ")")

data_kept <- clinical
data_kept$FUA[match(oor$ID, data_kept$ID)] <- oor$VALUE
data_kept$SYMPTOM_CHANGE <- data_kept$INTAKE - data_kept$FUA

# Version B: fill the blanks with the values used in Excel (see
# excel/EXCEL_METHODS.md). The out-of-range score stays missing: it was not blank
excel_age_fill <- 47
excel_fua_fill <- 8
fua_blank <- is.na(clinical$FUA) & !clinical$ID %in% oor$ID

data_filled <- clinical
data_filled$FUA[fua_blank] <- excel_fua_fill
data_filled$AGE[is.na(data_filled$AGE)] <- excel_age_fill
data_filled$SYMPTOM_CHANGE <- data_filled$INTAKE - data_filled$FUA

# Q1: fill missing ages --------------------------------------------------------
q1_filled <- cor.test(data_filled$AGE, data_filled$INTAKE)

# Q2: compare the groups by ranks (Wilcoxon rank-sum, also called Mann-Whitney) --
q2_wilcox <- wilcox.test(torture_yes, torture_no, conf.int = TRUE, exact = FALSE)

# Q3: a test without the normality assumption, then the two data versions ------
# Wilcoxon signed-rank ranks the changes instead of averaging them. exact = FALSE
# because base R can't compute an exact p-value when changes are tied. The test
# also skips anyone whose score did not change (one person here)
q3_wilcox <- wilcox.test(q3_data$INTAKE, q3_data$FUA, paired = TRUE,
                         conf.int = TRUE, exact = FALSE)
q3_dav <- cohens_dav(q3_data$INTAKE, q3_data$FUA)

q3_kept_data <- data_kept %>% filter(GROUP == "New" & !is.na(FUA))
q3_kept <- t.test(q3_kept_data$INTAKE, q3_kept_data$FUA, paired = TRUE)

q3_filled_data <- data_filled %>% filter(GROUP == "New" & !is.na(FUA))
q3_filled <- t.test(q3_filled_data$INTAKE, q3_filled_data$FUA, paired = TRUE)

# Q4: adjust for starting score and torture history ----------------------------
# Torture history is unbalanced between the groups, so part of the raw gap could
# come from who was in each group. With change as the outcome and INTAKE as a
# covariate, the group difference equals a standard ANCOVA on FUA with the sign
# flipped, so it reads like the main test: Established - New
q4_model_data <- q4_data %>% mutate(GROUP = relevel(GROUP, ref = "New"))
q4_adj_intake <- lm(SYMPTOM_CHANGE ~ GROUP + INTAKE, data = q4_model_data)
q4_adj_both <- lm(SYMPTOM_CHANGE ~ GROUP + INTAKE + TORTURE, data = q4_model_data)
q4_intake_res <- robust_coef(q4_adj_intake, "GROUPEstablished")
q4_both_res <- robust_coef(q4_adj_both, "GROUPEstablished")

# Same Welch test as the main analysis, on another version of the data
q4_welch <- function(data) {
  t.test(data$SYMPTOM_CHANGE[data$GROUP == "Established"],
         data$SYMPTOM_CHANGE[data$GROUP == "New"])
}
q4_d <- function(data) {
  cohens_d_ind(data$SYMPTOM_CHANGE[data$GROUP == "Established"],
               data$SYMPTOM_CHANGE[data$GROUP == "New"])
}
q4_kept <- q4_welch(data_kept)
q4_filled <- q4_welch(data_filled)

# Rank-based check of the main Q4 test. It does not assume normality, but it does
# not adjust for INTAKE or TORTURE either. Its estimate is the median of all
# Established-minus-New pairs, which is not the same as the gap between medians
q4_wilcox <- wilcox.test(group1_change, group2_change, conf.int = TRUE, exact = FALSE)

# Cross-check: after filling, these are the 94 people in the Excel analysis (script
# 04 confirms that cell by cell), so this p-value should equal the one on slide 9
if (round(q4_filled$p.value, 4) != 0.2516) {
  warning("Q4 with blanks filled no longer matches the Excel slide (p = 0.2516)")
}

# Assumption checks (printed, not saved) ---------------------------------------
cat("Assumption checks:\n")
cat("Q3 changes, Shapiro-Wilk normality test: p =",
    fmt_p(shapiro.test(q3_data$SYMPTOM_CHANGE)$p.value), "\n")
q4_resid_p <- shapiro.test(resid(q4_adj_both))$p.value
cat("Q4 adjusted model, Shapiro-Wilk on residuals: p =", fmt_p(q4_resid_p), "\n")
q4_resid_var <- tapply(resid(q4_adj_both), q4_model_data$GROUP, var)
cat("Q4 residual variance, Established / New:",
    round(q4_resid_var["Established"], 1), "/", round(q4_resid_var["New"], 1),
    "(unequal, so robust SEs are used)\n")
# ANCOVA assumes the effect of INTAKE is the same in both groups
q4_slopes <- anova(q4_adj_both, update(q4_adj_both, . ~ . + GROUP:INTAKE))
cat("Q4 does the intake effect differ by group? p =", fmt_p(q4_slopes$`Pr(>F)`[2]), "\n\n")

# Results table ----------------------------------------------------------------
diff_of <- function(test) unname(test$estimate[1] - test$estimate[2])
main <- "Main result"
filled_fua <- paste0("Fill blank FUA with ", excel_fua_fill, " (Excel's value)")
dz_text <- function(data) sprintf("d_z = %.2f", cohens_dz(data$INTAKE, data$FUA))
change <- "Mean change (points)"
gap <- "Established - New (points)"

robustness <- bind_rows(
  check_row("Q1", main, "Pearson correlation", nrow(q1_data), "r",
            unname(q1_result$estimate), q1_result$conf.int, q1_result$p.value),
  check_row("Q1", paste0("Fill missing ages with ", excel_age_fill, " (Excel's value)"),
            "Pearson correlation", nrow(data_filled), "r",
            unname(q1_filled$estimate), q1_filled$conf.int, q1_filled$p.value),

  check_row("Q2", main, "Welch t-test", nrow(q2_data), "Torture yes - no (points)",
            diff_of(q2_result), q2_result$conf.int, q2_result$p.value,
            sprintf("d = %.2f", q2_effect)),
  check_row("Q2", "No normality assumption", "Wilcoxon rank-sum", nrow(q2_data),
            "Torture yes - no (typical shift, points)",
            unname(q2_wilcox$estimate), q2_wilcox$conf.int, q2_wilcox$p.value),

  check_row("Q3", main, "Paired t-test", nrow(q3_data), change,
            unname(q3_result$estimate), q3_result$conf.int, q3_result$p.value,
            sprintf("%s; d_av = %.2f", dz_text(q3_data), q3_dav)),
  check_row("Q3", "No normality assumption", "Wilcoxon signed-rank", nrow(q3_data),
            "Typical change (pseudomedian, points)",
            unname(q3_wilcox$estimate), q3_wilcox$conf.int, q3_wilcox$p.value),
  check_row("Q3", kept_label, "Paired t-test", nrow(q3_kept_data), change,
            unname(q3_kept$estimate), q3_kept$conf.int, q3_kept$p.value,
            dz_text(q3_kept_data)),
  check_row("Q3", filled_fua, "Paired t-test", nrow(q3_filled_data), change,
            unname(q3_filled$estimate), q3_filled$conf.int, q3_filled$p.value,
            dz_text(q3_filled_data)),

  check_row("Q4", main, "Welch t-test", nrow(q4_data), gap,
            diff_of(q4_result), q4_result$conf.int, q4_result$p.value,
            sprintf("d = %.2f", q4_effect)),
  check_row("Q4", "Adjust for intake", "ANCOVA, HC3 robust SE", nobs(q4_adj_intake),
            gap, q4_intake_res$estimate, q4_intake_res$conf.int, q4_intake_res$p.value),
  check_row("Q4", "Adjust for intake and torture history", "ANCOVA, HC3 robust SE",
            nobs(q4_adj_both), gap,
            q4_both_res$estimate, q4_both_res$conf.int, q4_both_res$p.value),
  check_row("Q4", "No normality assumption", "Wilcoxon rank-sum", nrow(q4_data),
            "Established - New (typical shift, points)",
            unname(q4_wilcox$estimate), q4_wilcox$conf.int, q4_wilcox$p.value),
  check_row("Q4", kept_label, "Welch t-test", sum(!is.na(data_kept$SYMPTOM_CHANGE)), gap,
            diff_of(q4_kept), q4_kept$conf.int, q4_kept$p.value,
            sprintf("d = %.2f", q4_d(data_kept))),
  check_row("Q4", filled_fua, "Welch t-test", sum(!is.na(data_filled$SYMPTOM_CHANGE)), gap,
            diff_of(q4_filled), q4_filled$conf.int, q4_filled$p.value,
            sprintf("d = %.2f", q4_d(data_filled)))
) %>%
  # Compare each check with the main result, the first row of each question.
  # Main result significant: the check must be significant in the same direction.
  # Main result not significant: the check must be not significant too. Direction
  # is ignored there, because "no difference detected" makes no claim about it
  group_by(Question) %>%
  mutate(Same_Conclusion = case_when(
    Check == main ~ NA_character_,
    (P_Value < 0.05) != (first(P_Value) < 0.05) ~ "No",
    P_Value < 0.05 & sign(Estimate) != sign(first(Estimate)) ~ "No",
    TRUE ~ "Yes")) %>%
  ungroup() %>%
  as.data.frame()

# Round the estimates only for showing and saving
robustness_out <- robustness %>%
  mutate(across(c(Estimate, CI_Lower, CI_Upper), ~ round(.x, 3)))
print(robustness_out %>% mutate(P_Value = fmt_p(P_Value)) %>% select(-Test, -Measure),
      right = FALSE, row.names = FALSE)
cat("\nChecks that change a conclusion:", sum(robustness$Same_Conclusion == "No", na.rm = TRUE),
    "of", sum(robustness$Check != main), "\n")

write.csv(robustness_out, "output/tables/robustness_checks.csv", row.names = FALSE)
cat("✓ Robustness checks saved to: output/tables/robustness_checks.csv\n\n")

# Final message ----------------------------------------------------------------
cat("========================================\n")
cat("✓ STATISTICAL ANALYSIS COMPLETE!\n")
cat("========================================\n")
cat("All results have been saved to output/tables/\n")
cat("\nNext step: Run scripts/03_visualizations.R to create figures\n")
cat("========================================\n")
