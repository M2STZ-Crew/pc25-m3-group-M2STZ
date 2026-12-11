# =============================================================================
# 01_cleaning.R  -  Part A: data acquisition and cleaning
# Group M2STZ, PC25 Milestone 3 (Agriculture: corn in the Philippines)
#
# What this script does, in order:
#   1. Imports every raw file in data/raw/ and standardizes column names.
#   2. Shows the structure of each dataset (rows, columns and types).
#   3. Reshapes the wide PSA tables into long format.
#   4. Counts missing values and duplicates, and removes rows we cannot use.
#   5. Cleans the join keys, then joins D1 with D2 (weather) and D5
#      (fertilizer), checking each join with anti_join() and row counts.
#   6. Sets the variable types and flags outliers with the IQR rule.
#   7. Builds the cleaning log and saves the cleaned tables in data/processed/.
#
# Run it on its own with source("scripts/01_cleaning.R"), or knit report.Rmd:
# each "## ---- name ----" line starts a piece of code that report.Rmd shows
# as its own chunk, using knitr::read_chunk().
# =============================================================================


## ---- clean-setup ----
library(tidyverse)  # readr, dplyr, tidyr, stringr, lubridate and ggplot2
library(janitor)    # clean_names()
library(here)       # here() builds file paths from the project folder

# PSA writes ".." in cells that have no data. We tell read_csv() to read
# "..", "-" and empty cells as NA (missing).
psa_missing <- c("", "..", "-")


## ---- clean-import ----
# Every PSA file starts with a title line and a blank line, so we skip 2
# lines. clean_names() turns headers like "2015 Semester 1" into
# x2015_semester_1 (lower case, no spaces, and an x before a leading number).
d1_prod_raw <- read_csv(here("data", "raw", "d1_corn_production_2015_2024.csv"),
                        skip = 2, na = psa_missing, show_col_types = FALSE) |>
  clean_names()

d1_area_raw <- read_csv(here("data", "raw", "d1_corn_area_harvested_2015_2024.csv"),
                        skip = 2, na = psa_missing, show_col_types = FALSE) |>
  clean_names()

# D2 was saved by scripts/00_download_nasa_power.R, so it has no title lines.
d2_weather_raw <- read_csv(here("data", "raw", "d2_nasa_power_monthly_2010_2024.csv"),
                           show_col_types = FALSE) |>
  clean_names()

d3_price_raw <- read_csv(here("data", "raw", "d3_yellow_corn_farmgate_price_monthly_2010_2025.csv"),
                         skip = 2, na = psa_missing, show_col_types = FALSE) |>
  clean_names()

d4_prod_raw <- read_csv(here("data", "raw", "d4_corn_production_2010_2014.csv"),
                        skip = 2, na = psa_missing, show_col_types = FALSE) |>
  clean_names()

d4_area_raw <- read_csv(here("data", "raw", "d4_corn_area_harvested_2010_2014.csv"),
                        skip = 2, na = psa_missing, show_col_types = FALSE) |>
  clean_names()

d5_fert_raw <- read_csv(here("data", "raw", "d5_corn_fertilizer_use_by_region_2010_2024.csv"),
                        skip = 2, na = psa_missing, show_col_types = FALSE) |>
  clean_names()

# Size of every raw table, for the report.
raw_sizes <- tibble(
  dataset = c("D1a production 2015-2024", "D1b area harvested 2015-2024",
              "D2 NASA POWER weather", "D3 yellow corn farmgate price",
              "D4a production 2010-2014", "D4b area harvested 2010-2014",
              "D5 fertilizer use by region"),
  rows = c(nrow(d1_prod_raw), nrow(d1_area_raw), nrow(d2_weather_raw),
           nrow(d3_price_raw), nrow(d4_prod_raw), nrow(d4_area_raw),
           nrow(d5_fert_raw)),
  columns = c(ncol(d1_prod_raw), ncol(d1_area_raw), ncol(d2_weather_raw),
              ncol(d3_price_raw), ncol(d4_prod_raw), ncol(d4_area_raw),
              ncol(d5_fert_raw))
)


## ---- clean-glimpse ----
# glimpse() shows the number of rows and columns, each column's type and its
# first values.
glimpse(d1_prod_raw)
glimpse(d1_area_raw)
glimpse(d2_weather_raw)
glimpse(select(d3_price_raw, 1:8))  # the first 8 of 194 columns; the rest are later months
glimpse(d4_prod_raw)
glimpse(d4_area_raw)
glimpse(d5_fert_raw)


## ---- clean-helpers ----
# Two small functions, because we repeat the same steps on several files.

# tidy_corn() turns one wide PSA corn table into long format.
# In the raw file there is one row per croptype and place, and one column per
# year and period. The result has one row per croptype, place and year, with
# three value columns: semester 1, semester 2 and the annual total.
tidy_corn <- function(raw_table, measure) {
  raw_table |>
    rename(croptype = ecosystem_croptype) |>
    # Leading dots show the level of each place:
    # "PHILIPPINES" is the country, "..REGION I" a region, "....Abra" a province.
    mutate(level = case_when(
      geolocation == "PHILIPPINES" ~ "Country",
      str_starts(geolocation, fixed("....")) ~ "Province",
      TRUE ~ "Region"
    )) |>
    # Copy each region's name down to the provinces listed under it.
    mutate(region = if_else(level == "Region", geolocation, NA_character_)) |>
    group_by(croptype) |>
    fill(region, .direction = "down") |>
    ungroup() |>
    # Wide to long: one row per croptype, place, year and period.
    pivot_longer(cols = starts_with("x"), names_to = "year_period",
                 values_to = "value") |>
    mutate(
      year = parse_number(year_period),  # "x2015_semester_1" gives 2015
      period = case_when(
        str_detect(year_period, "semester_1") ~ "s1",
        str_detect(year_period, "semester_2") ~ "s2",
        str_detect(year_period, "annual") ~ "annual"
      )
    ) |>
    select(-year_period) |>
    # Back to one column per period, named for example prod_s1 or area_annual.
    pivot_wider(names_from = period, values_from = value,
                names_prefix = paste0(measure, "_"))
}

# standard_region() gives every region one short, standard name, so that
# regions written differently in different PSA files still match.
# (The fertilizer file, for example, labels Caraga "REGION XII (CARAGA)".)
standard_region <- function(region_text) {
  region_text <- str_to_upper(region_text)
  case_when(
    str_detect(region_text, "CORDILLERA") ~ "CAR",
    str_detect(region_text, "ILOCOS") ~ "Region I",
    str_detect(region_text, "CAGAYAN VALLEY") ~ "Region II",
    str_detect(region_text, "CENTRAL LUZON") ~ "Region III",
    str_detect(region_text, "CALABARZON") ~ "Region IV-A",
    str_detect(region_text, "MIMAROPA") ~ "MIMAROPA",
    str_detect(region_text, "BICOL") ~ "Region V",
    str_detect(region_text, "WESTERN VISAYAS") ~ "Region VI",
    str_detect(region_text, "NEGROS ISLAND") ~ "NIR",
    str_detect(region_text, "CENTRAL VISAYAS") ~ "Region VII",
    str_detect(region_text, "EASTERN VISAYAS") ~ "Region VIII",
    str_detect(region_text, "ZAMBOANGA") ~ "Region IX",
    str_detect(region_text, "NORTHERN MINDANAO") ~ "Region X",
    str_detect(region_text, "DAVAO") ~ "Region XI",
    str_detect(region_text, "SOCCSKSARGEN") ~ "Region XII",
    str_detect(region_text, "CARAGA") ~ "Region XIII",
    str_detect(region_text, "BANGSAMORO") ~ "BARMM"
  )
}

# Regions from north to south, used to order the region factor.
region_order <- c("CAR", "Region I", "Region II", "Region III", "Region IV-A",
                  "MIMAROPA", "Region V", "Region VI", "NIR", "Region VII",
                  "Region VIII", "Region IX", "Region X", "Region XI",
                  "Region XII", "Region XIII", "BARMM")


## ---- clean-reshape ----
# Reshape production and area harvested, then put them side by side.
# Both tables have the same rows, so the join should keep the row count.
d1_prod_long <- tidy_corn(d1_prod_raw, "prod")
d1_area_long <- tidy_corn(d1_area_raw, "area")

d1_long <- left_join(d1_prod_long, d1_area_long,
                     by = c("croptype", "geolocation", "level", "region", "year"))

# Row counts: before and after the join they should all be the same.
c(production = nrow(d1_prod_long), area = nrow(d1_area_long),
  joined = nrow(d1_long))


## ---- clean-national ----
# Keep the national (PHILIPPINES) rows in their own table. They are not
# provinces, but we use them later, for example as a national benchmark.
national_d1 <- d1_long |>
  filter(level == "Country") |>
  mutate(yield_t_ha = prod_annual / area_annual) |>
  select(croptype, year, prod_annual, area_annual, yield_t_ha)


## ---- clean-missing ----
# Keep provinces and cities only: region and national rows are totals of
# the provinces, so keeping them would count the same corn twice.
d1_places <- d1_long |>
  filter(level == "Province")

# Missing values per variable, before any removal.
na_before <- colSums(is.na(d1_places))
na_before

# Rows where every value is missing are places PSA did not report for that
# year (for example the Negros Island Region before 2024, or cities whose
# corn is counted in their province).
d1_reported <- d1_places |>
  filter(!(is.na(prod_s1) & is.na(prod_s2) & is.na(prod_annual) &
             is.na(area_s1) & is.na(area_s2) & is.na(area_annual)))

# Missing values per variable, after removing the unreported rows.
na_after <- colSums(is.na(d1_reported))
na_after


## ---- clean-names ----
# Clean the place names:
#  - remove the leading dots ("....Abra" becomes "Abra")
#  - remove footnote marks at the end ("Sulu c/" becomes "Sulu")
d1_named <- d1_reported |>
  mutate(
    province = geolocation |>
      str_remove("^\\.+") |>
      str_remove("\\s*[a-z0-9]/$") |>
      str_trim(),
    region_key = standard_region(region)
  )

# Maguindanao was split into Maguindanao del Norte and del Sur. Up to 2023,
# PSA reports the whole province under "del Sur"; in 2024 it reports both
# parts. We add the two parts back together, so that "Maguindanao" means
# the same area in every year.
maguindanao <- d1_named |>
  filter(str_starts(province, "Maguindanao")) |>
  mutate(province = "Maguindanao") |>
  group_by(croptype, region_key, province, year) |>
  summarise(across(c(prod_s1, prod_s2, prod_annual,
                     area_s1, area_s2, area_annual), sum),
            .groups = "drop")

d1_combined <- d1_named |>
  filter(!str_starts(province, "Maguindanao")) |>
  bind_rows(maguindanao) |>
  select(croptype, region_key, province, year,
         prod_s1, prod_s2, prod_annual, area_s1, area_s2, area_annual)


## ---- clean-duplicates ----
# Exact duplicate rows: count them, then remove them with distinct().
n_exact_duplicates <- sum(duplicated(d1_combined))
n_exact_duplicates
d1_distinct <- distinct(d1_combined)

# Each province, croptype and year must appear only once. Any row listed
# here would be a duplicated key.
duplicate_keys <- d1_distinct |>
  count(province, croptype, year) |>
  filter(n > 1)
duplicate_keys


## ---- clean-zero-area ----
# Yield is production divided by area harvested, so it only exists when some
# corn of that croptype was harvested. Rows with an area of 0 are kept out of
# the analysis table (for example yellow corn in Sulu, or cities whose corn
# PSA counts in their province from 2021).
d1_grown <- d1_distinct |>
  filter(area_annual > 0) |>
  mutate(yield_t_ha = prod_annual / area_annual)


## ---- clean-weather ----
# D2 arrives as one row per point, weather variable and year, with one column
# per month. NASA POWER marks missing values with -999. The nasapower package
# already turns them into NA, and na_if() makes sure no -999 is left.
weather_long <- d2_weather_raw |>
  select(-ann) |>
  pivot_longer(cols = jan:dec, names_to = "month", values_to = "value") |>
  mutate(
    value = na_if(value, -999),
    month_num = match(month, str_to_lower(month.abb)),  # "jan" gives 1
    days = days_in_month(make_date(year, month_num, 1))
  )

# One column per weather variable.
weather_wide <- weather_long |>
  select(pro_code, pro_name, year, month_num, days, parameter, value) |>
  pivot_wider(names_from = parameter, values_from = value) |>
  clean_names()

# Aggregate months to years, to match D1 (one row per province and year):
#  - rainfall: PRECTOTCORR is in mm per day, so mm per day x days = mm in
#    the month, and the 12 months add up to the annual total in mm
#  - temperature and humidity: the average of the 12 monthly values
weather_year <- weather_wide |>
  group_by(pro_code, pro_name, year) |>
  summarise(rain_mm = sum(prectotcorr * days),
            temp_c = mean(t2m),
            rh_pct = mean(rh2m),
            .groups = "drop")


## ---- clean-keys ----
# Clean the join key on both sides so the province names match exactly.

# Two points in the OCHA capitals file are labelled wrongly:
#  - PH129800000 is Cotabato City, labelled "SARANGANI". Sarangani already
#    has its capital (Alabel), so this extra point is removed.
#  - PH150700000 is Basilan's province code, but the point (Lamitan City,
#    Basilan's capital) is labelled "LANAO DEL SUR". We relabel it BASILAN.
# Two provinces are also spelled differently from PSA, so we use PSA's names.
weather_keyed <- weather_year |>
  filter(pro_code != "PH129800000") |>
  mutate(
    province_key = case_when(
      pro_code == "PH150700000" ~ "BASILAN",
      pro_name == "COMPOSTELA VALLEY" ~ "DAVAO DE ORO (COMPOSTELA VALLEY)",
      pro_name == "SAMAR (WESTERN SAMAR)" ~ "SAMAR",
      TRUE ~ str_to_upper(str_trim(pro_name))
    )
  ) |>
  select(province_key, year, rain_mm, temp_c, rh_pct)

# The key must be unique in the weather table, or the join would copy rows.
weather_duplicate_keys <- weather_keyed |>
  count(province_key, year) |>
  filter(n > 1)
weather_duplicate_keys

# The same key in D1: upper case, no extra spaces.
d1_keyed <- d1_grown |>
  mutate(province_key = str_to_upper(str_trim(province)))


## ---- clean-join-weather ----
# Join D1 with D2 by province and year, and check the row counts.
rows_before_weather <- nrow(d1_keyed)
d1_weather <- left_join(d1_keyed, weather_keyed, by = c("province_key", "year"))
rows_after_weather <- nrow(d1_weather)
c(before = rows_before_weather, after = rows_after_weather)

# Rows of D1 with no matching weather row.
no_weather <- anti_join(d1_keyed, weather_keyed, by = c("province_key", "year"))
no_weather_summary <- no_weather |>
  count(province, croptype, name = "rows")
no_weather_summary

# Keep only the D1 rows that have weather: the unmatched rows listed above
# have NA in every weather column.
d1_matched <- d1_weather |>
  filter(!is.na(rain_mm))
nrow(d1_matched)


## ---- clean-fertilizer ----
# D5 is wide (one column per year) with one row per region and fertilizer
# item. We reshape it to one row per region and year, with one column per
# fertilizer item.
fert_region_year <- d5_fert_raw |>
  rename(region = philippines) |>
  pivot_longer(cols = starts_with("x"), names_to = "year", values_to = "value") |>
  mutate(year = parse_number(year),
         region_key = standard_region(region)) |>
  select(region_key, year, fertilizer, value) |>
  pivot_wider(names_from = fertilizer, values_from = value) |>
  clean_names() |>
  rename(fert_area_applied = area_applied,
         fert_all_grades = all_grades,
         fert_urea = urea)

# The key (region and year) must be unique here too.
fert_duplicate_keys <- fert_region_year |>
  count(region_key, year) |>
  filter(n > 1)
fert_duplicate_keys


## ---- clean-join-fertilizer ----
# Join D5 to the D1 rows that have weather, by region and year.
rows_before_fert <- nrow(d1_matched)
analysis_data <- left_join(d1_matched,
                           select(fert_region_year, region_key, year,
                                  fert_area_applied, fert_all_grades, fert_urea),
                           by = c("region_key", "year"))
rows_after_fert <- nrow(analysis_data)
c(before = rows_before_fert, after = rows_after_fert)

# Rows with no fertilizer value after the join.
no_fertilizer_summary <- analysis_data |>
  filter(is.na(fert_all_grades)) |>
  count(region_key, year, name = "rows")
no_fertilizer_summary


## ---- clean-types ----
# Set the variable types: categories become factors, in a sensible order.
analysis_data <- analysis_data |>
  mutate(
    croptype = factor(croptype, levels = c("White Corn", "Yellow Corn")),
    region_key = factor(region_key, levels = region_order),
    island_group = case_when(
      region_key %in% c("CAR", "Region I", "Region II", "Region III",
                        "Region IV-A", "MIMAROPA", "Region V") ~ "Luzon",
      region_key %in% c("Region VI", "NIR", "Region VII", "Region VIII") ~ "Visayas",
      region_key %in% c("Region IX", "Region X", "Region XI", "Region XII",
                        "Region XIII", "BARMM") ~ "Mindanao"
    ),
    island_group = factor(island_group, levels = c("Luzon", "Visayas", "Mindanao")),
    year = as.integer(year)
  ) |>
  select(province, region_key, island_group, croptype, year,
         prod_s1, prod_s2, prod_annual, area_s1, area_s2, area_annual,
         yield_t_ha, rain_mm, temp_c, rh_pct,
         fert_area_applied, fert_all_grades, fert_urea)

glimpse(analysis_data)


## ---- clean-outliers ----
# IQR rule: a value is an outlier if it is below Q1 - 1.5 x IQR or above
# Q3 + 1.5 x IQR, where IQR = Q3 - Q1.
# White and yellow corn have different yield ranges, so the limits are
# computed separately for each croptype (group_by(croptype, variable)).
iqr_table <- analysis_data |>
  select(croptype, prod_annual, area_annual, yield_t_ha, rain_mm, temp_c,
         rh_pct, fert_all_grades) |>
  pivot_longer(-croptype, names_to = "variable", values_to = "value") |>
  group_by(croptype, variable) |>
  summarise(
    q1 = quantile(value, 0.25, na.rm = TRUE),
    q3 = quantile(value, 0.75, na.rm = TRUE),
    iqr = q3 - q1,
    lower_limit = q1 - 1.5 * iqr,
    upper_limit = q3 + 1.5 * iqr,
    n_below = sum(value < lower_limit, na.rm = TRUE),
    n_above = sum(value > upper_limit, na.rm = TRUE),
    .groups = "drop"
  )
iqr_table

# We keep every row, and add a TRUE/FALSE column that marks yield outliers,
# so later parts can be run with and without them. The join adds each
# croptype's two yield limits to its rows (2 croptypes, so no rows are added).
yield_limits <- iqr_table |>
  filter(variable == "yield_t_ha") |>
  select(croptype, lower_limit, upper_limit)

analysis_data <- analysis_data |>
  left_join(yield_limits, by = "croptype") |>
  mutate(yield_outlier = yield_t_ha < lower_limit | yield_t_ha > upper_limit) |>
  select(-lower_limit, -upper_limit)

count(analysis_data, croptype, yield_outlier)


## ---- clean-validation ----
# D4 (2010-2014) gets exactly the same steps as D1, so that the Part D model
# can be tested on years it has not seen.
d4_long <- left_join(tidy_corn(d4_prod_raw, "prod"),
                     tidy_corn(d4_area_raw, "area"),
                     by = c("croptype", "geolocation", "level", "region", "year"))

national_d4 <- d4_long |>
  filter(level == "Country") |>
  mutate(yield_t_ha = prod_annual / area_annual) |>
  select(croptype, year, prod_annual, area_annual, yield_t_ha)

d4_named <- d4_long |>
  filter(level == "Province") |>
  filter(!(is.na(prod_s1) & is.na(prod_s2) & is.na(prod_annual) &
             is.na(area_s1) & is.na(area_s2) & is.na(area_annual))) |>
  mutate(
    province = geolocation |>
      str_remove("^\\.+") |>
      str_remove("\\s*[a-z0-9]/$") |>
      str_trim(),
    region_key = standard_region(region)
  )

d4_maguindanao <- d4_named |>
  filter(str_starts(province, "Maguindanao")) |>
  mutate(province = "Maguindanao") |>
  group_by(croptype, region_key, province, year) |>
  summarise(across(c(prod_s1, prod_s2, prod_annual,
                     area_s1, area_s2, area_annual), sum),
            .groups = "drop")

validation_data <- d4_named |>
  filter(!str_starts(province, "Maguindanao")) |>
  bind_rows(d4_maguindanao) |>
  select(croptype, region_key, province, year,
         prod_s1, prod_s2, prod_annual, area_s1, area_s2, area_annual) |>
  distinct() |>
  filter(area_annual > 0) |>
  mutate(yield_t_ha = prod_annual / area_annual,
         province_key = str_to_upper(str_trim(province))) |>
  inner_join(weather_keyed, by = c("province_key", "year")) |>
  left_join(select(fert_region_year, region_key, year,
                   fert_area_applied, fert_all_grades, fert_urea),
            by = c("region_key", "year")) |>
  mutate(
    croptype = factor(croptype, levels = c("White Corn", "Yellow Corn")),
    region_key = factor(region_key, levels = region_order),
    island_group = case_when(
      region_key %in% c("CAR", "Region I", "Region II", "Region III",
                        "Region IV-A", "MIMAROPA", "Region V") ~ "Luzon",
      region_key %in% c("Region VI", "NIR", "Region VII", "Region VIII") ~ "Visayas",
      region_key %in% c("Region IX", "Region X", "Region XI", "Region XII",
                        "Region XIII", "BARMM") ~ "Mindanao"
    ),
    island_group = factor(island_group, levels = c("Luzon", "Visayas", "Mindanao")),
    year = as.integer(year)
  ) |>
  select(province, region_key, island_group, croptype, year,
         prod_s1, prod_s2, prod_annual, area_s1, area_s2, area_annual,
         yield_t_ha, rain_mm, temp_c, rh_pct,
         fert_area_applied, fert_all_grades, fert_urea)

nrow(validation_data)

# National totals for both periods, in one table.
national_corn <- bind_rows(national_d4, national_d1) |>
  mutate(croptype = factor(croptype, levels = c("White Corn", "Yellow Corn")),
         year = as.integer(year)) |>
  arrange(croptype, year)


## ---- clean-price ----
# D3: one row with one column per month. We turn it into one row per month,
# with a real date, so it can become a time series in Part H.
price_monthly <- d3_price_raw |>
  pivot_longer(cols = starts_with("x"), names_to = "year_month",
               values_to = "price_php_kg") |>
  mutate(
    year = parse_number(year_month),                # "x2010_january" gives 2010
    month_name = str_remove(year_month, "^x\\d{4}_"),  # gives "january"
    date = my(paste(month_name, year))              # gives 2010-01-01
  ) |>
  select(date, commodity, price_php_kg) |>
  arrange(date)

# Checks: number of months, missing prices, and first and last month.
c(months = nrow(price_monthly), missing = sum(is.na(price_monthly$price_php_kg)))
range(price_monthly$date)


## ---- clean-log ----
# The cleaning log: every step that changed the number of rows of D1.
cleaning_log <- tibble(
  step = c(
    "1. Reshape D1 production and area to long format, and join them",
    "2. Keep provinces and cities (drop region and national totals)",
    "3. Remove place-years with no reported data",
    "4. Add Maguindanao del Norte and del Sur together",
    "5. Remove exact duplicate rows",
    "6. Keep rows with corn area harvested above 0",
    "7. Join D2 weather by province and year; keep matched rows",
    "8. Join D5 fertilizer by region and year"
  ),
  rows_before = c(nrow(d1_prod_long), nrow(d1_long), nrow(d1_places),
                  nrow(d1_named), nrow(d1_combined), nrow(d1_distinct),
                  nrow(d1_keyed), rows_before_fert),
  rows_after = c(nrow(d1_long), nrow(d1_places), nrow(d1_reported),
                 nrow(d1_combined), nrow(d1_distinct), nrow(d1_grown),
                 nrow(d1_matched), rows_after_fert),
  reason = c(
    "PSA tables are wide (one column per year and semester); production and area have the same rows",
    "Region and national rows are sums of the provinces, so keeping them would count corn twice",
    "Every value is '..' (not reported), e.g. Negros Island Region before 2024",
    "PSA reports Maguindanao under 'del Sur' up to 2023 and as two provinces in 2024",
    "distinct() removes rows that are repeated exactly",
    "Yield (production / area) cannot be computed when no corn was harvested",
    "Places with no point in the OCHA capitals file have no weather values",
    "left_join() keeps every row; region and year identify one fertilizer row"
  )
)
cleaning_log


## ---- clean-save ----
# Save the cleaned tables. The report and the dashboard read these files.
# dir.create() makes the folder if it does not exist yet (Git does not keep
# empty folders); showWarnings = FALSE keeps it quiet if the folder exists.
dir.create(here("data", "processed"), showWarnings = FALSE)
write_csv(analysis_data, here("data", "processed", "analysis_data.csv"))
write_csv(validation_data, here("data", "processed", "validation_data.csv"))
write_csv(national_corn, here("data", "processed", "national_corn.csv"))
write_csv(price_monthly, here("data", "processed", "price_monthly.csv"))
write_csv(weather_keyed, here("data", "processed", "weather_province_year.csv"))
write_csv(fert_region_year, here("data", "processed", "fertilizer_region_year.csv"))
write_csv(cleaning_log, here("data", "processed", "cleaning_log.csv"))
