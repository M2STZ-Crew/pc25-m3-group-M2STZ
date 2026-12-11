# [GROUP TO WRITE: project title]

**PC25 Milestone 3 Final Project: Industry Analytics & Predictive Dashboard**
Sector: Agriculture (corn production in the Philippines)
Group M2STZ

## Members and roles

| Member | Role |
|---|---|
| Marcella, Justine S. | Lead Developer |
| Moral, Justine Carlo R. | Technical Writer |
| Setenta, Kurt Danielle P. | UI/UX Designer |
| Tavera, Rhence Bryan E. | Project Manager |
| Zarate, Kurt Russel B. | Data Analyst |

## What is in this repository

```
pc25-m3-group-M2STZ/
├── README.md                     # this file
├── pc25-m3-group-M2STZ.Rproj     # open this first in RStudio
├── report.Rmd                    # the technical report (knit it to make report.html)
├── report.html                   # the knitted report
├── dashboard.Rmd                 # the executive dashboard (knit it to make dashboard.html)
├── dashboard.html                # the knitted dashboard
├── data/
│   ├── raw/                      # original downloads, never edited
│   ├── processed/                # cleaned and joined tables, made by scripts/01_cleaning.R
│   ├── data_inventory.csv        # one row per dataset: source, link, date, size, key, license
│   └── data_dictionary.csv       # every variable: type, unit, description, source
├── scripts/
│   ├── 00_download_nasa_power.R  # downloads D2 (NASA POWER weather); run once, needs internet
│   └── 01_cleaning.R             # Part A: imports, cleans and joins the data
├── figures/                      # every chart in the report, saved as PNG
└── slides/                       # final_presentation.pdf
```

## How to run

1. Install R (version 4.3 or newer) and RStudio Desktop, or use Posit Cloud.
2. Open `pc25-m3-group-M2STZ.Rproj` in RStudio (double-click it). This makes the project folder the working folder, so every file path in the code works.
3. Install the packages once, by typing this in the RStudio **Console** (not in an .Rmd file):

   ```r
   install.packages(c("tidyverse", "janitor", "knitr", "rmarkdown", "car", "lmtest",
                      "effectsize", "emmeans", "caret", "pROC", "forecast",
                      "flexdashboard", "plotly", "DT", "here", "sf", "nasapower"))
   ```

4. Only if `data/raw/d2_nasa_power_monthly_2010_2024.csv` is missing: open `scripts/00_download_nasa_power.R` and click **Source**. It needs internet and takes about 5 minutes.
5. Open `report.Rmd` and click **Knit**. Knitting runs `scripts/01_cleaning.R` step by step, saves the cleaned tables in `data/processed/` and the charts in `figures/`, and creates `report.html`.
6. Then open `dashboard.Rmd` and click **Knit**. It reads the tables in `data/processed/` and creates `dashboard.html`. Knit the report first, so those tables exist.

To run only the cleaning, type `source("scripts/01_cleaning.R")` in the Console.

## Datasets

| ID | Dataset | Publisher | Link | Role |
|---|---|---|---|---|
| D1a | Corn volume of production (metric tons) by croptype, semester and province, 2015–2024 | Philippine Statistics Authority (PSA) | [OpenSTAT table 2E4EVCP0](https://openstat.psa.gov.ph/PXWeb/pxweb/en/DB/DB__2E__CS/0012E4EVCP0.px/) | Primary |
| D1b | Corn area harvested (hectares) by croptype, semester and province, 2015–2024 | PSA | [OpenSTAT table 2E4EAHC0](https://openstat.psa.gov.ph/PXWeb/pxweb/en/DB/DB__2E__CS/0022E4EAHC0.px/) | Primary |
| D2a | Monthly rainfall, temperature and humidity at each province capital, 2010–2024 | NASA Langley Research Center, POWER Project | [NASA POWER](https://power.larc.nasa.gov/) (downloaded with the R package `nasapower`) | Supplementary |
| D2b | Philippines administrative level 2 capital cities (coordinates of the province capitals, used for D2a) | OCHA (Humanitarian Data Exchange), source OpenStreetMap | [HDX dataset](https://data.humdata.org/dataset/04a2f6c1-ffba-49d3-91e8-9bf80068ac05) | Supplementary |
| D3 | Monthly farmgate price of yellow corngrain, Philippines, 2010–2025 | PSA | [OpenSTAT table 2M4AFN01](https://openstat.psa.gov.ph/PXWeb/pxweb/en/DB/DB__2M__NFG/0032M4AFN01.px/) | Time series |
| D4a, D4b | The same production and area tables as D1, for 2010–2014 | PSA | the same two links as D1 | Validation |
| D5 | Corn estimated inorganic fertilizer use by region, grade and year, 2010–2024 | PSA | [OpenSTAT table 2E4ECFU0](https://openstat.psa.gov.ph/PXWeb/pxweb/en/DB/DB__2E__CS/0052E4ECFU0.px/) | Additional |

Full details (access dates, rows, columns, join keys and licenses) are in `data/data_inventory.csv`, and every variable is described in `data/data_dictionary.csv`.

**Licenses and credit.** PSA data: Philippine Statistics Authority, PSA OpenSTAT, licensed under CC BY 4.0 ([terms of use](https://openstat.psa.gov.ph/Terms)). NASA POWER data: obtained from the NASA Langley Research Center (LaRC) POWER Project, funded through the NASA Earth Science/Applied Science Program. Province capitals: OCHA Field Information Services Section, from OpenStreetMap, licensed under CC BY-IGO. We reshaped, cleaned and joined these data; the original files are unchanged in `data/raw/`.

## AI use

The report's appendix contains our AI use statement.
