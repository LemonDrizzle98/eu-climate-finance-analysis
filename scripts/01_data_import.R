# ==================================================
# Project: Mapping EU Climate Finance
# Author: Lena Kyony
# Period: 2021-2024
# Source: OECD Climate-Related Development Finance
# Script 01: Data Import
# ==================================================

# Load required packages

library(tidyverse)
library(readxl)
library(janitor)
library(writexl)

# Define research period

years <- 2021:2024

# Identify source files

files <- paste0(
  "data/raw/CRDF-RP_",
  years,
  ".xlsx"
)

# Verify that all files exist

if (!all(file.exists(files))) {
  stop("Missing input files: ", paste(files[!file.exists(files)], collapse = ", "))
}

# Inspect the worksheets in the first workbook

excel_sheets(files[1])

# Import the 2021 dataset

data_2021 <- read_excel(
  files[1],
  sheet = "2021",
  col_types = "text"
)

# Check the dimensions of the dataset

dim(data_2021)

# Open the dataset

if (interactive()) View(data_2021)

# Import and combine all four annual datasets

climate_data <- map2_dfr(
  files,
  years,
  ~ read_excel(
    .x,
    sheet = as.character(.y),
    col_types = "text"
  )
)

# Check the dimensions of the combined dataset

dim(climate_data)

# Check the number of observations per year

climate_data %>%
  count(Year)
# Inspect all available variables

names(climate_data)
