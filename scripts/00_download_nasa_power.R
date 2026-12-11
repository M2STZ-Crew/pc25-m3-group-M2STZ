# =============================================================================
# 00_download_nasa_power.R
# Downloads D2: NASA POWER monthly weather at each Philippine province capital.
#
# Run this ONCE, on a computer with internet, after opening
# pc25-m3-group-M2STZ.Rproj in RStudio. It takes about 5 minutes.
#
# Input : data/raw/d2_province_capitals_ocha.zip
#         (OCHA "Philippines administrative level 2 capital cities", HDX)
# Output: data/raw/d2_nasa_power_monthly_2010_2024.csv
#
# Install the packages once, in the Console (not in this script):
# install.packages(c("tidyverse", "sf", "nasapower", "here"))
# =============================================================================

library(tidyverse)  # tibble(), mutate(), bind_rows(), write_csv()
library(sf)         # st_read() and st_coordinates() read the map points
library(nasapower)  # get_power() asks the NASA POWER API for weather data
library(here)       # here() builds file paths from the project folder

# 1. Unzip the province capitals into a temporary folder, so the original
#    zip file in data/raw/ is never changed.
capitals_folder <- file.path(tempdir(), "province_capitals")
unzip(here("data", "raw", "d2_province_capitals_ocha.zip"),
      exdir = capitals_folder)

# 2. Read the points and take out their longitude (X) and latitude (Y).
capitals <- st_read(file.path(capitals_folder, "phl_admp_adm2_capitals.shp"),
                    quiet = TRUE)
coords <- st_coordinates(capitals)

points <- tibble(
  pro_code = capitals$Pro_Code,   # province code (PSGC) from the OCHA file
  pro_name = capitals$Pro_Name,   # province name from the OCHA file
  mun_name = capitals$Mun_Name,   # the capital city or town
  lon      = coords[, "X"],
  lat      = coords[, "Y"]
)

# 3. For each point, download monthly rainfall (PRECTOTCORR, mm/day),
#    temperature at 2 m (T2M, degrees C) and relative humidity at 2 m
#    (RH2M, %) for 2010 to 2024. For monthly data, dates are given as years.
weather_list <- list()

for (i in seq_len(nrow(points))) {
  message("Downloading point ", i, " of ", nrow(points), ": ",
          points$pro_name[i])

  one_point <- get_power(
    community    = "ag",
    lonlat       = c(points$lon[i], points$lat[i]),
    pars         = c("PRECTOTCORR", "T2M", "RH2M"),
    temporal_api = "monthly",
    dates        = c(2010, 2024)
  )

  # Keep the province code and names next to the weather values.
  weather_list[[i]] <- one_point |>
    mutate(pro_code = points$pro_code[i],
           pro_name = points$pro_name[i],
           mun_name = points$mun_name[i])

  Sys.sleep(1)  # wait 1 second between requests, to be polite to NASA's server
}

# 4. Stack all points into one table and save it as the original D2 file.
weather <- bind_rows(weather_list)
write_csv(weather, here("data", "raw", "d2_nasa_power_monthly_2010_2024.csv"))

message("Done: ", nrow(weather), " rows saved to ",
        "data/raw/d2_nasa_power_monthly_2010_2024.csv")
