# AI Use Log

**Project:** Yield Gaps, Inputs and Prices in Philippine Corn Production
**Course:** PC25 Milestone 3, Industry Analytics & Predictive Dashboard
**Group:** M2STZ
**Kept by:** Tavera, Rhence Bryan E. (Project Manager)
**Last updated:** December 13, 2026

The project guide lets us use AI assistants to explain errors and concepts. It does not allow AI to generate data or to write our interpretations, and it asks us to list all AI use. This file is the full record. The report's appendix ("AI use statement") summarizes it. Whatever tool helped write the code, every member must be able to explain every line of it in the defense.

## 1. Tools we used

| Tool | Provider | What we used it for | Used by |
|---|---|---|---|
| Claude (model Claude Opus 5.5) | Anthropic | Development, from start to finish: the R code for cleaning, analysis, the report, the dashboard and the What-if page; first drafts of the written interpretations; the slides; corrections after review; the README, this log and the peer evaluation file | The group, as the main tool for development |
| ChatGPT | OpenAI | Prompt engineering: writing and improving the prompts we gave to the other AI tools | The group, when preparing prompts |
| Gemini | Google | Design ideas, and ideas for images and graphics | The group, when planning the design |
| ElevenLabs (image generation) | ElevenLabs | The cornfield image at the top of the dashboard's homepage | The group, for the dashboard design |

## 2. What the AI tools did, task by task

The commit column points to the commit in which the work first appears in this repository's history.

| Task | Tool | What the tool produced | How we checked it | Commit |
|---|---|---|---|---|
| Downloading the weather data (D2) | Claude | `scripts/00_download_nasa_power.R`, which downloads NASA POWER data for each province capital through the `nasapower` package | The script's output is the raw file `data/raw/d2_nasa_power_monthly_2010_2024.csv`, kept unchanged | `9f8b11c` |
| Cleaning and joining the data (Part A) | Claude | `scripts/01_cleaning.R`: imports, cleaning, outlier flags and joins | Row counts before and after each step are recorded in `data/processed/cleaning_log.csv`; unmatched rows of each join are listed with `anti_join()` | `9f8b11c` |
| First version of the report and dashboard | Claude | The structure and code of `report.Rmd` and `dashboard.Rmd` | Knitted both files | `9f8b11c` |
| Vercel deployment | Claude | `index.html`, a copy of the knitted dashboard | The live page loads with all four pages (checked December 13, 2026) | `f661bbc` |
| Models and results (Parts C to H) | Claude | The code for the hypothesis tests, regression, diagnostics, logistic regression, ANCOVA and forecasting; the `results_*.csv` files, `model_*.rds` files and figures | Knitted the report; every table and figure in `report.html` is made by this code | `ffee999` |
| What-if page | Claude | `whatif.Rmd`, a Shiny app that reads the two saved models | It reads the two models that the report saves (`model_regression.rds` and `model_logistic.rds`), so its predictions come from the same fitted models as Parts D and F | `ffee999` |
| Written interpretations | Claude | First drafts of the interpretations in the report and the dashboard. The drafts quote results through inline R code, not typed numbers | Compared each drafted interpretation with the table or figure it refers to | `ffee999` to `70bb7f8` |
| Fertilizer unit | Claude | Checked the unit of the fertilizer data (D5) against PSA OpenSTAT's metadata: 50-kg bags per hectare | The unit and its source (PSA OpenSTAT metadata, table 2E4ECFU0) are written in `data/data_dictionary.csv` | `06a0c7e` |
| Slides | Claude | `slides/final_presentation.html` and its PDF, 12 slides | Every number on the slides comes from the knitted report | `06a0c7e` |
| Corrections after review | Claude | Applied a list of review corrections to the report text, the dashboard, the data dictionary and the slides; replaced the remaining typed results with inline R code | Knitted the report again (`report.html` updated in `70bb7f8`) | `06a0c7e` to `70bb7f8` |
| Project documents | Claude | Drafts of the updated `README.md`, this file and `Peer_Evaluation_Contribution.md`, written from the repository and the project guide; the tool list in the report's AI use statement, filled in from this file. R was not available on that computer, so the same text change was made by hand in `report.html` instead of knitting it again | The Project Manager reviewed them and confirmed the contribution statements on behalf of the group | `c7f549b` |
| AI log, sections 4 and 5 | Claude | The wording of sections 4 and 5 of this file, written from the Project Manager's answers about what the group did | The facts come from the Project Manager | the commit after `c7f549b` |
| Dashboard redesign | Claude | A new look for `dashboard.Rmd` (and so `dashboard.html` and `index.html`): the stylesheet, script, logo, fonts and header and footer snippets in `assets/`; restyled charts and tables with units, periods and shapes or line styles alongside color; keyboard and reduced-motion support. The What-if page uses the same stylesheet. It did not change the data reads, the calculations, the model results or the interpretations; it only reworded the sentences that describe chart colors and column names to match the new charts | Knitted the dashboard again; the headline figures and tables show the same values as before; clicked through all four pages, the table filters, the chart legends and the browser Back button on a desktop and a phone screen size | `2f9548a` |
| Dashboard refinements | Claude | Tables restyled to match the page (forest surfaces, numbers right-aligned), one spacing scale and set of type styles in `assets/dashboard.css`, the homepage image placed in the hero, short scroll and hover animations in `assets/dashboard.js`, and a fix for the searchable table, which showed only two rows. Data, calculations, model results and interpretations unchanged | Knitted the dashboard again; automated browser checks on a desktop and a phone screen size (tables, scrolling, keyboard, reduced motion, text contrast over the image) | `4b0def9` |
| Homepage image | ElevenLabs | `assets/hero-cornfield.webp`, an AI-generated image of a cornfield, chosen by the group. It is not a photograph of a real farm | Credited as AI-generated in the footer (the caption on the photo was removed in `43afac3` at the group's request); it is decoration only and shows no data | `4b0def9` |
| Header, cards, charts and tables | Claude | The corn icon and title made into one header link that no longer overlaps, a menu button below 1024px, one content width for header, pages and footer, and the dark forest theme applied inside every card, chart (axes, gridlines, legends, hover boxes) and table state (filters, sorting, pages, selected and empty rows) in `assets/dashboard.css`, `assets/dashboard.js` and the chart settings in `dashboard.Rmd`. Data, calculations, model results and interpretations unchanged | Knitted the dashboard again and compared it with the previous build: the same table cells, headline figures, searchable-table rows and chart data. Automated browser checks of the header at 15 screen widths from 320px and at 200% zoom, of the theme on all four pages on a desktop, tablet and phone, and of the earlier interaction checks; the What-if page run locally with `rmarkdown::run()` on a desktop and a phone screen size | `43afac3` |
| Prompt engineering | ChatGPT | Prompts for the other AI tools | The prompts were only inputs. What the other tools produced from them was checked as described in the rows above | n/a |
| Design, image and graphics ideas | Gemini | Ideas for the design, images and graphics | Ideas only. The group decided which ideas to use. The charts in the report and the dashboard are made by the R code with `ggplot2` (the report's charts are saved in `figures/`) | n/a |

## 3. What the AI tools did not do

- **No data was generated, simulated, changed or imputed by AI.** Every dataset was downloaded from PSA OpenSTAT, NASA POWER and OCHA (Humanitarian Data Exchange). The original files in `data/raw/` are unchanged. Sources, links and access dates are in `data/data_inventory.csv`.
- **No result was chosen or typed in by AI.** Every number in the report is computed by the R code when the report is knitted, and the text quotes those numbers through inline R code.

## 4. The course rule on interpretations

The project guide says AI may not be used to write our interpretations. Claude drafted the first version of the interpretations in the report and the dashboard (section 2). We record this as it happened.

What the group did about it: the members reviewed and edited the drafts. We checked each interpretation against the result it quotes and edited the wording where needed, but we kept most of Claude's text. The interpretations in the report and the dashboard are therefore still mostly drafted by AI, and we state this here so that the instructor can take it into account.

## 5. How we checked the AI's work

- The report was knitted from a fresh R session, from top to bottom, without errors.
- Each drafted interpretation was compared with the table or figure it refers to.
- Results are quoted through inline R code, so the text always matches the knitted output.
- The fertilizer unit was checked against PSA's own metadata.
- Review by members: before submission, every member read the whole report and the whole dashboard and reported the corrections they found.

We are responsible for every line of code, every interpretation and every recommendation in this project.

## 6. Keeping this log up to date

Add a row to section 2 for every new AI-assisted task until the final submission, and update the report's AI use statement to match this file.
