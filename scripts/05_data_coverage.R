# ==================================================
# Project: Mapping EU Climate Finance
# Author: Lena Kyony
# Script 05: Data Coverage and Verification
# ==================================================

library(tidyverse)
library(janitor)

# Examine alternative recipient country labels

climate_data %>%
  filter(
    str_detect(
      `Recipient Name`,
      regex("Congo|South Africa", ignore_case = TRUE)
    )
  ) %>%
  count(`Recipient Name`)
# Investigate institutional reporting coverage

coverage_audit <- climate_data %>%
  clean_names() %>%
  filter(
    recipient_name %in% c(
      "South Africa",
      "Democratic Republic of the Congo"
    )
  ) %>%
  filter(
    provider_code == "918" |
      str_detect(
        coalesce(provider_name, ""),
        regex("European|EU Institutions",
              ignore_case = TRUE)
      ) |
      str_detect(
        coalesce(agency_name, ""),
        regex(
          "European Commission|European Development Fund|European Investment Bank",
          ignore_case = TRUE
        )
      )
  ) %>%
  count(
    year,
    recipient_name,
    provider_name,
    provider_code,
    agency_name
  )

if (interactive()) View(coverage_audit)

# Identify country-year-provider reporting gaps

coverage_gaps <- annual_finance_complete %>%
  filter(records == 0) %>%
  select(
    year,
    recipient_name,
    provider_name,
    records
  )

if (interactive()) View(coverage_gaps)

# Summarise institutional coverage

coverage_summary <- coverage_audit %>%
  group_by(
    provider_name,
    provider_code,
    agency_name
  ) %>%
  summarise(
    records = sum(n),
    .groups = "drop"
  )

if (interactive()) View(coverage_summary)

# Identify providers excluded from the original filter

additional_providers <- coverage_audit %>%
  filter(
    !provider_name %in% c(
      "EU Institutions (excl. EIB)",
      "European Investment Bank (EIB)"
    )
  )

if (interactive()) View(additional_providers)

# Confirm the number of records captured by the broader search

sum(coverage_audit$n)

# Inspect institutional coverage

print(coverage_summary, n = Inf, width = Inf)
# Export internal coverage audit

write_csv(
  coverage_audit,
  "outputs/coverage_audit.csv"
)

write_csv(
  coverage_summary,
  "outputs/coverage_summary.csv"
)

write_csv(
  coverage_gaps,
  "outputs/coverage_gaps.csv"
)

write_csv(
  additional_providers,
  "outputs/additional_providers.csv"

)
# ==================================================
# Project-Level Coverage Verification
# ==================================================

# Search for potentially relevant JETP projects

jetp_search <- climate_data %>%
  clean_names() %>%
  filter(
    str_detect(
      paste(
        coalesce(project_title, ""),
        coalesce(long_description, "")
      ),
      regex(
        "FirstRand|Transnet|JETP|JET-P|Just Energy Transition",
        ignore_case = TRUE
      )
    )
  ) %>%
  select(
    year,
    recipient_name,
    provider_name,
    agency_name,
    project_title,
    financial_instrument,
    donor_project_n
  )

if (interactive()) View(jetp_search)

# Inspect existing EIB financing records

eib_projects <- thesis_clean %>%
  filter(
    provider_name == "European Investment Bank (EIB)"
  ) %>%
  select(
    year,
    recipient_name,
    donor_project_n,
    project_title,
    sector_name,
    financial_instrument,
    climate_share_percent,
    climate_finance_usd_million,
    long_description
  )

if (interactive()) View(eib_projects)

# Identify South African JETP-related keyword matches

jetp_sa <- jetp_search %>%
  filter(recipient_name == "South Africa") %>%
  arrange(year, provider_name)

if (interactive()) View(jetp_sa)

# Count matching records by year and provider

jetp_sa %>%
  count(year, provider_name) %>%
  print(n = Inf, width = Inf)
# Identify EU institutional JETP-related matches

jetp_eu <- jetp_sa %>%
  filter(
    provider_name %in% c(
      "EU Institutions (excl. EIB)",
      "European Investment Bank (EIB)"
    )
  )

if (interactive()) View(jetp_eu)

nrow(jetp_eu)
# Search for specific EIB projects across all four years

eib_coverage_check <- climate_data %>%
  clean_names() %>%
  filter(
    donor_project_n %in% c(
      "20220185",
      "20230383",
      "20220490"
    ) |
      str_detect(
        paste(
          coalesce(project_title, ""),
          coalesce(long_description, "")
        ),
        regex(
          "First\\s*Rand|FRB Climate|Transnet|DBSA|EGIP",
          ignore_case = TRUE
        )
      )
  ) %>%
  select(
    year,
    recipient_name,
    provider_name,
    donor_project_n,
    project_title,
    climate_related_development_finance_commitment_2024_usd_thousand,
    long_description
  )

if (interactive()) View(eib_coverage_check)

# Inspect EU institutional JETP-related candidates

jetp_eu %>%
  select(
    year,
    provider_name,
    donor_project_n,
    project_title
  ) %>%
  as.data.frame() %>%
  print(row.names = FALSE)
# Isolate EIB records from the broader project search

eib_matches <- eib_coverage_check %>%
  filter(
    provider_name == "European Investment Bank (EIB)"
  ) %>%
  arrange(year, recipient_name)

if (interactive()) View(eib_matches)

nrow(eib_matches)
# Inspect matched EIB project titles

eib_matches %>%
  select(
    year,
    recipient_name,
    donor_project_n,
    project_title
  ) %>%
  as.data.frame() %>%
  print(row.names = FALSE)
# Export project-level coverage verification

write_csv(
  jetp_sa,
  "data/processed/jetp_south_africa.csv"
)

write_csv(
  jetp_eu,
  "data/processed/jetp_eu_institutions.csv"
)

write_csv(
  eib_projects,
  "data/processed/eib_projects.csv"
)

write_csv(
  eib_coverage_check,
  "data/processed/eib_coverage_check.csv"
)

write_csv(
  eib_matches,
  "data/processed/eib_matches.csv"
)
list.files("data/processed")
if (interactive()) View(jetp_eu)

# Examine the full project titles and identifiers

jetp_eu %>%
  select(
    donor_project_n,
    project_title
  ) %>%
  as.data.frame() %>%
  print(row.names = FALSE)
# Examine financing commitments for JETP-related candidates

jetp_candidates <- thesis_clean %>%
  filter(
    recipient_name == "South Africa",
    provider_name == "EU Institutions (excl. EIB)",
    str_detect(
      paste(
        coalesce(project_title, ""),
        coalesce(long_description, "")
      ),
      regex(
        "FirstRand|Transnet|JETP|JET-P|Just Energy Transition",
        ignore_case = TRUE
      )
    )
  ) %>%
  select(
    year,
    donor_project_n,
    project_title,
    sector_name,
    climate_finance_usd_million,
    long_description
  )

if (interactive()) View(jetp_candidates)

# ==================================================
# External Coverage Verification: OECD CRS 2024
# ==================================================

# Define the supplementary data source

crs_file <- "data/raw/CRS 2024 data.txt"

# Verify that the file exists

if (!file.exists(crs_file)) stop("Missing CRS file: ", crs_file)

# Check file size in megabytes

file.info(crs_file)$size / (1024^2)
# Inspect the first five rows of the CRS dataset

crs_preview <- read_delim(
  crs_file,
  delim = "|",
  n_max = 5,
  col_types = cols(.default = col_character()),
  show_col_types = FALSE
)

# Inspect dataset structure

dim(crs_preview)

names(crs_preview)

if (interactive()) View(crs_preview)

# Extract relevant countries from the CRS dataset
# Read the large file in manageable chunks

crs_country_records <- readr::read_delim_chunked(
  file = crs_file,
  delim = "|",
  chunk_size = 50000,
  col_types = cols(.default = col_character()),
  callback = readr::DataFrameCallback$new(
    function(x, pos) {
      x %>%
        filter(
          str_detect(
            coalesce(RecipientName, ""),
            regex("South Africa|Congo",
                  ignore_case = TRUE)
          )
        )
    }
  ),
  progress = TRUE
)

# Inspect the extracted dataset

dim(crs_country_records)
# Verify recipient country names and codes

crs_country_records %>%
  count(
    RecipientName,
    RecipientCode,
    sort = TRUE
  ) %>%
  print(n = Inf, width = Inf)
# Retain the two case study countries

crs_selected_countries <- crs_country_records %>%
  filter(
    RecipientCode %in% c("218", "235")
  )

# Verify geographical filtering

dim(crs_selected_countries)

crs_selected_countries %>%
  count(RecipientName, RecipientCode)
# Identify potentially relevant European providers

crs_eu_candidates <- crs_selected_countries %>%
  filter(
    DonorCode == "918" |
      str_detect(
        coalesce(DonorName, ""),
        regex("European|EU Institutions",
              ignore_case = TRUE)
      ) |
      str_detect(
        coalesce(AgencyName, ""),
        regex(
          "European Commission|European Development Fund|European Investment Bank",
          ignore_case = TRUE
        )
      )
  )

# Examine institutional reporting classifications

crs_eu_candidates %>%
  count(
    DonorCode,
    DonorName,
    AgencyName,
    sort = TRUE
  ) %>%
  print(n = Inf, width = Inf)

dim(crs_eu_candidates)

if (interactive()) View(crs_eu_candidates)

# Identify relevant CRS project and financial variables

names(crs_preview)[
  str_detect(
    names(crs_preview),
    regex(
      "title|description|climate|adaptation|mitigation|commitment|purpose|project",
      ignore_case = TRUE
    )
  )
]
# Isolate EIB financing records in the CRS

crs_eib_2024 <- crs_eu_candidates %>%
  filter(
    AgencyName == "European Investment Bank"
  )

# Verify the number of records

dim(crs_eib_2024)

# Examine records by recipient country

crs_eib_2024 %>%
  count(RecipientName)

if (interactive()) View(crs_eib_2024)

# Examine EIB project-level information

crs_eib_projects <- crs_eib_2024 %>%
  select(
    Year,
    RecipientName,
    AgencyName,
    CrsID,
    ProjectNumber,
    matches("title|description", ignore.case = TRUE),
    FlowName,
    Finance_T,
    Aid_T,
    matches("USD_Commitment", ignore.case = TRUE),
    matches("adaptation|mitigation", ignore.case = TRUE)
  )

if (interactive()) View(crs_eib_projects)

# Inspect EIB project titles and identifiers

crs_eib_projects %>%
  select(
    RecipientName,
    CrsID,
    ProjectNumber,
    matches("title", ignore.case = TRUE)
  ) %>%
  as.data.frame() %>%
  print(row.names = FALSE)
# Compare EIB commitments and disbursements

crs_eib_2024 %>%
  select(
    RecipientName,
    ProjectNumber,
    matches("title", ignore.case = TRUE),
    FlowName,
    USD_Commitment,
    USD_Disbursement
  ) %>%
  as.data.frame() %>%
  print(row.names = FALSE)
# Examine climate-related classifications

crs_eib_2024 %>%
  select(
    RecipientName,
    ProjectNumber,
    matches("title", ignore.case = TRUE),
    matches(
      "climate|adaptation|mitigation",
      ignore.case = TRUE
    )
  ) %>%
  as.data.frame() %>%
  print(row.names = FALSE)
# ==================================================
# EIB Commitment and Disbursement Verification
# ==================================================

crs_eib_finance <- crs_eib_2024 %>%
  select(
    RecipientName,
    ProjectNumber,
    USD_Commitment,
    USD_Disbursement,
    matches("title", ignore.case = TRUE)
  ) %>%
  mutate(
    USD_Commitment = as.numeric(USD_Commitment),
    USD_Disbursement = as.numeric(USD_Disbursement)
  )

if (interactive()) View(crs_eib_finance)

# Classify records by commitment status

crs_eib_finance <- crs_eib_finance %>%
  mutate(
    commitment_status = case_when(
      is.na(USD_Commitment) ~ "Missing",
      USD_Commitment > 0 ~ "Positive commitment",
      USD_Commitment < 0 ~ "Negative commitment",
      TRUE ~ "Zero commitment"
    )
  )

# Summarise commitment status by country

crs_eib_finance %>%
  count(
    RecipientName,
    commitment_status
  ) %>%
  print(n = Inf, width = Inf)
# Search for the two missing 2024 financing operations

crs_target_projects <- crs_eu_candidates %>%
  filter(
    ProjectNumber %in% c("20230383", "20220490") |
      if_any(
        matches("title|description", ignore.case = TRUE),
        ~ str_detect(
          coalesce(.x, ""),
          regex(
            "First\\s*Rand|FRB Climate|Transnet",
            ignore_case = TRUE
          )
        )
      )
  ) %>%
  select(
    RecipientName,
    AgencyName,
    ProjectNumber,
    matches("title", ignore.case = TRUE),
    USD_Commitment,
    USD_Disbursement
  )

if (interactive()) View(crs_target_projects)

nrow(crs_target_projects)
# Examine the European Commission technical assistance project

crs_jetp_assistance <- crs_eu_candidates %>%
  filter(ProjectNumber == "PC-26941") %>%
  select(
    Year,
    RecipientName,
    AgencyName,
    ProjectNumber,
    ProjectTitle,
    FlowName,
    Finance_T,
    Aid_T,
    USD_Commitment,
    USD_Disbursement,
    matches("description|climate", ignore.case = TRUE)
  )

if (interactive()) View(crs_jetp_assistance)

# Inspect technical assistance financing

crs_jetp_assistance %>%
  select(
    ProjectNumber,
    ProjectTitle,
    USD_Commitment,
    USD_Disbursement
  ) %>%
  as.data.frame() %>%
  print(row.names = FALSE)
# Review original CRDF JETP-related candidates

jetp_candidates %>%
  select(
    year,
    donor_project_n,
    project_title,
    climate_finance_usd_million
  ) %>%
  as.data.frame() %>%
  print(row.names = FALSE)
# ==================================================
# Export External CRS Coverage Verification
# ==================================================

write_csv(
  crs_eu_candidates,
  "data/processed/crs_eu_2024.csv"
)

write_csv(
  crs_eib_projects,
  "data/processed/crs_eib_projects_2024.csv"
)

write_csv(
  crs_eib_finance,
  "outputs/crs_eib_finance_2024.csv"
)

write_csv(
  crs_target_projects,
  "data/processed/crs_target_projects_2024.csv"
)

write_csv(
  crs_jetp_assistance,
  "data/processed/crs_jetp_assistance_2024.csv"
)
