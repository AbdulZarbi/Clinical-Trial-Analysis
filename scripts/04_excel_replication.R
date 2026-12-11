# ==============================================================================
# Excel Replication Script
# ==============================================================================
# Author: Abdul Zarbi
# Date: December 2026
# Purpose: Repeat the original Excel analysis in R, choice for choice, and check
#          that R gives the same numbers. Some of these choices are NOT the right
#          method (see excel/EXCEL_METHODS.md). The corrected analysis is in
#          02_statistical_tests.R.
# Input: excel/Clinical_Trial_Dataset.xlsx (Raw Data, plus Excel's stored results)
# Output: output/tables/excel_replication.csv
# Run from the repo root. Does not need scripts 01-03 to be run first.
# ==============================================================================

# Load required packages -------------------------------------------------------
library(readxl)
library(dplyr)

workbook <- "excel/Clinical_Trial_Dataset.xlsx"

# Helper functions -------------------------------------------------------------
# Read one stored result from the workbook, so Excel's numbers are never retyped
excel_cell <- function(sheet, cell) {
  value <- read_excel(workbook, sheet = sheet, range = cell, col_names = "x",
                      col_types = "numeric")$x
  stopifnot(length(value) == 1, !is.na(value))
  value
}

# Excel's MODE(): the most frequent value; the first one to appear wins a tie
# (no tie here: in the raw FUA scores, 8 appears 11 times and 4 appears 10 times)
excel_mode <- function(x) {
  x <- x[!is.na(x)]
  values <- unique(x)
  values[which.max(tabulate(match(x, values)))]
}

# One row of the comparison table
compare <- function(question, measure, source, excel, r) {
  data.frame(Question = question, Measure = measure, Excel_Source = source,
             Excel = excel, R = unname(r))
}

# ==============================================================================
# STEP 1: Prepare the data the way Excel did
# ==============================================================================
cat("\n=== PREPARING DATA THE EXCEL WAY ===\n")
raw <- read_excel(workbook, sheet = "Raw Data")

# Fill-in values come from all 100 raw rows, before any row was deleted
age_mean <- mean(raw$AGE, na.rm = TRUE)
age_fill <- round(age_mean)
fua_fill <- excel_mode(raw$FUA)
cat("Missing AGE filled with:", age_fill, "\n")
cat("Missing FUA filled with:", fua_fill, "\n")

# IDs 37, 60, 85: GROUP missing. IDs 45, 46: GROUP = 3. ID 75: FUA = 21.
excel_deleted <- c(37, 45, 46, 60, 85, 75)

excel_data <- raw %>%
  filter(!ID %in% excel_deleted) %>%
  mutate(
    AGE = coalesce(AGE, age_fill),
    FUA = coalesce(FUA, fua_fill),
    CHANGE = INTAKE - FUA
  )
cat("Participants:", nrow(excel_data), "\n")

# Guard: the rebuilt data must equal Excel's own analysis copy, cell by cell and
# in the same row order (ID is left out because Excel renumbered it 1-94)
excel_copy <- read_excel(workbook, sheet = "Analysis3", range = "A2:G96")
check_cols <- c("GROUP", "GENDER", "AGE", "TORTURE", "INTAKE", "FUA")
stopifnot(
  nrow(excel_copy) == nrow(excel_data),
  all(excel_copy[check_cols] == excel_data[check_cols])
)
cat("✓ Rebuilt data matches Excel's Analysis3 sheet: 94 rows, 6 data columns\n")

group1 <- excel_data %>% filter(GROUP == 1)
group2 <- excel_data %>% filter(GROUP == 2)

# ==============================================================================
# STEP 2: Repeat each Excel calculation
# ==============================================================================

# Q1 and Q2 correlations -------------------------------------------------------
# On the Data sheet, ID 29's INTAKE was overwritten with a text note. CORREL
# skips text without a warning, so Excel used 93 rows here.
corr_data <- excel_data %>% filter(ID != 29)
q1_r <- cor(corr_data$AGE, corr_data$INTAKE)
q2_r <- cor(corr_data$TORTURE, corr_data$INTAKE)

# Q2 t-test --------------------------------------------------------------------
# Analysis4 did not test the scores. It tested a helper column where each row is
# the average of that score and every score below it in the list: the AVERAGE()
# windows run past the end of the list, and Excel ignores blank cells.
average_to_end <- function(x) rev(cumsum(rev(x)) / seq_along(x))
torture_yes <- average_to_end(excel_data$INTAKE[excel_data$TORTURE == 1])
torture_no <- average_to_end(excel_data$INTAKE[excel_data$TORTURE == 0])
q2_test <- t.test(torture_yes, torture_no, var.equal = FALSE)

# The Excel ToolPak uses a whole-number df to get p (here 78.3 becomes 78)
q2_df <- round(unname(q2_test$parameter))
q2_p <- 2 * pt(-abs(unname(q2_test$statistic)), df = q2_df)

# Q3 t-test --------------------------------------------------------------------
# Excel used type 2 (two separate groups, equal variances), not a paired test
q3_test <- t.test(group2$INTAKE, group2$FUA, var.equal = TRUE)

# Q4 comparison ----------------------------------------------------------------
# ToolPak Welch t-test on the change scores (Analysis3, O57:Q69). As in Q2, the
# ToolPak rounds df to a whole number (here 90) before it calculates p
q4_test <- t.test(group1$CHANGE, group2$CHANGE, var.equal = FALSE)
q4_df <- round(unname(q4_test$parameter))
q4_p <- 2 * pt(-abs(unname(q4_test$statistic)), df = q4_df)

# Excel's QUARTILE.EXC is R's quantile type 6
quartile_exc <- function(x, q) quantile(x, q, type = 6)

# ==============================================================================
# STEP 3: Compare with the results stored in the workbook
# ==============================================================================
key_sheet <- "key cherctristic of data"

results <- bind_rows(
  compare("Prep", "Mean of known ages", "Missing Values!D104", excel_cell("Missing Values", "D104"), age_mean),
  compare("Prep", "Mode of FUA", "Missing Values!G104", excel_cell("Missing Values", "G104"), fua_fill),
  compare("Prep", "Age mean after filling", "key sheet!L6", excel_cell(key_sheet, "L6"), mean(excel_data$AGE)),
  compare("Prep", "Age SD after filling", "key sheet!L10", excel_cell(key_sheet, "L10"), sd(excel_data$AGE)),
  compare("Prep", "Participants", "key sheet!L18", excel_cell(key_sheet, "L18"), nrow(excel_data)),

  compare("Q1", "Correlation r", "Analysis1!C3", excel_cell("Analysis1", "C3"), q1_r),

  compare("Q2", "Correlation r", "Analysis1!S4", excel_cell("Analysis1", "S4"), q2_r),
  compare("Q2", "t statistic", "Analysis4!T11", excel_cell("Analysis4", "T11"), q2_test$statistic),
  compare("Q2", "df", "Analysis4!T10", excel_cell("Analysis4", "T10"), q2_df),
  compare("Q2", "p-value", "Analysis4!T14", excel_cell("Analysis4", "T14"), q2_p),

  compare("Q3", "Mean intake", "Analysis2!M107", excel_cell("Analysis2", "M107"), mean(group2$INTAKE)),
  compare("Q3", "Mean follow-up", "Analysis2!N107", excel_cell("Analysis2", "N107"), mean(group2$FUA)),
  compare("Q3", "Mean change", "Analysis2!H98", excel_cell("Analysis2", "H98"), mean(group2$CHANGE)),
  compare("Q3", "t statistic", "Analysis2!M113", excel_cell("Analysis2", "M113"), q3_test$statistic),
  compare("Q3", "df", "Analysis2!M112", excel_cell("Analysis2", "M112"), q3_test$parameter),
  compare("Q3", "p-value", "Analysis2!J98", excel_cell("Analysis2", "J98"), q3_test$p.value),

  compare("Q4", "Group 1 mean change", "Analysis3!BF7", excel_cell("Analysis3", "BF7"), mean(group1$CHANGE)),
  compare("Q4", "Group 2 mean change", "Analysis3!BI7", excel_cell("Analysis3", "BI7"), mean(group2$CHANGE)),
  compare("Q4", "Group 1 median change", "Analysis3!BF6", excel_cell("Analysis3", "BF6"), median(group1$CHANGE)),
  compare("Q4", "Group 2 median change", "Analysis3!BI6", excel_cell("Analysis3", "BI6"), median(group2$CHANGE)),
  compare("Q4", "Group 1 first quartile", "Analysis3!BF5", excel_cell("Analysis3", "BF5"), quartile_exc(group1$CHANGE, 0.25)),
  compare("Q4", "Group 2 first quartile", "Analysis3!BI5", excel_cell("Analysis3", "BI5"), quartile_exc(group2$CHANGE, 0.25)),
  compare("Q4", "Group 1 third quartile", "Analysis3!BF8", excel_cell("Analysis3", "BF8"), quartile_exc(group1$CHANGE, 0.75)),
  compare("Q4", "Group 2 third quartile", "Analysis3!BI8", excel_cell("Analysis3", "BI8"), quartile_exc(group2$CHANGE, 0.75)),
  compare("Q4", "t statistic", "Analysis3!P65", excel_cell("Analysis3", "P65"), q4_test$statistic),
  compare("Q4", "df", "Analysis3!P64", excel_cell("Analysis3", "P64"), q4_df),
  compare("Q4", "p-value", "Analysis3!P68", excel_cell("Analysis3", "P68"), q4_p),

  # This one appears only on a slide, so it is typed in from there and can only be
  # checked to the 4 decimals shown. Slide 6 calls it a p-value, but it is the
  # correlation r on all 94 rows.
  compare("Q1", "Slide 6 'P value' (really r)", "Slide 6", 0.1371, round(cor(excel_data$AGE, excel_data$INTAKE), 4))
) %>%
  mutate(
    # Relative gap, so very small p-values are judged fairly. 1e-8 allows only
    # for floating-point rounding.
    Relative_Diff = abs(R - Excel) / abs(Excel),
    Match = ifelse(Relative_Diff < 1e-8, "Yes", "No")
  )

cat("\n=== EXCEL vs R REPLICATION ===\n")
# Format each number on its own, so one tiny p-value doesn't force scientific
# notation on the whole column
show_number <- function(x) sapply(x, function(v) format(signif(v, 5)))
print(results %>%
        mutate(Excel = show_number(Excel), R = show_number(R)) %>%
        select(Question, Measure, Excel_Source, Excel, R, Match),
      row.names = FALSE)

cat("\nMatched:", sum(results$Match == "Yes"), "of", nrow(results), "\n")

# Stop before saving if anything fails to match, so a bad run can't replace a
# good results file
stopifnot(all(results$Match == "Yes"))

# Other "R check" values quoted in excel/EXCEL_METHODS.md ----------------------
# These have no stored Excel result to compare with, so they are only printed
scores_yes <- excel_data$INTAKE[excel_data$TORTURE == 1]
scores_no <- excel_data$INTAKE[excel_data$TORTURE == 0]

# Swap two neighboring scores (Analysis4 cells F63 and F64) and repeat Excel's
# Q2 test, to show that its p-value depends on row order
swapped <- scores_yes
swapped[c(61, 62)] <- swapped[c(62, 61)]
swapped_p <- t.test(average_to_end(swapped), average_to_end(scores_no))$p.value

cat("\n=== OTHER VALUES QUOTED IN THE LEDGER ===\n")
cat("Median of known ages:", median(raw$AGE, na.rm = TRUE), "\n")
cat("Variance of actual intake scores (torture / no torture):",
    round(var(scores_yes), 2), "/", round(var(scores_no), 2), "\n")
cat("Q2 p-value after swapping two rows:", round(swapped_p, 3), "\n")

# Save results -----------------------------------------------------------------
# 10 significant digits: enough to check, without digits that vary by computer
dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)
results %>%
  mutate(Excel = signif(Excel, 10), R = signif(R, 10)) %>%
  select(-Relative_Diff) %>%
  write.csv("output/tables/excel_replication.csv", row.names = FALSE)
cat("✓ Saved: output/tables/excel_replication.csv\n")
