# 🏥 War Trauma Clinical Trial: Statistical Analysis

[![R](https://img.shields.io/badge/Made%20with-R-276DC3?style=flat&logo=r)](https://www.r-project.org/)
[![Excel](https://img.shields.io/badge/Excel-217346?style=flat&logo=microsoft-excel&logoColor=white)](https://www.microsoft.com/en-us/microsoft-365/excel)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

## 📋 Overview

This project analyzes data from a randomized clinical trial comparing two psychological interventions for war trauma survivors. The study examines the effectiveness of an established treatment versus a novel intervention, with special attention to the impact of torture history on treatment outcomes.

**Key Focus**: Understanding how different interventions affect psychological distress symptoms in war survivors over a 3-month treatment period.

---

## 🎯 Research Questions

1. **Age & Symptoms**: Is respondents' age related to their psychological symptoms at intake?
2. **Torture Impact**: Is respondents' torture history related to their psychological symptoms at intake?
3. **Group 2 Effectiveness**: Did the symptoms of Group 2 participants improve on average? What is the size and significance of symptom changes?
4. **Intervention Comparison**: Is there a difference in the effectiveness of interventions 1 and 2?

---

## 📊 Dataset Summary

### Study Design
- **Sample Size**: 100 war survivors
- **Study Type**: Randomized clinical trial (RCT)
- **Duration**: 3-month follow-up period
- **Measurement**: Psychological distress symptoms (lower scores = healthier)

### Groups
- **Group 1** (n=50): Received an established, evidence-based intervention
- **Group 2** (n=50): Received a novel intervention with limited prior research

### Variables
| Variable | Type | Description |
|----------|------|-------------|
| `ID` | Integer | Unique participant identifier (1-100) |
| `GROUP` | Categorical | Treatment group (1 = Established, 2 = New) |
| `GENDER` | Categorical | Gender (m = Male, w = Female) |
| `AGE` | Continuous | Participant age in years |
| `TORTURE` | Binary | Torture history (0 = No, 1 = Yes) |
| `INTAKE` | Continuous | Psychological distress score at intake (baseline) |
| `FUA` | Continuous | Psychological distress score at 3-month follow-up |

### Data Quality
- **Missing Values**: AGE (28%), GROUP (3%), FUA (4%)
- **Complete Cases**: 68 participants with all data
- **Assessment Timepoints**: Intake (baseline) and 3-month follow-up

---

## 🔬 Methodology

### Statistical Analyses

1. **Correlation Analysis** (Question 1)
   - Pearson correlation between age and intake symptoms
   - Tested association strength and significance

2. **Independent Samples T-Test** (Question 2)
   - Compared intake symptoms between torture and non-torture groups
   - Assessed torture history impact on baseline distress

3. **Paired Samples T-Test** (Question 3)
   - Within-group comparison for Group 2 (intake vs. follow-up)
   - Calculated effect size (Cohen's d) for clinical significance

4. **Independent Samples T-Test** (Question 4)
   - Compared symptom change between Group 1 and Group 2
   - Evaluated relative intervention effectiveness

### Tools & Technologies
- **Data Management**: Microsoft Excel
- **Statistical Analysis**: Excel (t-tests, correlation, descriptive statistics)
- **Visualization**: Excel charts (scatter plots, bar charts, box plots)
- **Reporting**: PowerPoint presentation
- **Version Control**: Git & GitHub
- **Reproducibility**: R scripts (available in `/scripts` folder)

---

## 🔑 Key Findings

### 1. Age and Psychological Symptoms
- **Result**: No significant correlation between age and intake symptoms
- **Statistics**: r = -0.14, p = 0.137
- **Interpretation**: Age does not predict initial symptom severity

### 2. Torture History Impact
- **Result**: No statistically significant difference in intake symptoms
- **Statistics**: p = 0.176
- **Interpretation**: Torture history alone did not predict higher baseline distress (though clinical trends observed)

### 3. Group 2 Treatment Effectiveness
- **Result**: Highly significant symptom improvement
- **Statistics**: p < 0.001, Cohen's d = 5.6 (very large effect)
- **Interpretation**: The novel intervention (Group 2) produced substantial symptom reduction

### 4. Intervention Comparison
- **Result**: No significant difference between interventions
- **Statistics**: p = 0.252
- **Interpretation**: Both established and novel interventions showed similar effectiveness

### Clinical Implications
- Both interventions effectively reduce psychological distress in war survivors
- The novel treatment (Group 2) shows promise comparable to the established intervention
- Treatment effectiveness is consistent across age groups
- Further research needed with larger samples to confirm findings

---

## 📁 Project Structure

```
Clinical-Trial-Analysis/
├── data/
│   ├── Clinical_Trial_Dataset.xlsx    # Raw data with 11 sheets
│   ├── clinical_clean.csv              # Cleaned data for analysis
│   └── codebook.md                     # Variable definitions
├── scripts/
│   ├── 01_data_cleaning.R              # Data preparation
│   ├── 02_exploratory_analysis.R       # Descriptive statistics
│   ├── 03_statistical_tests.R          # Hypothesis testing
│   └── 04_visualizations.R             # Create all figures
├── outputs/
│   ├── figures/                        # All charts and plots
│   ├── tables/                         # Statistical results tables
│   └── Key_Findings_Presentation.pptx  # Final presentation
├── docs/
│   └── analysis_report.html            # R Markdown report
├── README.md                           # This file
└── Clinical-Trial-Analysis.Rproj       # RStudio project
```

---

## 🚀 Getting Started

### Prerequisites
- R (version 4.0 or higher)
- RStudio (recommended)
- Required R packages: `dplyr`, `ggplot2`, `readxl`, `tidyr`, `psych`

### Installation

```r
# Install required packages
install.packages(c("dplyr", "ggplot2", "readxl", "tidyr", "psych", "effsize"))
```

### Running the Analysis

```r
# 1. Clone the repository
git clone https://github.com/AbdulZarbi/Clinical-Trial-Analysis.git
cd Clinical-Trial-Analysis

# 2. Open the R project
# Double-click Clinical-Trial-Analysis.Rproj

# 3. Run scripts in order
source("scripts/01_data_cleaning.R")
source("scripts/02_exploratory_analysis.R")
source("scripts/03_statistical_tests.R")
source("scripts/04_visualizations.R")
```

---

## ⚠️ Limitations

1. **Small Sample Size**: 100 participants limits statistical power and generalizability
2. **Sampling Bias**: Non-random sampling may affect representativeness
3. **Missing Data**: 28% missing age data, 3% missing group, 4% missing follow-up scores
4. **Short Follow-up**: 3-month period may not capture long-term treatment effects
5. **Limited Variables**: Missing potential confounders (e.g., socioeconomic status, social support, comorbidities)
6. **Intervention Variability**: Limited details on intervention implementation fidelity
7. **Generalizability**: Results may not extend to other trauma populations or cultural contexts

---

## 📈 Future Directions

- Conduct longer follow-up studies (6-12 months)
- Increase sample size for greater statistical power
- Include additional psychological and socio-environmental variables
- Examine moderators of treatment effectiveness
- Replicate findings in diverse trauma populations
- Investigate cost-effectiveness of interventions

---

## 👤 Author

**Abdul Zarbi**
- GitHub: [@AbdulZarbi](https://github.com/AbdulZarbi)
- LinkedIn: [Add your LinkedIn]
- Portfolio: [Add your website]

---

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

---

## 🙏 Acknowledgments

- Dataset is simulated for educational and research purposes
- Inspired by real-world clinical trials in trauma psychology
- Statistical methods based on clinical trial best practices

---

## 📞 Contact

For questions or collaboration opportunities, please open an issue or contact me directly.

---

**Last Updated**: February 2026
