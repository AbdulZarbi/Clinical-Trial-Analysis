# ==============================================================================
# Clinical Trial Data Cleaning Script
# ==============================================================================
# Author: Abdul Zarbi
# Date: February 2026 (fixed December 2026)
# Purpose: Clean and prepare clinical trial data for statistical analysis
# Input: Clinical_Trial_Dataset.xlsx (Raw Data sheet)
# Output: clinical_clean.csv and clinical_clean.rds,
#         output/tables/exclusions_log.csv (rows removed and why)
# ==============================================================================

# Load required packages -------------------------------------------------------
library(readxl)
library(dplyr)
library(tidyr)

# Set working directory (adjust if needed) ------------------------------------
# setwd("~/Documents/GitHub/Clinical-Trial-Analysis")

# Load raw data ----------------------------------------------------------------
cat("\n=== LOADING RAW DATA ===\n")
# The workbook holds both the raw data and the original Excel analysis
clinical_raw <- read_excel("excel/Clinical_Trial_Dataset.xlsx", sheet = "Raw Data")

cat("Original dataset dimensions:", nrow(clinical_raw), "rows x", ncol(clinical_raw), "columns\n")
cat("Column names:", paste(colnames(clinical_raw), collapse = ", "), "\n")

# Initial data inspection ------------------------------------------------------
cat("\n=== INITIAL DATA INSPECTION ===\n")
cat("Data structure:\n")
str(clinical_raw)

cat("\n\nMissing values:\n")
missing_summary <- sapply(clinical_raw, function(x) sum(is.na(x)))
missing_pct <- round((missing_summary / nrow(clinical_raw)) * 100, 1)
missing_df <- data.frame(
  Variable = names(missing_summary),
  Missing_Count = missing_summary,
  Missing_Percent = missing_pct
)
print(missing_df)

# Guard: one row per participant
stopifnot(!any(duplicated(clinical_raw$ID)))

# Exclude rows with no valid treatment arm -------------------------------------
# GROUP must be 1 or 2. Rows with GROUP missing (IDs 37, 60, 85) or GROUP = 3
# (IDs 45, 46) can't be placed in either arm, so they are dropped and logged.
# This matches the five rows removed in the Excel "Clean data" sheet.
# Note: NA %in% c(1, 2) is FALSE, so this one test catches missing GROUP too.
exclusions <- clinical_raw %>%
  filter(!GROUP %in% c(1, 2)) %>%
  mutate(REASON = ifelse(is.na(GROUP), "GROUP missing",
                         paste0("GROUP = ", GROUP, " (not a valid arm)")))

cat("\nRows excluded (no valid treatment arm):", nrow(exclusions), "\n")
print(as.data.frame(exclusions[, c("ID", "GROUP", "INTAKE", "FUA", "REASON")]))

dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)
write.csv(exclusions, "output/tables/exclusions_log.csv", row.names = FALSE)

# Range check on scores --------------------------------------------------------
# Codebook sheet: INTAKE and FUA are scored on a 0-20 scale. A value outside
# that range can't be a real score, so only that value is set to NA (the rest
# of the row is kept) and logged. Found: ID 75, FUA = 21 (decision confirmed
# 2026-12-09; keeping the 21 is reported as a sensitivity check).
out_of_range <- clinical_raw %>%
  filter(GROUP %in% c(1, 2)) %>%
  pivot_longer(c(INTAKE, FUA), names_to = "VARIABLE", values_to = "VALUE") %>%
  filter(!is.na(VALUE) & !between(VALUE, 0, 20)) %>%
  select(ID, VARIABLE, VALUE) %>%
  mutate(ACTION = "Set to NA (codebook range is 0-20)")

cat("\nScores outside the 0-20 range:", nrow(out_of_range), "\n")
print(as.data.frame(out_of_range))
write.csv(out_of_range, "output/tables/out_of_range_log.csv", row.names = FALSE)

# Data cleaning steps ----------------------------------------------------------
cat("\n=== CLEANING DATA ===\n")

clinical_clean <- clinical_raw %>%
  # Step 0: Keep only rows with a valid arm (original IDs are kept for traceability)
  filter(GROUP %in% c(1, 2)) %>%

  # Step 0b: Blank out-of-range scores (logged above). between() on NA gives NA,
  # so missing scores stay missing
  mutate(
    INTAKE = if_else(between(INTAKE, 0, 20), INTAKE, NA_real_),
    FUA = if_else(between(FUA, 0, 20), FUA, NA_real_)
  ) %>%

  # Step 1: Convert GROUP to factor with descriptive labels
  mutate(
    GROUP = factor(GROUP, 
                   levels = c(1, 2),
                   labels = c("Established", "New"))
  ) %>%
  
  # Step 2: Convert GENDER to factor with clear labels
  mutate(
    GENDER = factor(GENDER,
                    levels = c("m", "w"),
                    labels = c("Male", "Female"))
  ) %>%
  
  # Step 3: Convert TORTURE to factor
  mutate(
    TORTURE = factor(TORTURE,
                     levels = c(0, 1),
                     labels = c("No", "Yes"))
  ) %>%
  
  # Step 4: Calculate derived variables
  mutate(
    # Absolute symptom change (positive = improvement)
    SYMPTOM_CHANGE = INTAKE - FUA,
    
    # Percent change in symptoms. Undefined when INTAKE = 0 (IDs 11 and 49),
    # so set to NA instead of dividing by zero (which gives -Inf or NaN)
    PERCENT_CHANGE = if_else(INTAKE > 0, (INTAKE - FUA) / INTAKE * 100, NA_real_),

    # Clinical improvement indicator: >= 30% reduction.
    # ASSUMPTION: the 30% cut-off is our choice, not defined by the study.
    CLINICAL_IMPROVEMENT = factor(ifelse(PERCENT_CHANGE >= 30, "Yes", "No"),
                                  levels = c("No", "Yes"))
  )

# Guards: every raw row is either kept or logged as excluded, and all
# remaining scores are inside the codebook range
stopifnot(nrow(clinical_clean) + nrow(exclusions) == nrow(clinical_raw))
stopifnot(all(between(na.omit(c(clinical_clean$INTAKE, clinical_clean$FUA)), 0, 20)))

cat("✓ Excluded", nrow(exclusions), "rows with no valid treatment arm\n")
cat("✓ Converted categorical variables to factors\n")
cat("✓ Calculated symptom change variables\n")
cat("✓ Created clinical improvement indicator\n")

# Data quality report ----------------------------------------------------------
cat("\n=== DATA QUALITY REPORT ===\n")
cat("Participants in raw data:", nrow(clinical_raw), "\n")
cat("Participants kept:", nrow(clinical_clean), "\n")
# Count complete cases on the 7 original columns only (derived columns add their own NAs)
cat("Complete cases (no missing values):",
    sum(complete.cases(clinical_clean[, names(clinical_raw)])), "\n")
cat("Missing AGE values:", sum(is.na(clinical_clean$AGE)),
    "(", round(sum(is.na(clinical_clean$AGE))/nrow(clinical_clean)*100, 1), "%)\n")
cat("Missing FUA values:", sum(is.na(clinical_clean$FUA)), "\n")
cat("INTAKE = 0 (kept, but percent change is NA):",
    paste(clinical_clean$ID[clinical_clean$INTAKE == 0], collapse = ", "), "\n")

# Summary statistics by group --------------------------------------------------
cat("\n=== SUMMARY STATISTICS BY GROUP ===\n")

# Group sizes
cat("\nGroup Distribution:\n")
print(table(clinical_clean$GROUP, useNA = "ifany"))

# Gender distribution by group
cat("\nGender Distribution by Group:\n")
print(table(clinical_clean$GROUP, clinical_clean$GENDER, useNA = "ifany"))

# Torture history by group
cat("\nTorture History by Group:\n")
print(table(clinical_clean$GROUP, clinical_clean$TORTURE, useNA = "ifany"))

# Age statistics by group
cat("\nAge Statistics by Group:\n")
age_summary <- clinical_clean %>%
  group_by(GROUP) %>%
  summarise(
    N = sum(!is.na(AGE)),
    Mean = round(mean(AGE, na.rm = TRUE), 1),
    SD = round(sd(AGE, na.rm = TRUE), 1),
    Min = min(AGE, na.rm = TRUE),
    Max = max(AGE, na.rm = TRUE)
  )
print(age_summary)

# Symptom scores by group
cat("\nIntake Symptoms by Group:\n")
intake_summary <- clinical_clean %>%
  group_by(GROUP) %>%
  summarise(
    N = n(),
    Mean = round(mean(INTAKE, na.rm = TRUE), 2),
    SD = round(sd(INTAKE, na.rm = TRUE), 2),
    Min = min(INTAKE, na.rm = TRUE),
    Max = max(INTAKE, na.rm = TRUE)
  )
print(intake_summary)

cat("\nFollow-up Symptoms by Group:\n")
fua_summary <- clinical_clean %>%
  group_by(GROUP) %>%
  summarise(
    N = sum(!is.na(FUA)),
    Mean = round(mean(FUA, na.rm = TRUE), 2),
    SD = round(sd(FUA, na.rm = TRUE), 2),
    Min = min(FUA, na.rm = TRUE),
    Max = max(FUA, na.rm = TRUE)
  )
print(fua_summary)

# Save cleaned data ------------------------------------------------------------
cat("\n=== SAVING CLEANED DATA ===\n")

dir.create("data/clean", showWarnings = FALSE, recursive = TRUE)

# Save as RDS (preserves factors and data types)
saveRDS(clinical_clean, "data/clean/clinical_clean.rds")
cat("✓ Saved as RDS: data/clean/clinical_clean.rds\n")

# Save as CSV (for Excel/Tableau compatibility)
write.csv(clinical_clean, "data/clean/clinical_clean.csv", row.names = FALSE)
cat("✓ Saved as CSV: data/clean/clinical_clean.csv\n")

# Create a data dictionary -----------------------------------------------------
data_dictionary <- data.frame(
  Variable = c("ID", "GROUP", "GENDER", "AGE", "TORTURE", "INTAKE", "FUA", 
               "SYMPTOM_CHANGE", "PERCENT_CHANGE", "CLINICAL_IMPROVEMENT"),
  Description = c(
    "Unique participant identifier (original raw IDs, 1-100, with 5 excluded)",
    "Treatment group (Established = evidence-based, New = novel intervention)",
    "Participant gender",
    "Participant age in years",
    "History of torture (Yes/No)",
    "Psychological distress score at intake (baseline)",
    "Psychological distress score at 3-month follow-up",
    "Absolute change in symptoms (INTAKE - FUA); positive = improvement",
    "Percent change in symptoms; positive = improvement; NA when INTAKE = 0",
    "Clinical improvement indicator (≥30% reduction = Yes; assumed cut-off)"
  ),
  Type = c("Integer", "Factor", "Factor", "Numeric", "Factor", "Numeric", "Numeric",
           "Numeric", "Numeric", "Factor"),
  Values = c(
    "1-100",
    "Established, New",
    "Male, Female",
    "Continuous",
    "No, Yes",
    "Higher = more distress",
    "Higher = more distress",
    "Higher = more improvement",
    "Higher = more improvement",
    "Yes, No"
  )
)

write.csv(data_dictionary, "data/clean/data_dictionary.csv", row.names = FALSE)
cat("✓ Created data dictionary: data/clean/data_dictionary.csv\n")

# Final message ----------------------------------------------------------------
cat("\n========================================\n")
cat("✓ DATA CLEANING COMPLETE!\n")
cat("========================================\n")
cat("Next steps:\n")
cat("1. Run scripts/02_statistical_tests.R for hypothesis testing\n")
cat("2. Run scripts/03_visualizations.R to create figures\n")
cat("========================================\n")
