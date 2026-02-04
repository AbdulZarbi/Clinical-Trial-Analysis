# ==============================================================================
# Clinical Trial Visualization Script
# ==============================================================================
# Author: Abdul Zarbi
# Date: February 2026
# Purpose: Create professional visualizations for all research questions
# Input: clinical_clean.rds
# Output: High-quality figures saved to outputs/figures/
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
clinical <- readRDS("data/clinical_clean.rds")

# Create output directory if it doesn't exist ----------------------------------
dir.create("outputs/figures", showWarnings = FALSE, recursive = TRUE)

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
    subtitle = "Pearson r = -0.14, p = 0.137 (Not Significant)",
    x = "Age (years)",
    y = "Psychological Distress Score at Intake",
    caption = "Note: Higher scores indicate greater distress"
  ) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(size = 11, color = "gray40"),
    axis.title = element_text(face = "bold")
  )

ggsave("outputs/figures/fig1_age_intake_correlation.png", fig1, 
       width = 8, height = 6, dpi = 300)
cat("✓ Saved: outputs/figures/fig1_age_intake_correlation.png\n")

# ==============================================================================
# FIGURE 2: Torture History vs. Intake Symptoms (Q2)
# ==============================================================================
cat("\n=== CREATING FIGURE 2: Torture History vs. Intake Symptoms ===\n")

# Calculate summary statistics for error bars
torture_summary <- clinical %>%
  group_by(TORTURE) %>%
  summarise(
    N = n(),
    Mean = mean(INTAKE, na.rm = TRUE),
    SD = sd(INTAKE, na.rm = TRUE),
    SE = SD / sqrt(N)
  )

fig2 <- ggplot(torture_summary, aes(x = TORTURE, y = Mean, fill = TORTURE)) +
  geom_bar(stat = "identity", width = 0.6, alpha = 0.8) +
  geom_errorbar(aes(ymin = Mean - SE, ymax = Mean + SE), 
                width = 0.2, size = 0.8) +
  geom_text(aes(label = paste0("n=", N)), 
            vjust = -0.5, size = 4, fontface = "bold") +
  scale_fill_manual(values = c("No" = colors_main[3], "Yes" = colors_main[2])) +
  labs(
    title = "Psychological Symptoms at Intake by Torture History",
    subtitle = "t-test: p = 0.176 (Not Significant)",
    x = "Torture History",
    y = "Mean Psychological Distress Score",
    caption = "Error bars represent ± 1 SE"
  ) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(size = 11, color = "gray40"),
    axis.title = element_text(face = "bold"),
    legend.position = "none"
  ) +
  ylim(0, max(torture_summary$Mean + torture_summary$SE) * 1.2)

ggsave("outputs/figures/fig2_torture_intake_comparison.png", fig2, 
       width = 8, height = 6, dpi = 300)
cat("✓ Saved: outputs/figures/fig2_torture_intake_comparison.png\n")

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
  geom_jitter(aes(color = Timepoint), width = 0.1, alpha = 0.5, size = 2) +
  stat_summary(fun = mean, geom = "point", shape = 23, size = 4, 
               fill = "black", color = "white", stroke = 1.5) +
  scale_fill_manual(values = c(colors_main[2], colors_main[4])) +
  scale_color_manual(values = c(colors_main[2], colors_main[4])) +
  labs(
    title = "Group 2 (New Intervention): Symptom Change Over Time",
    subtitle = "Paired t-test: p < 0.001 (Highly Significant), Cohen's d = 5.6",
    x = "",
    y = "Psychological Distress Score",
    caption = "Note: Lines connect individual participants; diamond = mean"
  ) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(size = 11, color = "gray40"),
    axis.title = element_text(face = "bold"),
    legend.position = "none"
  )

ggsave("outputs/figures/fig3_group2_prepost_comparison.png", fig3, 
       width = 8, height = 6, dpi = 300)
cat("✓ Saved: outputs/figures/fig3_group2_prepost_comparison.png\n")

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
                width = 0.2, size = 0.8) +
  geom_text(aes(label = paste0("n=", N)), 
            vjust = -0.5, size = 4, fontface = "bold") +
  scale_fill_manual(values = c("Established" = colors_main[1], "New" = colors_main[2])) +
  labs(
    title = "Symptom Improvement by Treatment Group",
    subtitle = "t-test: p = 0.252 (Not Significant) - Both interventions equally effective",
    x = "Treatment Group",
    y = "Mean Symptom Change\n(Higher = More Improvement)",
    caption = "Error bars represent ± 1 SE\nPositive values indicate symptom reduction"
  ) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(size = 11, color = "gray40"),
    axis.title = element_text(face = "bold"),
    legend.position = "none"
  ) +
  ylim(0, max(change_summary$Mean_Change + change_summary$SE) * 1.2)

ggsave("outputs/figures/fig4_intervention_comparison.png", fig4, 
       width = 8, height = 6, dpi = 300)
cat("✓ Saved: outputs/figures/fig4_intervention_comparison.png\n")

# ==============================================================================
# SUPPLEMENTARY FIGURE: Overall Distribution of Symptom Change
# ==============================================================================
cat("\n=== CREATING SUPPLEMENTARY FIGURE: Symptom Change Distribution ===\n")

fig_supp <- clinical %>%
  filter(!is.na(SYMPTOM_CHANGE)) %>%
  ggplot(aes(x = SYMPTOM_CHANGE, fill = GROUP)) +
  geom_histogram(bins = 20, alpha = 0.7, position = "identity") +
  geom_vline(xintercept = 0, linetype = "dashed", size = 1, color = "gray30") +
  scale_fill_manual(values = c("Established" = colors_main[1], "New" = colors_main[2])) +
  facet_wrap(~GROUP, ncol = 1) +
  labs(
    title = "Distribution of Symptom Change by Treatment Group",
    subtitle = "Positive values indicate improvement (symptom reduction)",
    x = "Symptom Change Score",
    y = "Frequency (Number of Participants)",
    fill = "Treatment Group"
  ) +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(size = 11, color = "gray40"),
    axis.title = element_text(face = "bold"),
    strip.text = element_text(face = "bold", size = 12),
    legend.position = "bottom"
  )

ggsave("outputs/figures/fig_supp_symptom_change_distribution.png", fig_supp, 
       width = 8, height = 8, dpi = 300)
cat("✓ Saved: outputs/figures/fig_supp_symptom_change_distribution.png\n")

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
  geom_jitter(width = 0.1, alpha = 0.3) +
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
    theme = theme(plot.title = element_text(face = "bold", size = 14))
  )

ggsave("outputs/figures/fig_demographics_summary.png", fig_demo, 
       width = 12, height = 4, dpi = 300)
cat("✓ Saved: outputs/figures/fig_demographics_summary.png\n")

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
cat("All figures saved to: outputs/figures/\n")
cat("Next step: Review figures and prepare final report\n")
cat("========================================\n")
