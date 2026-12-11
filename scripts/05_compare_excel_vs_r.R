# ==============================================================================
# Excel vs R Comparison Script
# ==============================================================================
# Author: Abdul Zarbi
# Date: December 2026
# Purpose: Show how accurate the original Excel analysis was, in three parts:
#          1. Numbers: Excel | R repeating Excel's method | R with the corrected method
#          2. Steps: what each correction changes, one at a time
#          3. Conclusions: does the corrected analysis agree with each Excel conclusion?
#          "Excel" means my original analysis in Excel, not the software itself.
# Input: data/clean/clinical_clean.rds (from script 01) and the Excel workbook
# Output: output/tables/excel_vs_r_numbers.csv
#         output/tables/excel_vs_r_steps.csv
#         output/tables/excel_vs_r_conclusions.csv
# Run from the repo root, after script 01. It runs scripts 02 and 04 itself, which
# also saves their own tables again.
# ==============================================================================

# Load required packages -------------------------------------------------------
library(dplyr)

# Run both analyses ------------------------------------------------------------
# Scripts 02 and 04 use some of the same object names (such as torture_yes), so
# each one runs in its own environment and can't overwrite the other.
# capture.output() hides their printed results here.
corrected <- new.env()
excel <- new.env()
invisible(capture.output(source("scripts/02_statistical_tests.R", local = corrected)))
invisible(capture.output(source("scripts/04_excel_replication.R", local = excel)))
cat("\n✓ Ran the corrected analysis (02) and the Excel replication (04)\n")

# Helper functions -------------------------------------------------------------
# One value from the replication table: what Excel stored, or what R got
replication <- function(question, measure, column) {
  value <- excel$results[excel$results$Question == question &
                           excel$results$Measure == measure, column]
  stopifnot(length(value) == 1)
  value
}

# Show each number on its own scale, so one tiny p-value doesn't force
# scientific notation on the whole column
show_number <- function(x) {
  sapply(x, function(v) if (is.na(v)) "-" else format(signif(v, 3)))
}

# ==============================================================================
# PART 1: Numbers side by side
# ==============================================================================

# One row: the Excel and R replication values come from script 04's table
number_row <- function(question, measure, r_corrected, why, excel_name = measure) {
  data.frame(Question = question, Measure = measure,
             Excel = replication(question, excel_name, "Excel"),
             R_Replication = replication(question, excel_name, "R"),
             R_Corrected = unname(r_corrected), Why = why)
}

# One row for a result that the Excel analysis never calculated
new_row <- function(question, measure, r_corrected, why) {
  data.frame(Question = question, Measure = measure, Excel = NA_real_,
             R_Replication = NA_real_, R_Corrected = unname(r_corrected), Why = why)
}

# "Why" lists every choice that differs; the steps table (part 2) shows how much
# each one matters
why_q1 <- "Excel filled 26 missing ages with 47 and left out IDs 29 and 75; R uses everyone with a known age"
why_q2 <- "Excel tested averages (each score averaged with every score below it in the list); R tests the scores themselves and includes ID 75"
why_q3_data <- "Excel filled 2 blank follow-up scores with 8; R leaves them out"
why_q3_test <- "Excel treated intake and follow-up as two separate groups of people; R pairs each person's two scores and leaves out the 2 filled-in scores"
why_q4_group <- "Excel filled 2 blank follow-up scores in this group with 8; R leaves them out"
why_q4_test <- "Excel filled 4 blank follow-up scores with 8; R leaves them out"
no_excel <- "Not calculated in Excel"

numbers <- bind_rows(
  number_row("Prep", "Participants", nrow(corrected$clinical),
             "Excel deleted ID 75; R keeps the person and removes only the impossible score (21 on a 0-20 scale)"),

  number_row("Q1", "Correlation r", corrected$q1_result$estimate, why_q1),
  new_row("Q1", "p-value", corrected$q1_result$p.value,
          "Not calculated in Excel; the 'P value' on slide 6 (0.1371) is a correlation"),

  # A correlation with a 0/1 variable asks the same question as a t-test, so script
  # 02 has no correlation for Q2. It is calculated here only to match Excel's
  number_row("Q2", "Correlation r",
             cor(as.numeric(corrected$q2_data$TORTURE == "Yes"), corrected$q2_data$INTAKE),
             "Excel skipped ID 29 and deleted ID 75; R includes both"),
  number_row("Q2", "t statistic", corrected$q2_result$statistic, why_q2),
  number_row("Q2", "p-value", corrected$q2_result$p.value, why_q2),
  new_row("Q2", "Effect size (Cohen's d)", corrected$q2_effect, no_excel),

  number_row("Q3", "Mean change", corrected$q3_result$estimate, why_q3_data),
  number_row("Q3", "t statistic", corrected$q3_result$statistic, why_q3_test),
  number_row("Q3", "p-value", corrected$q3_result$p.value, why_q3_test),
  new_row("Q3", "Effect size (Cohen's d_z)", corrected$q3_effect, no_excel),

  number_row("Q4", "Group 1 mean change", mean(corrected$group1_change), why_q4_group),
  number_row("Q4", "Group 2 mean change", mean(corrected$group2_change), why_q4_group),
  number_row("Q4", "t statistic", corrected$q4_result$statistic, why_q4_test),
  number_row("Q4", "p-value", corrected$q4_result$p.value, why_q4_test),
  new_row("Q4", "Effect size (Cohen's d)", corrected$q4_effect, no_excel)
) %>%
  mutate(Difference = R_Corrected - Excel, .before = Why)

cat("\n=== PART 1: NUMBERS ===\n")
print(numbers %>%
        mutate(across(c(Excel, R_Replication, R_Corrected, Difference), show_number)) %>%
        select(-Why),
      right = FALSE, row.names = FALSE)

# ==============================================================================
# PART 2: From Excel's answer to the corrected one, one change at a time
# ==============================================================================
# Each step keeps every change above it, so the move from one row to the next is
# the effect of that one change. (Step names don't start with "+", because Excel
# would read that as a formula when the CSV is opened.) Excel never calculated a p-value for Q1, so the
# one in its first row was added in R.

step_row <- function(question, step, n, measure, test, estimate) {
  data.frame(Question = question, Step = step, N = n, Measure = measure,
             Estimate = unname(estimate), P_Value = test$p.value)
}
mean_gap <- function(test) test$estimate[1] - test$estimate[2]

# Welch test of INTAKE by torture history (TORTURE is 0/1 here)
torture_test <- function(data) {
  t.test(data$INTAKE[data$TORTURE == 1], data$INTAKE[data$TORTURE == 0])
}

# Q1: add ID 29, then ID 75, then remove the filled-in ages
q1_excel <- cor.test(excel$corr_data$AGE, excel$corr_data$INTAKE)
q1_with_29 <- cor.test(excel$excel_data$AGE, excel$excel_data$INTAKE)
# data_filled (script 02) has all 95 people, with missing ages set to 47
q1_with_75 <- cor.test(corrected$data_filled$AGE, corrected$data_filled$INTAKE)

# Q2: use the scores instead of the averages, then add ID 75
q2_scores <- torture_test(excel$excel_data)

# Q3: pair the scores, then remove the filled-in follow-up scores
q3_paired <- t.test(excel$group2$INTAKE, excel$group2$FUA, paired = TRUE)

steps <- bind_rows(
  step_row("Q1", "Excel's method (p-value added in R)", nrow(excel$corr_data), "Correlation r", q1_excel, q1_excel$estimate),
  step_row("Q1", "Then include ID 29", nrow(excel$excel_data), "Correlation r", q1_with_29, q1_with_29$estimate),
  step_row("Q1", "Then include ID 75", nrow(corrected$data_filled), "Correlation r", q1_with_75, q1_with_75$estimate),
  step_row("Q1", "Then use known ages only (corrected)", nrow(corrected$q1_data), "Correlation r",
           corrected$q1_result, corrected$q1_result$estimate),

  step_row("Q2", "Excel's method", nrow(excel$excel_data), "Torture minus no torture (averages)",
           list(p.value = excel$q2_p), mean_gap(excel$q2_test)),
  step_row("Q2", "Then test the scores, not the averages", nrow(excel$excel_data),
           "Torture minus no torture (scores)", q2_scores, mean_gap(q2_scores)),
  step_row("Q2", "Then include ID 75 (corrected)", nrow(corrected$q2_data),
           "Torture minus no torture (scores)", corrected$q2_result, mean_gap(corrected$q2_result)),

  step_row("Q3", "Excel's method", nrow(excel$group2), "Mean change", excel$q3_test,
           mean_gap(excel$q3_test)),
  step_row("Q3", "Then pair each person's scores", nrow(excel$group2), "Mean change",
           q3_paired, q3_paired$estimate),
  step_row("Q3", "Then leave out filled-in scores (corrected)", nrow(corrected$q3_data),
           "Mean change", corrected$q3_result, corrected$q3_result$estimate),

  step_row("Q4", "Excel's method", nrow(excel$excel_data), "Mean change, Group 1 minus Group 2",
           list(p.value = excel$q4_p),
           mean_gap(excel$q4_test)),
  step_row("Q4", "Then leave out filled-in scores (corrected)", nrow(corrected$q4_data),
           "Mean change, Group 1 minus Group 2", corrected$q4_result, mean_gap(corrected$q4_result))
)

cat("\n=== PART 2: ONE CHANGE AT A TIME ===\n")
print(steps %>% mutate(across(c(Estimate, P_Value), show_number)),
      right = FALSE, row.names = FALSE)

# ==============================================================================
# PART 3: Does the corrected analysis agree with Excel's conclusions?
# ==============================================================================

# How much did Excel's Q2 p-value depend on row order? ---------------------------
# Row order should never matter in a t-test. Shuffle the people within each torture
# group many times and repeat Excel's method. Fixed seed, so the result is the same
# on every run.
set.seed(2026)
q2_shuffled_p <- replicate(5000, {
  t.test(excel$average_to_end(sample(excel$scores_yes)),
         excel$average_to_end(sample(excel$scores_no)))$p.value
})
# Rounded to the nearest 5%, because other seeds move it by a point or so
q2_share_sig <- 5 * round(100 * mean(q2_shuffled_p < 0.05) / 5)
cat("\nQ2 with Excel's method, rows in random order: p < 0.05 in about", q2_share_sig,
    "% of 5,000 shuffles\n")

# What the slides and speaker notes concluded, read from the presentation.
# Excel_Test says whether the test behind the conclusion suited the question.
excel_said <- data.frame(
  Question = c("Q1", "Q2", "Q3", "Q4"),
  Excel_Conclusion = c(
    "No significant correlation between age and intake symptoms (slide 6)",
    "No significant difference in intake symptoms by torture history (slide 7)",
    "Highly significant change in Group 2 (slide 8); speaker notes say symptoms worsened",
    "Not enough evidence of a difference between the groups (slide 9)"),
  Excel_Significant = c(FALSE, FALSE, TRUE, FALSE),
  Excel_Direction = c(NA, NA, "worsened", NA),
  Excel_Test = c("None: no p-value for the correlation", "Not valid: tested averages",
                 "Wrong type: not paired", "Suitable: Welch t-test"),
  Main_Issues = c(
    "Slide 6 labels a correlation (0.1371) as a p-value; 26 ages were filled in",
    paste0("The p-value changes with row order: below 0.05 in about ", q2_share_sig,
           "% of random orders"),
    "Speaker notes say the treatment may not be effective, but scores fell (lower is healthier); slide 8 shows p as 3.68, without x 10^-13, and labels the mean change a correlation",
    "4 follow-up scores were filled in; speaker notes suggest similar effects, which this test can't show")
)

# The same facts from the corrected analysis. A positive Q3 change (intake minus
# follow-up) means scores fell, which is an improvement
r_found <- data.frame(
  Question = c("Q1", "Q2", "Q3", "Q4"),
  R_P_Value = c(corrected$q1_result$p.value, corrected$q2_result$p.value,
                corrected$q3_result$p.value, corrected$q4_result$p.value),
  R_Direction = c(NA, NA,
                  ifelse(corrected$q3_result$estimate > 0, "improved", "worsened"), NA),
  # Wording for a significant and a non-significant result; the p-value picks one
  If_Significant = c("Significant correlation", "Significant difference",
                     "Significant: Group 2's symptoms", "Significant difference"),
  If_Not = c("No significant correlation", "No significant difference",
             "No significant change",
             "No significant difference (not proof they work equally well)")
)
stopifnot(!anyNA(r_found$R_P_Value), !is.na(r_found$R_Direction[r_found$Question == "Q3"]))

conclusions <- excel_said %>%
  left_join(r_found, by = "Question") %>%
  mutate(
    R_Significant = R_P_Value < 0.05,
    R_Conclusion = case_when(
      !R_Significant ~ If_Not,
      is.na(R_Direction) ~ If_Significant,
      TRUE ~ paste(If_Significant, R_Direction)),
    # Direction is compared only where Excel claimed one
    Same_Conclusion = case_when(
      Excel_Significant != R_Significant ~ "No",
      !is.na(Excel_Direction) & Excel_Direction != R_Direction ~ "No (direction reversed)",
      TRUE ~ "Yes")
  ) %>%
  select(Question, Excel_Conclusion, Excel_Test, R_Conclusion, R_P_Value,
         Same_Conclusion, Main_Issues)

cat("\n=== PART 3: CONCLUSIONS ===\n")
print(conclusions %>% select(Question, Excel_Test, R_Conclusion, Same_Conclusion),
      right = FALSE, row.names = FALSE)

# Script 04 stops if any number fails to match, so this is always "all"
from_slides <- grepl("^Slide", excel$results$Excel_Source)
cat("\nExcel numbers checked and reproduced in R:", sum(excel$results$Match == "Yes"), "of",
    nrow(excel$results), "(", sum(!from_slides), "from the workbook,",
    sum(from_slides), "from slide 6 )\n")
cat("Conclusions the corrected analysis agrees with:",
    sum(conclusions$Same_Conclusion == "Yes"), "of", nrow(conclusions), "\n")
cat("Conclusions that came from a suitable test:",
    sum(grepl("^Suitable", conclusions$Excel_Test)), "of", nrow(conclusions), "\n")

# Save results -----------------------------------------------------------------
# 6 significant digits: enough to check, still readable
save_table <- function(data, file) {
  path <- file.path("output/tables", file)
  data %>%
    mutate(across(where(is.numeric), ~ signif(.x, 6))) %>%
    write.csv(path, row.names = FALSE, na = "")
  cat("✓ Saved:", path, "\n")
}
cat("\n")
save_table(numbers, "excel_vs_r_numbers.csv")
save_table(steps, "excel_vs_r_steps.csv")
save_table(conclusions, "excel_vs_r_conclusions.csv")
