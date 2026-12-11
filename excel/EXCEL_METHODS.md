# Excel Methods Ledger

This file records exactly what the original Excel analysis did, sheet by sheet: every cleaning step, formula and result. It is the baseline for the Excel vs R comparison. The R script `scripts/04_excel_replication.R` copies these choices and reproduces the main results.

- **Workbook:** `excel/Clinical_Trial_Dataset.xlsx` · **Slides:** `excel/Key_Findings_Presentation.pptx`
- **Data:** simulated (imaginary) randomized trial provided with a job interview exercise; 100 participants, 7 variables
- **How this was compiled:** formulas, stored results and Analysis ToolPak output (which Excel saves as plain numbers, not formulas) were read directly from the workbook file (December 2026). Numbers are quoted as Excel stored them, rounded for display. Cell references are included so readers can check each one. Values marked "R check" have no stored result in the workbook and were calculated in R from the workbook's own data.

---

## 1. Workbook map

| Sheet | Purpose | Participants |
|---|---|---|
| Raw Data | Original data, unchanged | 100 |
| Missing Values | Counts blank cells; notes which rows to delete | 100 |
| Clean data | Invalid rows removed, missing values filled in | 95 |
| key cherctristic of data | Descriptive statistics for AGE; gender recoded 1/2 | 94 |
| Demo-Data | Pivot tables for the sample description (slide 4) | 95 |
| Data | Analysis copy; source for the Q1 and Q2 correlations; also holds unused t-tests (see section 5) | 94 |
| Analysis1 | Q1 and Q2: correlations, scatter plot, bar chart | 94 (correlations use 93) |
| Analysis2 | Q3: Group 2 intake vs follow-up | 43 |
| Analysis3 | Q4: change scores by group, t-test, box plots | 94 |
| Analysis4 | Q2: t-test on averages of intake scores, by torture history | 94 |
| Codebook | Variable definitions; both scores on a 0–20 scale | n/a |

---

## 2. Data preparation

| Step | What Excel did | Where | Count |
|---|---|---|---|
| 1. Count blanks | `COUNTBLANK` per row (column H) and per column (row 102) | Missing Values | 35 blank cells: GROUP 3, AGE 28, FUA 4 |
| 2. Remove invalid groups | Deleted IDs 37, 60, 85 (GROUP blank) and 45, 46 (GROUP = 3, "could be data collection error") | Missing Values → Clean data | 100 → 95 |
| 3. Fill missing AGE | Replaced every blank age with **47**, the rounded value of `AVERAGE(D2:D101)` = 47.26. That mean uses all 72 known ages, including rows that were later deleted. A note on the sheet (A108:B108) says the median was used, but 47 is the rounded mean; the median of the known ages is 45.5 (R check) | Missing Values D104 → Clean data | 26 participants |
| 4. Fill missing FUA | Replaced every blank follow-up score with **8**. Source: `MODE(G2:G101)` = 8 | Missing Values G104 → Clean data | 4 participants (IDs 22, 32, 70, 81) |
| 5. Remove an outlier | Deleted ID 75 (FUA = 21, "could be an outlier and cannot be explained by valid reason"). A score of 21 is also above the codebook's 0–20 scale. The note is on the Missing Values sheet, but ID 75 stays in Clean data and Demo-Data. It first disappears on the Data sheet | Data | 95 → 94 |
| 6. Renumber IDs | The main data block on Data and all later sheets numbers participants 1–94. The original IDs survive only in copies of the data on Analysis2 (B104:B146) and Analysis3 (J3:J53, S3:S45) | Data onward | n/a |
| 7. Note on ID 29 | On the Data sheet only, ID 29's INTAKE (10) was overwritten with the text "Missing value: use imputation strategy to avoid skewness/bais". This is original ID 29 as well, because no earlier row was removed. Excel skips text, so this person drops out of any formula that reads that cell. A second copy of AGE and INTAKE on the same sheet (Data I1:J95), and the copies on Analysis2, Analysis3 and Analysis4, keep INTAKE = 10, so they still include ID 29 | Data | Q1/Q2 correlations use 93 rows |
| 8. Recode gender | m = 1, w = 2 | key cherctristic of data | n/a |

**Net effect:** the analyses use 94 participants (51 in Group 1, 43 in Group 2), with 26 ages and 4 follow-up scores filled in. No score on the Data sheet or Analysis1–4 is outside the codebook's 0–20 range.

---

## 3. Results by research question

### Q1: Is age related to intake symptoms?

| Item | Value |
|---|---|
| Formula | `Analysis1!C3 = CORREL(Data!D2:D95, Data!F2:F95)` |
| Rows used | 93 (ID 29 skipped because its INTAKE cell holds text) |
| Result | r = **0.146** |
| p-value | Not calculated in the workbook |
| Charts | Scatter plot of age vs intake (Data, Analysis1) |
| Note | 26 of the 93 ages are the filled-in value 47 |

### Q2: Is torture history related to intake symptoms?

Two methods were used.

| Item | Correlation | t-test |
|---|---|---|
| Formula | `Analysis1!S4 = CORREL(Data!E2:E95, Data!F2:F95)` | Analysis ToolPak "t-Test: Two-Sample Assuming Unequal Variances" (Analysis4, S3:U15) |
| Rows used | 93 | 64 torture / 30 no torture (Analysis4's own copy, ID 29 included) |
| Input | TORTURE (0/1) vs INTAKE | **Averages** of INTAKE in a helper column, not the scores themselves (see note) |
| Result | r = **0.169** | t = 1.366, df = 78, p (two-tail) = **0.176** |

Supporting pivot table (Analysis1, B28:D31, 94 rows including ID 29), average intake score by group and torture history:

| | No torture | Torture |
|---|---|---|
| Group 1 | 10.50 | 12.52 |
| Group 2 | 11.33 | 11.32 |

**Note on the t-test input.** Analysis4 lists the intake scores for each torture group in columns F and O. Next to them, column G holds `AVERAGE(F3:F66)`, `AVERAGE(F4:F67)` and so on, and column P holds `AVERAGE(O3:$O$32)`, `AVERAGE(O4:O33)` and so on. Below the first row, these ranges run past the end of each list, and Excel ignores the blank cells there. Each row is therefore the average of that score and every score below it. The t-test compares these averages, not the scores, so its p-value does not apply to the scores themselves.

The p-value also depends on the order of the rows: swapping the scores in F63 and F64 changes it from 0.176 to 0.044 (R check). The averages' variances (0.349 and 0.170) are far smaller than the variances of the actual scores (9.67 and 9.47, R check). The fixed end cell in P3 (`$O$32`) does not change its value.

### Q3: Did Group 2 improve?

| Item | Value |
|---|---|
| Formula | `Analysis2!J98 = T.TEST(F54:F96, G54:G96, 2, 2)` plus the matching ToolPak output (Analysis2, L104:N117) |
| Test | Two-sample t-test assuming equal variances (type 2). Intake and follow-up come from the same 43 people, so a paired test (type 1, df = 42) fits this design |
| Rows used | 43 (Group 2; ID 75 removed; 2 follow-up scores filled in with 8) |
| Means | Intake 11.33 · follow-up 5.74 (rounded; the mean change below uses unrounded values) |
| Mean change | `Analysis2!H98 = AVERAGE(H54:H96)` = **5.58** points |
| Result | t = 8.606, df = 84, p (two-tail) = **3.68 × 10⁻¹³** |
| Effect size | Not calculated |
| Chart | Scatter plot of intake vs follow-up (Analysis2). It plots all 94 participants (F3:G96), not only Group 2 |

### Q4: Do the two interventions differ in effectiveness?

| Item | Group 1 | Group 2 |
|---|---|---|
| Change score (intake − follow-up) | Analysis3, column Q | Analysis3, column Z |
| n | 51 | 43 |
| Minimum | −7 | −1 |
| First quartile (`QUARTILE.EXC`) | 1 | 4 |
| Median | 6 | 5 |
| Mean | **4.71** | **5.58** |
| Third quartile | 8 | 7 |
| Maximum | 13 | 14 |

- All 94 together: mean change 5.11 (`Analysis3!H97`).
- Charts: two box-and-whisker plots ("Intervention Effectiveness") and a scatter plot (Analysis3).
- **Test:** Analysis ToolPak "t-Test: Two-Sample Assuming Unequal Variances" on the change scores (Analysis3, O57:Q69): t = −1.154, df = 90, p (two-tail) = **0.2516**. This type of test fits the question, because the two groups are made up of different people and the variances of their change scores differ (18.05 and 9.53).

---

## 4. Slides vs workbook

This section describes the original slides. A corrected copy is in `excel/Key_Findings_Presentation_Corrected.pptx`.

| Slide | Reported | Traced to | Status |
|---|---|---|---|
| 4 | "Sample size 100" | Raw Data | The analyses use 94 (descriptive tables use 95) |
| 4 | Gender, torture counts, average symptoms, age mean/median/mode by group | Demo-Data pivots (95 rows, including ID 75) | Matches workbook |
| 4, speaker notes | Group 2 "generally having slightly higher scores" | Average intake by group, 95 rows (R check): Group 1 11.57, Group 2 11.32 | Not supported: Group 1's average is slightly higher |
| 6 (Q1) | "P value: 0.1371" | Equals the **correlation r** between AGE and INTAKE in the second copy on the Data sheet (I2:J95; 94 rows, ID 29 included), which is also the data behind the slide 6 chart. It is not saved anywhere in the workbook (R check) | Labeled as a p-value but is a correlation; also differs from the Q1 CORREL result on Analysis1 (0.146, 93 rows). The speaker notes do call it a correlation ("approximately 0.13") |
| 7 (Q2) | "P-Value: 0.175940006" | Analysis4 t-test | Matches workbook; the test uses averages, not scores (see Q2 note) |
| 8 (Q3) | "P-Value: 3.68" | Analysis2 p = 3.68 × 10⁻¹³ | The slide drops the "× 10⁻¹³" |
| 8 (Q3) | "Correlation: 5.6" | Mean change 5.58 (Analysis2 H98) | Labeled as a correlation but is a mean difference |
| 8 (Q3), speaker notes | Symptoms "increased by 5.6 points" and "worsened from intake to follow-up" | Mean change 5.58, calculated as intake − follow-up (Analysis2 H98) | **The direction is reversed.** The mean score fell from 11.33 to 5.74, and lower scores are healthier (see the repo README), so Group 2 improved |
| 9 (Q4) | "P-Value: 0.2516" | Analysis3 t-test, P68 (Welch t-test on the change scores, 51 vs 43) | Matches workbook; the type of test fits the question |

---

## 5. Other items

- `Data!R43 = T.TEST(D1:D95, F1:F95, 2, 3)` gives 8.1 × 10⁻⁴⁴. It compares the AGE column with the INTAKE column (two different measures) and starts at the header row.
- The Data sheet also has three ToolPak t-tests of age against intake score, using the second copy of those columns (I1:J95, 94 rows): unequal variances (M21:O33, p = 9.0 × 10⁻⁴⁴) and equal variances, twice (R21:T34 and M39:O52, p = 6.8 × 10⁻⁵⁹). Like `R43`, they only show that average age (47.2) is higher than the average intake score (11.5), which does not answer Q1. None of the four is used in the slides.
- `Data!P96:R97` gives mean, median and mode of age by group (Group 1: 46.7, 47, 47; Group 2: 47.7, 47, 47). The mode and median both equal 47, the value used to fill in missing ages.
- key cherctristic of data: ToolPak descriptive statistics for AGE (n = 94): mean 47.17, SD 14.07, median 47, mode 47, minimum 19, maximum 83.

---

## 6. What the R replication copies

To reproduce Excel's numbers, `scripts/04_excel_replication.R` follows these steps:

1. Drop IDs 37, 45, 46, 60, 85 and 75 (94 participants remain).
2. Set missing AGE to 47 and missing FUA to 8.
3. For the Q1/Q2 correlations, also drop ID 29 (93 rows), as the Data sheet does.
4. Repeat the original tests: for Q2, a Welch t-test on the helper-column averages; for Q3, a two-sample equal-variance t-test; for Q4, a Welch t-test on the change scores.

Confirmed matches (all 28 are in `output/tables/excel_replication.csv`): Q1 r = 0.146 · Q2 r = 0.169, p = 0.176 · Q3 mean change 5.58, t = 8.606, p = 3.68 × 10⁻¹³ · Q4 means 4.71 / 5.58, p = 0.2516.

*Source: `excel/Clinical_Trial_Dataset.xlsx` (all sheets) and `excel/Key_Findings_Presentation.pptx` (slides 4–9, including speaker notes). Simulated data; no data-through date applies.*
