# ==============================================================================
# Clinical Trial Data Cleaning Script
# ==============================================================================
# Author: Abdul Zarbi
# Date: February 2026
# Purpose: Clean and prepare clinical trial data for statistical analysis
# Input: Clinical_Trial_Dataset.xlsx (Raw Data sheet)
# Output: clinical_clean.csv and clinical_clean.rds
# ==============================================================================

# Load required packages -------------------------------------------------------
library(readxl)
library(dplyr)
library(tidyr)

# Set working directory (adjust if needed) ------------------------------------
# setwd("~/Documents/GitHub/Clinical-Trial-Analysis")

# Load raw data ----------------------------------------------------------------
cat("\n=== LOADING RAW DATA ===\n")
clinical_raw <- read_excel("data/Clinical_Trial_Dataset.xlsx", sheet = "Raw Data")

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

# Data cleaning steps ----------------------------------------------------------
cat("\n=== CLEANING DATA ===\n")

clinical_clean <- clinical_raw %>%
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
    
    # Percent change in symptoms
    PERCENT_CHANGE = ((INTAKE - FUA) / INTAKE) * 100,
    
    # Clinical improvement indicator (>30% reduction is clinically meaningful)
    CLINICAL_IMPROVEMENT = ifelse(PERCENT_CHANGE >= 30, "Yes", "No"),
    CLINICAL_IMPROVEMENT = factor(CLINICAL_IMPROVEMENT)
  )

cat("✓ Converted categorical variables to factors\n")
cat("✓ Calculated symptom change variables\n")
cat("✓ Created clinical improvement indicator\n")

# Data quality report ----------------------------------------------------------
cat("\n=== DATA QUALITY REPORT ===\n")
cat("Total participants:", nrow(clinical_clean), "\n")
cat("Complete cases (no missing values):", sum(complete.cases(clinical_clean)), "\n")
cat("Missing AGE values:", sum(is.na(clinical_clean$AGE)), 
    "(", round(sum(is.na(clinical_clean$AGE))/nrow(clinical_clean)*100, 1), "%)\n")
cat("Missing GROUP values:", sum(is.na(clinical_clean$GROUP)), "\n")
cat("Missing FUA values:", sum(is.na(clinical_clean$FUA)), "\n")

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

# Save as RDS (preserves factors and data types)
saveRDS(clinical_clean, "data/clinical_clean.rds")
cat("✓ Saved as RDS: data/clinical_clean.rds\n")

# Save as CSV (for Excel/Tableau compatibility)
write.csv(clinical_clean, "data/clinical_clean.csv", row.names = FALSE)
cat("✓ Saved as CSV: data/clinical_clean.csv\n")

# Create a data dictionary -----------------------------------------------------
data_dictionary <- data.frame(
  Variable = c("ID", "GROUP", "GENDER", "AGE", "TORTURE", "INTAKE", "FUA", 
               "SYMPTOM_CHANGE", "PERCENT_CHANGE", "CLINICAL_IMPROVEMENT"),
  Description = c(
    "Unique participant identifier (1-100)",
    "Treatment group (Established = evidence-based, New = novel intervention)",
    "Participant gender",
    "Participant age in years",
    "History of torture (Yes/No)",
    "Psychological distress score at intake (baseline)",
    "Psychological distress score at 3-month follow-up",
    "Absolute change in symptoms (INTAKE - FUA); positive = improvement",
    "Percent change in symptoms; positive = improvement",
    "Clinical improvement indicator (≥30% reduction = Yes)"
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

write.csv(data_dictionary, "data/data_dictionary.csv", row.names = FALSE)
cat("✓ Created data dictionary: data/data_dictionary.csv\n")

# Final message ----------------------------------------------------------------
cat("\n========================================\n")
cat("✓ DATA CLEANING COMPLETE!\n")
cat("========================================\n")
cat("Next steps:\n")
cat("1. Run 02_exploratory_analysis.R for descriptive statistics\n")
cat("2. Run 03_statistical_tests.R for hypothesis testing\n")
cat("3. Run 04_visualizations.R to create figures\n")
cat("========================================\n")
