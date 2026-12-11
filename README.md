# Clinical Trial Analysis: Checking My Excel Work in R

Years ago, for a job interview exercise, I used Excel to analyze a simulated clinical trial comparing two treatments for war survivors. How accurate was that work? I rebuilt it in R to find out.

The arithmetic held up: R reproduced all 28 Excel numbers I checked. The methods held up less well. The corrected analysis agrees with 3 of my 4 conclusions, but only one of those came from a suitable test. The other one, question 3, was backwards: my speaker notes said the new treatment group got worse, when its symptoms had clearly improved.

Tools: R (dplyr, tidyr, readxl; ggplot2 + patchwork for figures) · R Markdown · RStudio · Excel (pivot tables, Analysis ToolPak) · PowerPoint · Git/GitHub

<img src="output/figures/fig3_group2_prepost_comparison.png" width="600" alt="Group 2 symptom scores at intake and at the 3-month follow-up">

*The result my notes described backwards. Lower scores are healthier, and 39 of the 41 people in the new treatment group with both scores improved. The data is simulated.*

## Excel vs R

| Question | Excel | Corrected R | Same conclusion? | What was wrong in Excel |
|---|---|---|---|---|
| 1. Is age related to symptoms at intake? | r = 0.146, no p-value | r = 0.156, p = 0.201 | Yes: no significant link | The correlation was never tested, 26 blank ages had been filled in, and a slide labels a correlation as a p-value |
| 2. Is torture history related to symptoms at intake? | p = 0.176 | p = 0.097 | Yes: no significant difference | The t-test compared averages of the scores, not the scores |
| 3. Did Group 2 (new treatment) improve? | 5.58 points, p < 0.001 | 5.76 points, p < 0.001 | **No: direction reversed** | Speaker notes say symptoms got worse; the test should have been paired, and 2 blank scores had been filled in |
| 4. Did the two treatments differ? | p = 0.252 | p = 0.201 | Yes: no significant difference | The type of test was right, but 4 blank scores had been filled in, and my notes suggested similar effects, which this test can't show |

Excel kept 94 participants and R keeps 95: Excel deleted one person whose follow-up score was above the scale, and R removed only that score. Each R test includes only the people with the data it needs.

**My Excel answer to question 2 matched by luck.** A t-test should not depend on the order of the rows, but my Excel version did. When I put the rows in 5,000 random orders, it gave p < 0.05, the opposite conclusion, about 90% of the time.

Full comparison: [Excel and R results side by side](output/tables/excel_vs_r_numbers.csv), [all 28 numbers I checked](output/tables/excel_replication.csv), [the effect of each correction](output/tables/excel_vs_r_steps.csv), and [a sheet-by-sheet record of the Excel work](excel/EXCEL_METHODS.md).

## Key findings from the corrected analysis

1. **The new treatment group improved.** Symptoms fell by 5.76 points on average, from 11.39 to 5.63 on a 0–20 scale (95% CI 4.79 to 6.72, paired t-test, p < 0.001, n = 41). The effect is large (Cohen's d_z = 1.89). The trial has no untreated group, so some of this could be natural recovery or regression to the mean (extreme scores tend to move toward the average).
2. **No difference between the treatments was detected.** The established treatment group improved by 4.76 points and the new one by 5.76. The difference of −1.00 points (established minus new) has a 95% CI of −2.55 to 0.54 (Welch t-test, p = 0.201, n = 49 and 41). This does not prove that the treatments work equally well.
3. **Age and torture history showed no significant link to symptoms at intake.** For age, r = 0.16 (p = 0.201, n = 69). People with a torture history scored 1.15 points higher (95% CI −0.21 to 2.51, p = 0.097, n = 65 and 30).
4. **The conclusions held up.** I ran 10 more checks, such as rank-based tests and adjusting for intake score and torture history. [None changed a conclusion](output/tables/robustness_checks.csv), although which treatment looks slightly better depends on whether you compare means or medians.

| Treatment comparison | Torture history and intake symptoms |
|---|---|
| ![Mean symptom improvement by treatment group](output/figures/fig4_intervention_comparison.png) | ![Mean intake symptoms by torture history](output/figures/fig2_torture_intake_comparison.png) |

## What I learned

- **Matching numbers do not prove a right answer.** R matches every Excel number I checked, including those from a test that was not valid.
- **Check the direction, not only the p-value.** The p-value for question 3 was tiny, but my notes still described the change backwards.
- **Make every step visible.** The averages behind question 2 sat in a helper column, where it was easy to miss that each row averaged a different set of scores.

## Data

A simulated randomized trial of 100 war survivors, provided with the interview exercise. It describes no real people.

- **One row per participant**, with treatment group, gender, age, torture history, and a psychological distress score (0–20, lower is healthier) at intake and three months after treatment ended.
- **Group 1** received an established treatment and **Group 2** a new one.
- **5 people were excluded** because their treatment group was missing or invalid, which leaves 95 (51 in Group 1, 44 in Group 2). They are listed in the [exclusions log](output/tables/exclusions_log.csv).
- **One follow-up score of 21** is above the 0–20 scale, so it was set to missing.
- **Missing values were not filled in** for the main analysis: 26 ages, and 5 follow-up scores including the 21.

## How to reproduce

1. Clone the repo and open `Clinical-Trial-Analysis.Rproj` in RStudio. Tested with R 4.4.1.
2. Install the packages once:
   ```r
   install.packages(c("readxl", "dplyr", "tidyr", "ggplot2", "scales",
                      "patchwork", "knitr", "rmarkdown"))
   ```
3. Open each script in `scripts/` in order and click **Source**.
4. For the full write-up, open `reports/analysis_report.Rmd` and click **Knit**.

| Step | Script | What it does |
|---|---|---|
| 1 | `01_data_cleaning.R` | Reads the raw data from the workbook, removes invalid rows and logs every exclusion |
| 2 | `02_statistical_tests.R` | Answers the four questions and runs the 10 extra checks |
| 3 | `03_visualizations.R` | Draws the figures, with subtitles built from the saved results |
| 4 | `04_excel_replication.R` | Repeats the Excel analysis step by step and checks 28 numbers against it |
| 5 | `05_compare_excel_vs_r.R` | Builds the Excel vs R tables |

## Repository layout

```
excel/           original workbook, original and corrected slides, EXCEL_METHODS.md
scripts/         numbered R steps, 01 to 05
data/clean/      cleaned data and data dictionary
output/tables/   results tables
output/figures/  figures
reports/         full report (R Markdown)
```

The [corrected slides](excel/Key_Findings_Presentation_Corrected.pptx) match the results on this page and note the main changes. The [original slides](excel/Key_Findings_Presentation.pptx) and [workbook](excel/Clinical_Trial_Dataset.xlsx) are kept for comparison and still contain the errors described above.

## Limitations

- The data is simulated, so this shows methods, not clinical evidence.
- The sample is small. A modest difference between the treatments could easily go undetected.
- Torture history was unbalanced: 53% of Group 1 and 86% of Group 2. Adjusting for it did not change the conclusion.
- Follow-up was only three months, and factors such as income, social support and other health conditions were not recorded.

## License

Code: [MIT](LICENSE). The simulated dataset is included so the results can be reproduced.
