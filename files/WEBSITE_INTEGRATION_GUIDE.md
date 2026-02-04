# Portfolio Website Integration Guide
## Clinical Trial Analysis Project

This guide explains how to showcase your Clinical Trial Analysis project on your portfolio website.

---

## 📋 Table of Contents

1. [Portfolio Page Structure](#portfolio-page-structure)
2. [GitHub Pages Setup](#github-pages-setup)
3. [HTML Template](#html-template)
4. [Embedding Visualizations](#embedding-visualizations)
5. [Interactive Dashboard Options](#interactive-dashboard-options)
6. [Tableau Integration](#tableau-integration)
7. [SEO Best Practices](#seo-best-practices)

---

## 1. Portfolio Page Structure

### Recommended Sections for Your Project Page:

```
✓ Project Title & Quick Summary
✓ Skills Demonstrated (R, Excel, Statistics, Data Visualization)
✓ Problem Statement
✓ Methodology
✓ Key Findings (with visualizations)
✓ Interactive Elements (if applicable)
✓ GitHub Repository Link
✓ Technologies Used
✓ Lessons Learned
```

---

## 2. GitHub Pages Setup

### Option A: Host R Markdown HTML Report Directly

**Step 1**: Generate HTML report from R Markdown
```r
# In RStudio, run:
rmarkdown::render("docs/analysis_report.Rmd", 
                  output_file = "index.html",
                  output_dir = "docs")
```

**Step 2**: Enable GitHub Pages
1. Go to your GitHub repository settings
2. Navigate to "Pages"
3. Select "Deploy from a branch"
4. Choose `main` branch and `/docs` folder
5. Save

Your report will be live at:
`https://abdulzarbi.github.io/Clinical-Trial-Analysis/`

### Option B: Custom Portfolio Website

If you have your own portfolio site (e.g., `abdulzarbi.com`):

Create a dedicated project page: `https://abdulzarbi.com/projects/clinical-trial-analysis`

---

## 3. HTML Template

Here's a professional HTML template for your portfolio page:

```html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Clinical Trial Analysis | Abdul Zarbi</title>
    <meta name="description" content="Statistical analysis of a randomized clinical trial comparing psychological interventions for war trauma survivors using R and Excel">
    <link rel="stylesheet" href="styles.css">
</head>
<body>
    <header>
        <nav>
            <a href="/">← Back to Portfolio</a>
        </nav>
    </header>

    <main>
        <!-- Hero Section -->
        <section class="hero">
            <div class="badges">
                <span class="badge">R</span>
                <span class="badge">Excel</span>
                <span class="badge">Statistics</span>
                <span class="badge">Data Visualization</span>
            </div>
            <h1>War Trauma Clinical Trial Analysis</h1>
            <p class="subtitle">Comparing Two Psychological Interventions for War Survivors</p>
            <div class="cta-buttons">
                <a href="https://github.com/AbdulZarbi/Clinical-Trial-Analysis" class="btn-primary">
                    View on GitHub
                </a>
                <a href="analysis_report.html" class="btn-secondary">
                    Read Full Report
                </a>
            </div>
        </section>

        <!-- Quick Stats -->
        <section class="stats">
            <div class="stat-card">
                <h3>100</h3>
                <p>Participants</p>
            </div>
            <div class="stat-card">
                <h3>2</h3>
                <p>Treatment Groups</p>
            </div>
            <div class="stat-card">
                <h3>4</h3>
                <p>Statistical Tests</p>
            </div>
            <div class="stat-card">
                <h3>3</h3>
                <p>Month Follow-up</p>
            </div>
        </section>

        <!-- Problem Statement -->
        <section class="content-section">
            <h2>🎯 The Challenge</h2>
            <p>
                Evaluate the effectiveness of a novel psychological intervention 
                compared to an established treatment for war trauma survivors, 
                with particular attention to the impact of age and torture history.
            </p>
        </section>

        <!-- Methodology -->
        <section class="content-section">
            <h2>🔬 Approach</h2>
            <div class="methodology-grid">
                <div class="method-card">
                    <h3>1. Data Preparation</h3>
                    <ul>
                        <li>Cleaned 100-participant dataset</li>
                        <li>Handled missing values (AGE: 28%, FUA: 4%)</li>
                        <li>Created derived variables for analysis</li>
                    </ul>
                </div>
                <div class="method-card">
                    <h3>2. Statistical Analysis</h3>
                    <ul>
                        <li>Pearson correlation (Age vs. Symptoms)</li>
                        <li>Independent t-tests (Group comparisons)</li>
                        <li>Paired t-tests (Pre-post changes)</li>
                        <li>Effect size calculations (Cohen's d)</li>
                    </ul>
                </div>
                <div class="method-card">
                    <h3>3. Visualization</h3>
                    <ul>
                        <li>Professional ggplot2 figures</li>
                        <li>PowerPoint presentation</li>
                        <li>Interactive R Markdown report</li>
                    </ul>
                </div>
                <div class="method-card">
                    <h3>4. Reporting</h3>
                    <ul>
                        <li>Comprehensive statistical tables</li>
                        <li>Clinical interpretation</li>
                        <li>Reproducible R scripts</li>
                    </ul>
                </div>
            </div>
        </section>

        <!-- Key Findings -->
        <section class="content-section">
            <h2>🔑 Key Findings</h2>
            
            <div class="finding">
                <h3>1. Treatment Effectiveness</h3>
                <img src="https://raw.githubusercontent.com/AbdulZarbi/Clinical-Trial-Analysis/main/outputs/figures/fig4_intervention_comparison.png" 
                     alt="Intervention Comparison" class="finding-image">
                <p>
                    <strong>Result:</strong> No significant difference between interventions (p = 0.252)<br>
                    <strong>Interpretation:</strong> Both the established and novel treatments showed similar effectiveness, 
                    suggesting the novel intervention is a viable alternative.
                </p>
            </div>

            <div class="finding">
                <h3>2. Group 2 Symptom Improvement</h3>
                <img src="https://raw.githubusercontent.com/AbdulZarbi/Clinical-Trial-Analysis/main/outputs/figures/fig3_group2_prepost_comparison.png" 
                     alt="Group 2 Pre-Post Comparison" class="finding-image">
                <p>
                    <strong>Result:</strong> Highly significant improvement (p < 0.001, Cohen's d = 5.6)<br>
                    <strong>Interpretation:</strong> The novel intervention produced substantial clinical improvement 
                    with a very large effect size.
                </p>
            </div>

            <div class="finding">
                <h3>3. Age and Symptoms</h3>
                <img src="https://raw.githubusercontent.com/AbdulZarbi/Clinical-Trial-Analysis/main/outputs/figures/fig1_age_intake_correlation.png" 
                     alt="Age Correlation" class="finding-image">
                <p>
                    <strong>Result:</strong> No significant correlation (r = -0.14, p = 0.137)<br>
                    <strong>Interpretation:</strong> Treatment effectiveness appears consistent across age groups.
                </p>
            </div>

            <div class="finding">
                <h3>4. Torture History Impact</h3>
                <img src="https://raw.githubusercontent.com/AbdulZarbi/Clinical-Trial-Analysis/main/outputs/figures/fig2_torture_intake_comparison.png" 
                     alt="Torture History Comparison" class="finding-image">
                <p>
                    <strong>Result:</strong> No significant difference (p = 0.176)<br>
                    <strong>Interpretation:</strong> Baseline symptoms similar regardless of torture history.
                </p>
            </div>
        </section>

        <!-- Technologies -->
        <section class="content-section">
            <h2>🛠️ Technologies & Skills</h2>
            <div class="tech-grid">
                <div class="tech-item">
                    <h4>R Programming</h4>
                    <p>Data cleaning, statistical analysis, ggplot2 visualizations</p>
                </div>
                <div class="tech-item">
                    <h4>Microsoft Excel</h4>
                    <p>Initial data management, pivot tables, preliminary analysis</p>
                </div>
                <div class="tech-item">
                    <h4>Statistical Methods</h4>
                    <p>t-tests, correlation, effect sizes, hypothesis testing</p>
                </div>
                <div class="tech-item">
                    <h4>R Markdown</h4>
                    <p>Reproducible reports with integrated code and results</p>
                </div>
                <div class="tech-item">
                    <h4>Git & GitHub</h4>
                    <p>Version control and project management</p>
                </div>
                <div class="tech-item">
                    <h4>Data Visualization</h4>
                    <p>Professional charts, color theory, clear communication</p>
                </div>
            </div>
        </section>

        <!-- Project Links -->
        <section class="content-section">
            <h2>📂 Project Resources</h2>
            <ul class="resource-list">
                <li>
                    <a href="https://github.com/AbdulZarbi/Clinical-Trial-Analysis">
                        📁 GitHub Repository
                    </a>
                </li>
                <li>
                    <a href="analysis_report.html">
                        📊 Full Statistical Report (HTML)
                    </a>
                </li>
                <li>
                    <a href="https://github.com/AbdulZarbi/Clinical-Trial-Analysis/tree/main/outputs/figures">
                        📈 All Visualizations
                    </a>
                </li>
                <li>
                    <a href="https://github.com/AbdulZarbi/Clinical-Trial-Analysis/blob/main/outputs/Key_Findings_Presentation.pptx">
                        📄 PowerPoint Presentation
                    </a>
                </li>
            </ul>
        </section>

        <!-- Lessons Learned -->
        <section class="content-section">
            <h2>💡 Lessons Learned</h2>
            <ul>
                <li>Importance of handling missing data appropriately in clinical research</li>
                <li>Effect size interpretation alongside statistical significance</li>
                <li>Creating reproducible analysis workflows with R</li>
                <li>Professional data visualization best practices</li>
                <li>Balancing statistical rigor with clear communication</li>
            </ul>
        </section>

        <!-- CTA -->
        <section class="cta-section">
            <h2>Interested in Working Together?</h2>
            <a href="/contact" class="btn-primary">Get in Touch</a>
        </section>
    </main>

    <footer>
        <p>&copy; 2026 Abdul Zarbi | Data Analyst</p>
    </footer>
</body>
</html>
```

### Suggested CSS (styles.css)

```css
/* Basic Styling */
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    line-height: 1.6;
    color: #333;
}

main {
    max-width: 1200px;
    margin: 0 auto;
    padding: 2rem;
}

/* Hero Section */
.hero {
    text-align: center;
    padding: 4rem 0;
}

.badges {
    margin-bottom: 1rem;
}

.badge {
    display: inline-block;
    padding: 0.5rem 1rem;
    background: #3498DB;
    color: white;
    border-radius: 20px;
    margin: 0.25rem;
    font-size: 0.9rem;
}

h1 {
    font-size: 2.5rem;
    margin-bottom: 0.5rem;
    color: #2C3E50;
}

.subtitle {
    font-size: 1.2rem;
    color: #7F8C8D;
    margin-bottom: 2rem;
}

.cta-buttons {
    display: flex;
    gap: 1rem;
    justify-content: center;
}

.btn-primary, .btn-secondary {
    padding: 0.75rem 2rem;
    text-decoration: none;
    border-radius: 5px;
    font-weight: bold;
    transition: transform 0.2s;
}

.btn-primary {
    background: #2C3E50;
    color: white;
}

.btn-secondary {
    background: white;
    color: #2C3E50;
    border: 2px solid #2C3E50;
}

.btn-primary:hover, .btn-secondary:hover {
    transform: translateY(-2px);
}

/* Stats Section */
.stats {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
    gap: 2rem;
    margin: 3rem 0;
}

.stat-card {
    text-align: center;
    padding: 2rem;
    background: #ECF0F1;
    border-radius: 10px;
}

.stat-card h3 {
    font-size: 2.5rem;
    color: #3498DB;
}

/* Content Sections */
.content-section {
    margin: 4rem 0;
}

.content-section h2 {
    font-size: 2rem;
    margin-bottom: 1.5rem;
    color: #2C3E50;
}

/* Methodology Grid */
.methodology-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
    gap: 1.5rem;
}

.method-card {
    padding: 1.5rem;
    background: #F8F9FA;
    border-left: 4px solid #3498DB;
    border-radius: 5px;
}

/* Findings */
.finding {
    margin-bottom: 3rem;
}

.finding-image {
    width: 100%;
    max-width: 800px;
    margin: 1rem 0;
    border-radius: 10px;
    box-shadow: 0 4px 6px rgba(0,0,0,0.1);
}

/* Tech Grid */
.tech-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
    gap: 1.5rem;
}

.tech-item {
    padding: 1.5rem;
    background: #F8F9FA;
    border-radius: 5px;
}

.tech-item h4 {
    color: #3498DB;
    margin-bottom: 0.5rem;
}

/* Resource List */
.resource-list {
    list-style: none;
}

.resource-list li {
    margin: 1rem 0;
}

.resource-list a {
    color: #3498DB;
    text-decoration: none;
    font-size: 1.1rem;
}

.resource-list a:hover {
    text-decoration: underline;
}

/* Responsive */
@media (max-width: 768px) {
    h1 {
        font-size: 2rem;
    }
    
    .cta-buttons {
        flex-direction: column;
    }
}
```

---

## 4. Embedding Visualizations

### Method 1: Direct Image Links (Easiest)

```html
<img src="https://raw.githubusercontent.com/AbdulZarbi/Clinical-Trial-Analysis/main/outputs/figures/fig1_age_intake_correlation.png" 
     alt="Age vs Symptoms Correlation" 
     style="width: 100%; max-width: 800px;">
```

### Method 2: Local Images

1. Download figures from your repository
2. Place in your website's images folder
3. Reference locally:

```html
<img src="/images/projects/clinical-trial/fig1.png" alt="Age Correlation">
```

---

## 5. Interactive Dashboard Options

### Option A: Shiny Dashboard (Advanced)

Create an interactive R Shiny app:

```r
# app.R
library(shiny)
library(ggplot2)
library(dplyr)

clinical <- readRDS("data/clinical_clean.rds")

ui <- fluidPage(
    titlePanel("Clinical Trial Analysis Dashboard"),
    sidebarLayout(
        sidebarPanel(
            selectInput("group", "Select Group:",
                       choices = c("All", "Established", "New"))
        ),
        mainPanel(
            plotOutput("symptomPlot")
        )
    )
)

server <- function(input, output) {
    output$symptomPlot <- renderPlot({
        # Dynamic plot based on user selection
    })
}

shinyApp(ui, server)
```

Deploy to shinyapps.io and embed:

```html
<iframe src="https://yourname.shinyapps.io/clinical-trial/" 
        width="100%" height="600px"></iframe>
```

### Option B: Plotly Interactive Charts

Convert ggplot to plotly for interactivity:

```r
library(plotly)

p <- ggplot(clinical, aes(x = AGE, y = INTAKE)) +
     geom_point()

ggplotly(p)

# Save as HTML widget
htmlwidgets::saveWidget(ggplotly(p), "interactive_plot.html")
```

Embed the HTML widget in your portfolio.

---

## 6. Tableau Integration

If you want to showcase this in Tableau:

**Step 1**: Export cleaned data

```r
# Already done in your cleaning script
write.csv(clinical_clean, "data/clinical_clean.csv", row.names = FALSE)
```

**Step 2**: Create Tableau Dashboard

1. Import `clinical_clean.csv` into Tableau
2. Create interactive visualizations
3. Build a dashboard with filters
4. Publish to Tableau Public

**Step 3**: Embed in Website

```html
<div class='tableauPlaceholder' style='width: 100%; height: 600px;'>
    <object class='tableauViz' width='100%' height='100%'>
        <param name='host_url' value='https://public.tableau.com/' />
        <param name='embed_code_version' value='3' />
        <param name='site_root' value='&#47;t&#47;yourprofile' />
        <param name='name' value='ClinicalTrialAnalysis' />
        <param name='tabs' value='no' />
        <param name='toolbar' value='yes' />
    </object>
</div>
```

---

## 7. SEO Best Practices

### Meta Tags for Project Page

```html
<head>
    <title>Clinical Trial Analysis | Abdul Zarbi - Data Analyst</title>
    <meta name="description" content="Statistical analysis of war trauma clinical trial using R, Excel, and statistical methods. Demonstrated data cleaning, hypothesis testing, and visualization skills.">
    <meta name="keywords" content="data analysis, R programming, statistical analysis, clinical trial, data visualization, Excel, healthcare analytics">
    
    <!-- Open Graph for Social Sharing -->
    <meta property="og:title" content="Clinical Trial Analysis - Abdul Zarbi">
    <meta property="og:description" content="RCT analysis comparing psychological interventions for war trauma survivors">
    <meta property="og:image" content="https://abdulzarbi.com/images/clinical-trial-preview.png">
    <meta property="og:url" content="https://abdulzarbi.com/projects/clinical-trial">
    
    <!-- Twitter Card -->
    <meta name="twitter:card" content="summary_large_image">
    <meta name="twitter:title" content="Clinical Trial Analysis">
    <meta name="twitter:description" content="Statistical analysis with R and Excel">
    <meta name="twitter:image" content="https://abdulzarbi.com/images/clinical-trial-preview.png">
</head>
```

### Project Description for Homepage

```html
<div class="project-card">
    <img src="images/clinical-trial-thumbnail.png" alt="Clinical Trial Project">
    <h3>War Trauma Clinical Trial Analysis</h3>
    <p class="tech-stack">R | Excel | Statistics | ggplot2</p>
    <p>
        Analyzed 100-participant RCT comparing psychological interventions for 
        war trauma survivors. Conducted correlation analysis, t-tests, and effect 
        size calculations. Created professional visualizations and reproducible R scripts.
    </p>
    <div class="project-stats">
        <span>🔬 4 Statistical Tests</span>
        <span>📊 6 Visualizations</span>
        <span>💻 Reproducible Code</span>
    </div>
    <a href="/projects/clinical-trial-analysis" class="view-project">View Project →</a>
</div>
```

---

## 8. Analytics Tracking

Add Google Analytics or similar to track engagement:

```html
<!-- Google Analytics -->
<script async src="https://www.googletagmanager.com/gtag/js?id=GA_MEASUREMENT_ID"></script>
<script>
  window.dataLayer = window.dataLayer || [];
  function gtag(){dataLayer.push(arguments);}
  gtag('js', new Date());
  gtag('config', 'GA_MEASUREMENT_ID');
</script>
```

Track events:

```javascript
// Track when users view figures
document.querySelectorAll('.finding-image').forEach(img => {
    img.addEventListener('click', () => {
        gtag('event', 'view_figure', {
            'event_category': 'engagement',
            'event_label': img.alt
        });
    });
});
```

---

## 9. Quick Start Checklist

- [ ] Generate HTML report from R Markdown
- [ ] Push all changes to GitHub
- [ ] Enable GitHub Pages (if using)
- [ ] Create project page on your portfolio site
- [ ] Add project thumbnail/preview image
- [ ] Embed key visualizations
- [ ] Add project to homepage portfolio section
- [ ] Test all links
- [ ] Add meta tags for SEO
- [ ] Submit to Google Search Console
- [ ] Share on LinkedIn with project link

---

## 10. LinkedIn Post Template

```
🔬 New Project: Clinical Trial Statistical Analysis

I'm excited to share my latest data analysis project analyzing a randomized clinical trial comparing psychological interventions for war trauma survivors.

📊 Key Highlights:
• Analyzed 100 participants across 2 treatment groups
• Conducted 4 statistical tests (correlation, t-tests, effect sizes)
• Created professional visualizations with R (ggplot2)
• Generated reproducible analysis scripts
• Built comprehensive R Markdown report

🔑 Key Finding: Both established and novel interventions showed equal effectiveness with large effect sizes (Cohen's d > 5), suggesting the novel treatment is a viable alternative.

🛠️ Tools: R, Excel, ggplot2, R Markdown, Git

View the full analysis: [Your Website Link]
GitHub Repository: [Your GitHub Link]

#DataAnalysis #Statistics #RStats #DataScience #Healthcare #ClinicalResearch

[Add visualization image]
```

---

**Questions?** Feel free to customize this guide based on your specific website platform (WordPress, custom HTML, GitHub Pages, etc.)!
