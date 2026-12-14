# ==================================================
# Project: Mapping EU Climate Finance
# Author: Lena Kyony
# Script 02: Data Cleaning and Filtering
# ==================================================

library(tidyverse)
library(janitor)
library(writexl)

# Filter recipient countries and institutional providers

thesis_data <- climate_data %>%
  filter(
    `Recipient Name` %in% c(
      "South Africa",
      "Democratic Republic of the Congo"
    ),
    `Provider Name` %in% c(
      "EU Institutions (excl. EIB)",
      "European Investment Bank (EIB)"
    )
  )

# Check the dimensions of the filtered dataset

dim(thesis_data)

# View the filtered observations

if (interactive()) View(thesis_data)

# Examine observations by country

thesis_data %>%
  count(`Recipient Name`)
# Examine observations by country, year and provider

thesis_data %>%
  count(
    Year,
    `Recipient Name`,
    `Provider Name`
  )
# Identify the specific financing agencies

thesis_data %>%
  count(
    `Provider Name`,
    `Agency Name`
  )
# Standardise column names

thesis_clean <- thesis_data %>%
  clean_names()

# Inspect the standardised column names

names(thesis_clean)

# Verify the dimensions

dim(thesis_clean)
# Assess data completeness

missing_values <- thesis_clean %>%
  summarise(
    across(everything(), ~ sum(is.na(.x)))
  ) %>%
  pivot_longer(
    cols = everything(),
    names_to = "variable",
    values_to = "missing_count"
  ) %>%
  mutate(
    missing_pct = round(
      missing_count / nrow(thesis_clean) * 100, 2
    )
  ) %>%
  arrange(desc(missing_count))

if (interactive()) View(missing_values)

# Identify financial variables

names(thesis_clean)[
  str_detect(
    names(thesis_clean),
    "commitment|usd|finance|amount"
  )
]
# Check for completely identical rows

sum(duplicated(thesis_clean))
# Identify financial and climate-related variables

names(thesis_clean)[
  str_detect(
    names(thesis_clean),
    "commitment|usd|finance|amount|climate|mitigation|adaptation"
  )
]
# Convert climate finance commitments to numeric values

thesis_clean <- thesis_clean %>%
  mutate(
    year = as.integer(year),
    climate_finance_usd_thousand = as.numeric(
      climate_related_development_finance_commitment_2024_usd_thousand
    ),
    climate_finance_usd_million =
      climate_finance_usd_thousand / 1000
  )
# Check the converted financial amounts

summary(thesis_clean$climate_finance_usd_million)

# Check for missing or invalid financial amounts

sum(!is.finite(thesis_clean$climate_finance_usd_million))

# Review variables containing missing values

missing_values %>%
  filter(missing_count > 0)
summary(thesis_clean$climate_finance_usd_million)

sum(!is.finite(thesis_clean$climate_finance_usd_million))
