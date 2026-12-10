# ==============================================================================
# Clinical Trial Statistical Analysis Script
# ==============================================================================
# Author: Abdul Zarbi
# Date: February 2026 (fixed December 2026)
# Purpose: Answer 4 research questions using appropriate statistical tests
# Input: clinical_clean.rds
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

# Final message ----------------------------------------------------------------
cat("========================================\n")
cat("✓ STATISTICAL ANALYSIS COMPLETE!\n")
cat("========================================\n")
cat("All results have been saved to output/tables/\n")
cat("\nNext step: Run scripts/03_visualizations.R to create figures\n")
cat("========================================\n")
