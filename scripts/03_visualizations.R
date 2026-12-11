# ==============================================================================
# Clinical Trial Visualization Script
# ==============================================================================
# Author: Abdul Zarbi
# Date: February 2026 (fixed December 2026)
# Purpose: Create professional visualizations for all research questions
# Input: clinical_clean.rds + result tables from 02_statistical_tests.R
# Output: High-quality figures saved to output/figures/
# ==============================================================================

# Load required packages -------------------------------------------------------
library(ggplot2)
library(dplyr)
library(tidyr)
library(scales)

# Set theme for all plots ------------------------------------------------------
theme_set(theme_minimal(base_size = 12))

# Custom color palette
colors_main <- c("#2C3E50", "#E74C3C", "#3498DB", "#2ECC71")

# Load cleaned data ------------------------------------------------------------
cat("\n=== LOADING CLEANED DATA ===\n")
clinical <- readRDS("data/clean/clinical_clean.rds")

# Load test results ------------------------------------------------------------
# Subtitles are built from the tables 02_statistical_tests.R wrote, so a figure
# can never show a number that differs from the analysis. Run 02 first.
q1 <- read.csv("output/tables/q1_age_intake_correlation.csv")
q2 <- read.csv("output/tables/q2_torture_intake_ttest.csv")
q3 <- read.csv("output/tables/q3_group2_paired_ttest.csv")
q4 <- read.csv("output/tables/q4_intervention_comparison.csv")

p_text <- function(p) ifelse(p < 0.001, "p < 0.001", sprintf("p = %.3f", p))
sig_text <- function(p) ifelse(p < 0.05, "significant", "not significant")

# Create output directory if it doesn't exist ----------------------------------
dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)

# ==============================================================================
# FIGURE 1: Age vs. Intake Symptoms (Q1)
# ==============================================================================
cat("\n=== CREATING FIGURE 1: Age vs. Intake Symptoms ===\n")

fig1 <- clinical %>%
  filter(!is.na(AGE) & !is.na(INTAKE)) %>%
  ggplot(aes(x = AGE, y = INTAKE)) +
  geom_point(alpha = 0.6, size = 3, color = colors_main[1]) +
  geom_smooth(method = "lm", se = TRUE, color = colors_main[2], fill = colors_main[2], alpha = 0.2) +
  labs(
    title = "Relationship Between Age and Psychological Symptoms at Intake",
    subtitle = sprintf("Pearson r = %.2f, %s (%s), n = %d with known age",
                       q1$Correlation, p_text(q1$P_Value), sig_text(q1$P_Value),
                       q1$Sample_Size),
    x = "Age (years)",
    y = "Psychological Distress Score at Intake",
    caption = "Note: Higher scores indicate greater distress\nSource: simulated trial data"
  ) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(size = 11, color = "gray40"),
    axis.title = element_text(face = "bold")
  )

ggsave("output/figures/fig1_age_intake_correlation.png", fig1, 
       width = 8, height = 6, dpi = 300, bg = "white")
cat("✓ Saved: output/figures/fig1_age_intake_correlation.png\n")

# ==============================================================================
# FIGURE 2: Torture History vs. Intake Symptoms (Q2)
# ==============================================================================
cat("\n=== CREATING FIGURE 2: Torture History vs. Intake Symptoms ===\n")

# Calculate summary statistics for error bars
torture_summary <- clinical %>%
  filter(!is.na(TORTURE) & !is.na(INTAKE)) %>%
  group_by(TORTURE) %>%
  summarise(
    N = n(),
    Mean = mean(INTAKE),
    SD = sd(INTAKE),
    SE = SD / sqrt(N)
  )

fig2 <- ggplot(torture_summary, aes(x = TORTURE, y = Mean, fill = TORTURE)) +
  geom_bar(stat = "identity", width = 0.6, alpha = 0.8) +
  geom_errorbar(aes(ymin = Mean - SE, ymax = Mean + SE),
                width = 0.2, linewidth = 0.8) +
  # Place the n= label above the error bar, not on top of it
  geom_text(aes(y = Mean + SE, label = paste0("n=", N)),
            vjust = -0.8, size = 4, fontface = "bold") +
  scale_fill_manual(values = c("No" = colors_main[3], "Yes" = colors_main[2])) +
  labs(
    title = "Psychological Symptoms at Intake by Torture History",
    subtitle = sprintf("Welch t-test: %s (%s), Cohen's d = %.2f",
                       p_text(q2$P_Value), sig_text(q2$P_Value), q2$Cohens_d),
    x = "Torture History",
    y = "Mean Psychological Distress Score",
    # Plain "+/-": the PNG device can't draw the ± symbol and prints ".."
    caption = "Error bars show mean +/- 1 SE\nSource: simulated trial data"
  ) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(size = 11, color = "gray40"),
    axis.title = element_text(face = "bold"),
    legend.position = "none"
  ) +
  ylim(0, max(torture_summary$Mean + torture_summary$SE) * 1.2)

ggsave("output/figures/fig2_torture_intake_comparison.png", fig2, 
       width = 8, height = 6, dpi = 300, bg = "white")
cat("✓ Saved: output/figures/fig2_torture_intake_comparison.png\n")

# ==============================================================================
# FIGURE 3: Group 2 Pre-Post Comparison (Q3)
# ==============================================================================
cat("\n=== CREATING FIGURE 3: Group 2 Symptom Change ===\n")

# Prepare data for paired comparison
group2_data <- clinical %>%
  filter(GROUP == "New" & !is.na(INTAKE) & !is.na(FUA)) %>%
  select(ID, INTAKE, FUA) %>%
  pivot_longer(cols = c(INTAKE, FUA), 
               names_to = "Timepoint", 
               values_to = "Score") %>%
  mutate(Timepoint = factor(Timepoint, 
                            levels = c("INTAKE", "FUA"),
                            labels = c("Intake (Baseline)", "3-Month Follow-Up")))

# Calculate means for annotation
group2_means <- group2_data %>%
  group_by(Timepoint) %>%
  summarise(Mean = mean(Score))

fig3 <- ggplot(group2_data, aes(x = Timepoint, y = Score)) +
  geom_line(aes(group = ID), alpha = 0.2, color = "gray50") +
  geom_boxplot(aes(fill = Timepoint), alpha = 0.6, width = 0.4, outlier.shape = NA) +
  # Fixed seed so the jitter (and the PNG) is identical on every run
  geom_jitter(aes(color = Timepoint), alpha = 0.5, size = 2,
              position = position_jitter(width = 0.1, height = 0, seed = 1)) +
  stat_summary(fun = mean, geom = "point", shape = 23, size = 4,
               fill = "black", color = "white", stroke = 1.5) +
  # Red vs blue instead of red vs green, which colorblind readers can't separate
  scale_fill_manual(values = c(colors_main[2], colors_main[3])) +
  scale_color_manual(values = c(colors_main[2], colors_main[3])) +
  labs(
    title = "Group 2 (New Intervention): Symptom Change Over Time",
    subtitle = sprintf("Paired t-test: %s (%s), Cohen's d_z = %.2f, n = %d",
                       p_text(q3$P_Value), sig_text(q3$P_Value), q3$Cohens_dz,
                       q3$Sample_Size),
    x = "",
    y = "Psychological Distress Score",
    caption = "Note: Lines connect individual participants; diamond = mean\nSource: simulated trial data"
  ) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(size = 11, color = "gray40"),
    axis.title = element_text(face = "bold"),
    legend.position = "none"
  )

ggsave("output/figures/fig3_group2_prepost_comparison.png", fig3, 
       width = 8, height = 6, dpi = 300, bg = "white")
cat("✓ Saved: output/figures/fig3_group2_prepost_comparison.png\n")

# ==============================================================================
# FIGURE 4: Intervention Effectiveness Comparison (Q4)
# ==============================================================================
cat("\n=== CREATING FIGURE 4: Intervention Comparison ===\n")

# Calculate symptom change summary
change_summary <- clinical %>%
  filter(!is.na(SYMPTOM_CHANGE)) %>%
  group_by(GROUP) %>%
  summarise(
    N = n(),
    Mean_Change = mean(SYMPTOM_CHANGE),
    SD = sd(SYMPTOM_CHANGE),
    SE = SD / sqrt(N)
  )

fig4 <- ggplot(change_summary, aes(x = GROUP, y = Mean_Change, fill = GROUP)) +
  geom_bar(stat = "identity", width = 0.6, alpha = 0.8) +
  geom_errorbar(aes(ymin = Mean_Change - SE, ymax = Mean_Change + SE),
                width = 0.2, linewidth = 0.8) +
  geom_text(aes(y = Mean_Change + SE, label = paste0("n=", N)),
            vjust = -0.8, size = 4, fontface = "bold") +
  scale_fill_manual(values = c("Established" = colors_main[1], "New" = colors_main[2])) +
  labs(
    title = "Symptom Improvement by Treatment Group",
    # "Not significant" is not "equally effective", so show the CI instead
    subtitle = sprintf("Welch t-test: %s (%s); Established - New = %.2f points, 95%% CI %.2f to %.2f",
                       p_text(q4$P_Value), sig_text(q4$P_Value), q4$Mean_Diff,
                       q4$CI_Lower, q4$CI_Upper),
    x = "Treatment Group",
    y = "Mean Symptom Change\n(Higher = More Improvement)",
    caption = "Error bars show mean +/- 1 SE\nPositive values indicate symptom reduction\nSource: simulated trial data"
  ) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(size = 11, color = "gray40"),
    axis.title = element_text(face = "bold"),
    legend.position = "none"
  ) +
  ylim(0, max(change_summary$Mean_Change + change_summary$SE) * 1.2)

ggsave("output/figures/fig4_intervention_comparison.png", fig4, 
       width = 8, height = 6, dpi = 300, bg = "white")
cat("✓ Saved: output/figures/fig4_intervention_comparison.png\n")

# ==============================================================================
# SUPPLEMENTARY FIGURE: Overall Distribution of Symptom Change
# ==============================================================================
cat("\n=== CREATING SUPPLEMENTARY FIGURE: Symptom Change Distribution ===\n")

fig_supp <- clinical %>%
  filter(!is.na(SYMPTOM_CHANGE)) %>%
  ggplot(aes(x = SYMPTOM_CHANGE, fill = GROUP)) +
  geom_histogram(bins = 20, alpha = 0.7, position = "identity") +
  geom_vline(xintercept = 0, linetype = "dashed", linewidth = 1, color = "gray30") +
  scale_fill_manual(values = c("Established" = colors_main[1], "New" = colors_main[2])) +
  facet_wrap(~GROUP, ncol = 1) +
  labs(
    title = "Distribution of Symptom Change by Treatment Group",
    subtitle = "Positive values indicate improvement (symptom reduction)",
    x = "Symptom Change Score",
    y = "Frequency (Number of Participants)",
    fill = "Treatment Group",
    caption = "Source: simulated trial data"
  ) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(size = 11, color = "gray40"),
    axis.title = element_text(face = "bold"),
    strip.text = element_text(face = "bold", size = 12),
    legend.position = "bottom"
  )

ggsave("output/figures/fig_supp_symptom_change_distribution.png", fig_supp, 
       width = 8, height = 8, dpi = 300, bg = "white")
cat("✓ Saved: output/figures/fig_supp_symptom_change_distribution.png\n")

# ==============================================================================
# COMBINED DEMOGRAPHICS FIGURE
# ==============================================================================
cat("\n=== CREATING DEMOGRAPHICS SUMMARY FIGURE ===\n")

# Gender distribution
p1 <- clinical %>%
  count(GROUP, GENDER) %>%
  ggplot(aes(x = GROUP, y = n, fill = GENDER)) +
  geom_bar(stat = "identity", position = "dodge", alpha = 0.8) +
  scale_fill_manual(values = c("Male" = colors_main[3], "Female" = colors_main[2])) +
  labs(title = "Gender Distribution by Group",
       x = "Treatment Group", y = "Count", fill = "Gender") +
  theme(legend.position = "bottom")

# Age distribution
p2 <- clinical %>%
  filter(!is.na(AGE)) %>%
  ggplot(aes(x = GROUP, y = AGE, fill = GROUP)) +
  geom_boxplot(alpha = 0.8) +
  # height = 0: spread points sideways only, so values are not shifted
  geom_jitter(alpha = 0.3, position = position_jitter(width = 0.1, height = 0, seed = 1)) +
  scale_fill_manual(values = c("Established" = colors_main[1], "New" = colors_main[2])) +
  labs(title = "Age Distribution by Group",
       x = "Treatment Group", y = "Age (years)") +
  theme(legend.position = "none")

# Torture history
p3 <- clinical %>%
  count(GROUP, TORTURE) %>%
  ggplot(aes(x = GROUP, y = n, fill = TORTURE)) +
  geom_bar(stat = "identity", position = "dodge", alpha = 0.8) +
  scale_fill_manual(values = c("No" = colors_main[3], "Yes" = colors_main[2])) +
  labs(title = "Torture History by Group",
       x = "Treatment Group", y = "Count", fill = "Torture") +
  theme(legend.position = "bottom")

# Combine using patchwork (if available) or save separately
library(patchwork)
fig_demo <- (p1 + p2 + p3) + 
  plot_annotation(
    title = "Demographic Characteristics by Treatment Group",
    caption = "Source: simulated trial data",
    theme = theme(plot.title = element_text(face = "bold", size = 14))
  )

ggsave("output/figures/fig_demographics_summary.png", fig_demo, 
       width = 12, height = 4, dpi = 300, bg = "white")
cat("✓ Saved: output/figures/fig_demographics_summary.png\n")

# Final message ----------------------------------------------------------------
cat("\n========================================\n")
cat("✓ ALL VISUALIZATIONS COMPLETE!\n")
cat("========================================\n")
cat("Created 6 high-quality figures:\n")
cat("  1. Age vs. Intake correlation\n")
cat("  2. Torture history comparison\n")
cat("  3. Group 2 pre-post analysis\n")
cat("  4. Intervention effectiveness comparison\n")
cat("  5. Symptom change distribution\n")
cat("  6. Demographics summary\n\n")
cat("All figures saved to: output/figures/\n")
cat("Next step: Review figures and prepare final report\n")
cat("========================================\n")
