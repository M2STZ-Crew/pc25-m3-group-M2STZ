# Yield Gaps, Inputs and Prices in Philippine Corn Production

**PC25 Milestone 3 Final Project: Industry Analytics & Predictive Dashboard**
Sector: Agriculture (corn production in the Philippines)
Group M2STZ

- Repository: <https://github.com/M2STZ-Crew/pc25-m3-group-M2STZ>
- Live dashboard (static, Vercel): <https://pc25-m3-group-m2stz.vercel.app>

## Final deliverables

| Deliverable | Where to find it |
|---|---|
| Technical report | [`report.Rmd`](report.Rmd) (source) and [`report.html`](report.html) (knitted). PDF copy: `report.pdf` |
| Executive dashboard | [`dashboard.Rmd`](dashboard.Rmd) and [`dashboard.html`](dashboard.html), live at <https://pc25-m3-group-m2stz.vercel.app> |
| "What if" page (Shiny) | [`whatif.Rmd`](whatif.Rmd), run from RStudio (see [How to run](#how-to-run), step 7) |
| Data inventory and cleaning script | [`data/data_inventory.csv`](data/data_inventory.csv), [`data/data_dictionary.csv`](data/data_dictionary.csv), [`scripts/01_cleaning.R`](scripts/01_cleaning.R) |
| Presentation slides | [`slides/final_presentation.pdf`](slides/final_presentation.pdf) (the 12 slides of the guide's outline, then a closing "Thank you" slide) |
| Contribution statements and peer evaluation | [`Peer_Evaluation_Contribution.md`](Peer_Evaluation_Contribution.md) |
| AI use log | [`AI_Log.md`](AI_Log.md) (summarized in the report's appendix) |

## Project overview

Corn yields in the Philippines differ widely between provinces, between white and yellow corn, and between Luzon, the Visayas and Mindanao. This project links ten years of PSA provincial production data (2015-2024) with weather from NASA POWER, regional fertilizer use from PSA, and the monthly farmgate price of yellow corn. It answers five research questions for the Department of Agriculture's corn program planners:

1. Do the croptypes and the island groups differ in yield? (hypothesis tests)
2. How are rainfall, temperature and fertilizer use associated with yield? (correlation, linear regression and diagnostics)
3. What distinguishes provinces above the national yield? (logistic regression)
4. Does the island-group gap remain after accounting for rainfall? (ANCOVA)
5. Where is the yellow corn farmgate price heading in 2026? (time-series forecasting)

The full analysis, with every result and its interpretation, is in `report.html` (Parts A to I). The executive dashboard summarizes it for a non-technical reader, and the What-if page lets the reader try other input values in the two fitted models.

## Members and roles

| Member | Role | GitHub | Main responsibilities |
|---|---|---|---|
| Marcella, Justine S. | Lead Developer | [whoseviolet](https://github.com/whoseviolet) | R code: cleaning and joining, the report's analysis code, the What-if app |
| Moral, Justine Carlo R. | Technical Writer | [jcmoralll](https://github.com/jcmoralll) | Report text and the PDF version of the report |
| Setenta, Kurt Danielle P. | UI/UX Designer | [dawisuperior](https://github.com/dawisuperior) | Design and front end of the executive dashboard |
| Tavera, Rhence Bryan E. | Project Manager | [OdysseyBryan](https://github.com/OdysseyBryan) | Planning and deadlines, README, AI use log, contribution statements and peer evaluation |
| Zarate, Kurt Russel B. | Data Analyst | [Kortzyy](https://github.com/Kortzyy) | Datasets, the analysis in Parts B to H, the GitHub repository |

Each member's full contribution statement is in [`Peer_Evaluation_Contribution.md`](Peer_Evaluation_Contribution.md).

## What is in this repository

```
pc25-m3-group-M2STZ/
├── README.md                     # this file
├── AI_Log.md                     # every use of AI tools: which tool, for what, how we checked it
├── Peer_Evaluation_Contribution.md  # contribution statements and peer evaluation (one form per member)
├── pc25-m3-group-M2STZ.Rproj     # open this first in RStudio
├── report.Rmd                    # the technical report (knit it to make report.html)
├── report.html                   # the knitted report
├── report.pdf                    # PDF copy of the report, prepared by the Technical Writer
├── dashboard.Rmd                 # the executive dashboard (knit it to make dashboard.html)
├── dashboard.html                # the knitted dashboard
├── index.html                    # a copy of dashboard.html, the page the Vercel deployment shows
├── whatif.Rmd                    # the "What if" page, a Shiny app (open it and click Run Document)
├── assets/                       # the dashboard's look: dashboard.css, dashboard.js, logo, fonts (OFL), header and footer snippets
├── data/
│   ├── raw/                      # original downloads, never edited
│   ├── processed/                # cleaned tables (scripts/01_cleaning.R) and model results (report.Rmd)
│   ├── data_inventory.csv        # one row per dataset: source, link, date, size, key, license
│   └── data_dictionary.csv       # every variable: type, unit, description, source
├── scripts/
│   ├── 00_download_nasa_power.R  # downloads D2 (NASA POWER weather); run once, needs internet
│   └── 01_cleaning.R             # Part A: imports, cleans and joins the data
├── figures/                      # every chart in the report, saved as PNG
└── slides/                       # final_presentation.pdf (12 outline slides and a closing slide) and its HTML source
```

## How to run

1. Install R (version 4.3 or newer) and RStudio Desktop, or use Posit Cloud.
2. Open `pc25-m3-group-M2STZ.Rproj` in RStudio (double-click it). This makes the project folder the working folder, so every file path in the code works.
3. Install the packages once, by typing this in the RStudio **Console** (not in an .Rmd file):

   ```r
   install.packages(c("tidyverse", "janitor", "knitr", "rmarkdown", "car", "lmtest",
                      "sandwich", "effectsize", "emmeans", "caret", "pROC", "forecast",
                      "flexdashboard", "plotly", "DT", "here", "shiny", "sf", "nasapower"))
   ```

4. Only if `data/raw/d2_nasa_power_monthly_2010_2024.csv` is missing: open `scripts/00_download_nasa_power.R` and click **Source**. It needs internet and takes about 5 minutes.
5. Open `report.Rmd` and click **Knit**. Knitting runs `scripts/01_cleaning.R` step by step, fits the models of Parts C to H, saves the cleaned tables and the model results in `data/processed/` and the charts in `figures/`, and creates `report.html`. It takes about a minute.
6. Then open `dashboard.Rmd` and click **Knit**. It reads the tables and results in `data/processed/` and creates `dashboard.html`. Knit the report first, so those files exist. For the Vercel deployment, copy `dashboard.html` to `index.html` after each knit, so the deployed page shows the new version.
7. For the "What if" page, open `whatif.Rmd` and click **Run Document** (where the Knit button usually is). It opens in a window or your browser and stays live while RStudio runs it; close the window to stop it. It reads the two models that the report saved in `data/processed/`.

To run only the cleaning, type `source("scripts/01_cleaning.R")` in the Console.

**Posit Cloud.** Create a new project from this GitHub repository (*New Project > New Project from Git Repository*), then follow steps 3 to 7. Steps 3 and 5 take longer on the free tier. The What-if page opens in a new browser tab.

## Report, dashboard and What-if workflow

```
data/raw/  --(scripts/01_cleaning.R, run by report.Rmd)-->  data/processed/*.csv
report.Rmd --(knit)-->  report.html, figures/*.png, data/processed/results_*.csv, model_*.rds
dashboard.Rmd --(knit; reads results_*.csv)-->  dashboard.html  --(copy)-->  index.html  --> Vercel
whatif.Rmd --(Run Document; reads model_*.rds)-->  live Shiny app in RStudio
```

- **Report (`report.Rmd`)** follows the guide's Parts A to I: cleaning (A), EDA (B), three hypothesis tests (C), simple and multiple regression (D), diagnostics and ethics (E), logistic regression (F), ANCOVA (G), forecasting (H), and the summary, recommendations and limitations (I). Every result quoted in the text (statistics, counts, rates and prices) is computed by inline R when the report is knitted, except two approximate readings of Figures C3 and E1.
- **Dashboard (`dashboard.Rmd`)** has four pages: Overview (the problem and the data), Explore (rainfall vs yield, the price series and a searchable data table), Models (the regression and logistic results), and Forecast (the 12-month price forecast and how the model was chosen). It only reads the saved results and never refits a model.
- **What-if page (`whatif.Rmd`)** is a Shiny app. It needs R running, so it is **not** part of the static Vercel deployment. Run it from RStudio (step 7). It predicts yield, its 95% prediction interval, and the chance of an above-national yield from the croptype, island group, rainfall, temperature and urea values you choose.

### Results files

Knitting `report.Rmd` saves these files in `data/processed/` for the dashboard and the What if page:

| File | What it holds |
|---|---|
| `results_regression_coefficients.csv` | Coefficients of the final linear regression (Part D) |
| `results_regression_metrics.csv` | RMSE and MAE on the training set, the test set and D4 (Part D) |
| `results_logistic_odds_ratios.csv` | Odds ratios with 95% confidence intervals (Part F) |
| `results_logistic_metrics.csv` | Accuracy, sensitivity, specificity, precision and AUC on the test set and D4 (Part F) |
| `results_logistic_confusion_matrix.csv` | Confusion matrix on the test set (Part F) |
| `results_important_predictors.csv` | Absolute t or z value of each predictor in both models |
| `results_forecast_accuracy.csv` | RMSE and MAPE of the three forecasting models on 2025 (Part H) |
| `results_price_forecast.csv` | The 12-month price forecast with 80% and 95% intervals (Part H) |
| `results_summary.csv` | The Part I summary of the results |
| `model_regression.rds`, `model_logistic.rds` | The two fitted models, saved with `saveRDS()` for the What if page |

## Datasets

| ID | Dataset | Publisher | Link | Role |
|---|---|---|---|---|
| D1a | Corn volume of production (metric tons) by croptype, semester and province, 2015–2024 | Philippine Statistics Authority (PSA) | [OpenSTAT table 2E4EVCP0](https://openstat.psa.gov.ph/PXWeb/pxweb/en/DB/DB__2E__CS/0012E4EVCP0.px/) | Primary |
| D1b | Corn area harvested (hectares) by croptype, semester and province, 2015–2024 | PSA | [OpenSTAT table 2E4EAHC0](https://openstat.psa.gov.ph/PXWeb/pxweb/en/DB/DB__2E__CS/0022E4EAHC0.px/) | Primary |
| D2a | Monthly rainfall, temperature and humidity at each province capital, 2010–2024 | NASA Langley Research Center, POWER Project | [NASA POWER](https://power.larc.nasa.gov/) (downloaded with the R package `nasapower`) | Supplementary |
| D2b | Philippines administrative level 2 capital cities (coordinates of the province capitals, used for D2a) | OCHA (Humanitarian Data Exchange), source OpenStreetMap | [HDX dataset](https://data.humdata.org/dataset/04a2f6c1-ffba-49d3-91e8-9bf80068ac05) | Supplementary |
| D3 | Monthly farmgate price of yellow corngrain, Philippines, 2010–2025 | PSA | [OpenSTAT table 2M4AFN01](https://openstat.psa.gov.ph/PXWeb/pxweb/en/DB/DB__2M__NFG/0032M4AFN01.px/) | Time series |
| D4a, D4b | The same production and area tables as D1, for 2010–2014 | PSA | the same two links as D1 | Validation |
| D5 | Corn estimated inorganic fertilizer use by region, grade and year, 2010–2024 (application rates in 50-kg bags per hectare; "Others" in kg per hectare) | PSA | [OpenSTAT table 2E4ECFU0](https://openstat.psa.gov.ph/PXWeb/pxweb/en/DB/DB__2E__CS/0052E4ECFU0.px/) | Additional |

Full details (access dates, rows, columns, join keys and licenses) are in `data/data_inventory.csv`, and every variable is described in `data/data_dictionary.csv`.

**Licenses and credit.** PSA data: Philippine Statistics Authority, PSA OpenSTAT, licensed under CC BY 4.0 ([terms of use](https://openstat.psa.gov.ph/Terms)). NASA POWER data: obtained from the NASA Langley Research Center (LaRC) POWER Project, funded through the NASA Earth Science/Applied Science Program. Province capitals: OCHA Field Information Services Section, from OpenStreetMap, licensed under CC BY-IGO. We reshaped, cleaned and joined these data; the original files are unchanged in `data/raw/`.

## Slides

`slides/final_presentation.pdf` is the deck for the 15-minute presentation: the 12 slides of the guide's outline, then a closing "Thank you. Any questions?" slide. Every number in it comes from the knitted report. Its source, `slides/final_presentation.html`, can be edited and printed again to PDF from a browser (landscape, no margins, background graphics on).

## AI use

We used three AI tools: Claude (Anthropic) throughout development, ChatGPT (OpenAI) for prompt engineering, and Gemini (Google) for design, image and graphics ideas. No AI tool generated or changed any data. [`AI_Log.md`](AI_Log.md) lists every AI-assisted task, what the tool produced and how we checked it; the report's appendix ("AI use statement") summarizes it.

## Contribution and peer evaluation

[`Peer_Evaluation_Contribution.md`](Peer_Evaluation_Contribution.md) has each member's contribution statement and peer evaluation form (deliverable 8). The Project Manager confirmed them on behalf of the group. The GitHub commit history is the other record of who did what.

## License

Code: see `LICENSE`. Data: the licenses listed above.
