# ==================================================
# Project: Mapping EU Climate Finance
# Author: Lena Kyony
# Script 03: Descriptive Statistical Analysis
# ==================================================

library(tidyverse)
library(scales)

# Validate financial amounts

stopifnot(
  all(is.finite(thesis_clean$climate_finance_usd_million))
)

# Calculate annual climate finance commitments

annual_finance <- thesis_clean %>%
  group_by(
    year,
    recipient_name,
    provider_name
  ) %>%
  summarise(
    total_finance = sum(climate_finance_usd_million),
    records = n(),
    .groups = "drop"
  )

if (interactive()) View(annual_finance)

# Create annual climate finance graph

annual_plot <- ggplot(
  annual_finance,
  aes(
    x = factor(year, levels = 2021:2024),
    y = total_finance,
    fill = recipient_name
  )
) +
  geom_col(
    position = "dodge",
    width = 0.7
  ) +
  facet_wrap(~ provider_name, ncol = 1) +
  scale_x_discrete(drop = FALSE) +
  scale_fill_manual(
    values = c("#C49A58", "#306B91")
  ) +
  labs(
    title = "EU Institutional Climate Finance",
    subtitle = "South Africa and DRC, 2021–2024",
    x = "Year",
    y = "Commitments (constant 2024 USD million)",
    fill = "Recipient country",
    caption = paste(
      "Source: OECD CRDF, Recipient Perspective.",
      "Absent bars indicate no matching records."
    )
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom",
    plot.title = element_text(face = "bold")
  )

annual_plot
# Create a complete country-year-provider grid

annual_finance_complete <- annual_finance %>%
  complete(
    year = 2021:2024,
    recipient_name,
    provider_name,
    fill = list(records = 0)
  )

if (interactive()) View(annual_finance_complete)

print(annual_finance, n = Inf, width = Inf)
# Clarify the interpretation of absent and small bars

annual_plot <- annual_plot +
  labs(
    caption = paste(
      "Source: OECD CRDF, Recipient Perspective.",
      "\nMissing combinations indicate no matching records.",
      "Very small commitments may not be visible."
    )
  )

annual_plot
# Export the graph

ggsave(
  filename = "figures/01_annual_climate_finance.png",
  plot = annual_plot,
  width = 10,
  height = 7,
  dpi = 300,
  bg = "white"
)

# Export the complete financial summary

write_csv(
  annual_finance_complete,
  "outputs/annual_climate_finance.csv"
)
# ==================================================
# Financial Instruments Analysis
# ==================================================

# Identify the available financial instruments

thesis_clean %>%
  count(
    provider_name,
    financial_instrument
  )
# Calculate financing by country, provider and instrument

instrument_finance <- thesis_clean %>%
  group_by(
    recipient_name,
    provider_name,
    financial_instrument
  ) %>%
  summarise(
    total_finance = sum(climate_finance_usd_million),
    records = n(),
    .groups = "drop"
  )

if (interactive()) View(instrument_finance)

print(instrument_finance, n = Inf, width = Inf)
# Check for negative financial commitments

thesis_clean %>%
  filter(climate_finance_usd_million < 0) %>%
  select(
    year,
    recipient_name,
    provider_name,
    financial_instrument,
    climate_finance_usd_million
  )
# Visualise financial instruments

instrument_plot <- ggplot(
  instrument_finance,
  aes(
    x = financial_instrument,
    y = total_finance,
    fill = recipient_name
  )
) +
  geom_col(position = "dodge", width = 0.6) +
  facet_wrap(~ provider_name, ncol = 1) +
  scale_fill_manual(
    values = c(
      "Democratic Republic of the Congo" = "#C49A58",
      "South Africa" = "#306B91"
    )
  ) +
  labs(
    title = "Financial Instruments of EU Climate Finance",
    subtitle = "South Africa and DRC, 2021–2024",
    x = "Financial instrument",
    y = "Commitments (constant 2024 USD million)",
    fill = "Recipient country",
    caption = "Source: OECD CRDF, Recipient Perspective"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom",
    plot.title = element_text(face = "bold")
  )

instrument_plot
# Export financial instruments graph

ggsave(
  filename = "figures/02_financial_instruments.png",
  plot = instrument_plot,
  width = 10,
  height = 7,
  dpi = 300,
  bg = "white"
)

# Export financial instruments table

write_csv(
  instrument_finance,
  "outputs/financial_instruments.csv"
)
# ==================================================
# Sectoral Allocation Analysis
# ==================================================

# Identify the sectors represented in the dataset

thesis_clean %>%
  count(sector_name, sort = TRUE)
# Calculate financing by sector

sector_finance <- thesis_clean %>%
  group_by(
    recipient_name,
    provider_name,
    sector_name
  ) %>%
  summarise(
    total_finance = sum(climate_finance_usd_million),
    records = n(),
    .groups = "drop"
  ) %>%
  arrange(desc(total_finance))

if (interactive()) View(sector_finance)

print(sector_finance, n = Inf, width = Inf)
# Calculate sectoral shares within each financing portfolio

sector_finance <- sector_finance %>%
  group_by(
    recipient_name,
    provider_name
  ) %>%
  mutate(
    sector_share = total_finance / sum(total_finance) * 100
  ) %>%
  ungroup()

if (interactive()) View(sector_finance)

# Validate sectoral percentages and financial totals

sector_finance %>%
  group_by(
    recipient_name,
    provider_name
  ) %>%
  summarise(
    total_share = sum(sector_share),
    total_finance = sum(total_finance),
    records = sum(records),
    .groups = "drop"
  )
# Visualise sectoral allocation

sector_plot <- ggplot(
  sector_finance,
  aes(
    x = total_finance,
    y = reorder(sector_name, total_finance, FUN = sum),
    fill = recipient_name
  )
) +
  geom_col(
    position = "dodge",
    width = 0.7
  ) +
  facet_wrap(~ provider_name, ncol = 1) +
  scale_fill_manual(
    values = c(
      "Democratic Republic of the Congo" = "#C49A58",
      "South Africa" = "#306B91"
    )
  ) +
  labs(
    title = "Sectoral Allocation of EU Climate Finance",
    subtitle = "South Africa and DRC, 2021–2024",
    x = "Commitments (constant 2024 USD million)",
    y = NULL,
    fill = "Recipient country",
    caption = "Source: OECD CRDF, Recipient Perspective"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom",
    plot.title = element_text(face = "bold")
  )

sector_plot
# Export sectoral allocation graph

ggsave(
  filename = "figures/03_sectoral_allocation.png",
  plot = sector_plot,
  width = 12,
  height = 9,
  dpi = 300,
  bg = "white"
)

# Export sectoral allocation table

write_csv(
  sector_finance,
  "outputs/sectoral_allocation.csv"
)
# ==================================================
# Delivery Channels Analysis
# ==================================================

# Identify delivery channels

thesis_clean %>%
  count(
    channel_of_delivery,
    sort = TRUE
  )
# Calculate financial commitments by delivery channel

channel_finance <- thesis_clean %>%
  group_by(
    recipient_name,
    provider_name,
    channel_of_delivery
  ) %>%
  summarise(
    total_finance = sum(climate_finance_usd_million),
    records = n(),
    .groups = "drop"
  ) %>%
  group_by(
    recipient_name,
    provider_name
  ) %>%
  mutate(
    channel_share = total_finance / sum(total_finance) * 100
  ) %>%
  ungroup() %>%
  arrange(desc(total_finance))

if (interactive()) View(channel_finance)

# Validate delivery channel calculations

channel_finance %>%
  group_by(
    recipient_name,
    provider_name
  ) %>%
  summarise(
    total_share = sum(channel_share),
    total_finance = sum(total_finance),
    records = sum(records),
    .groups = "drop"
  )
# Visualise delivery channels

channel_plot <- ggplot(
  channel_finance,
  aes(
    x = total_finance,
    y = reorder(channel_of_delivery, total_finance, FUN = sum),
    fill = recipient_name
  )
) +
  geom_col(position = "dodge", width = 0.7) +
  facet_wrap(~ provider_name, ncol = 1) +
  scale_fill_manual(
    values = c(
      "Democratic Republic of the Congo" = "#C49A58",
      "South Africa" = "#306B91"
    )
  ) +
  labs(
    title = "Delivery Channels of EU Climate Finance",
    subtitle = "South Africa and DRC, 2021–2024",
    x = "Commitments (constant 2024 USD million)",
    y = NULL,
    fill = "Recipient country",
    caption = "Source: OECD CRDF, Recipient Perspective"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom",
    plot.title = element_text(face = "bold")
  )

channel_plot
# Export delivery channels graph

ggsave(
  filename = "figures/04_delivery_channels.png",
  plot = channel_plot,
  width = 12,
  height = 9,
  dpi = 300,
  bg = "white"
)

# Export delivery channels table

write_csv(
  channel_finance,
  "outputs/delivery_channels.csv"
)
list.files("figures")
list.files("outputs")
# ==================================================
# Development Cooperation Modalities
# ==================================================

# Identify cooperation modalities

thesis_clean %>%
  count(
    development_cooperation_modality,
    sort = TRUE
  )
# Calculate financing by cooperation modality

modality_finance <- thesis_clean %>%
  group_by(
    recipient_name,
    provider_name,
    development_cooperation_modality
  ) %>%
  summarise(
    total_finance = sum(climate_finance_usd_million),
    records = n(),
    .groups = "drop"
  ) %>%
  group_by(recipient_name, provider_name) %>%
  mutate(
    modality_share = total_finance / sum(total_finance) * 100
  ) %>%
  ungroup()

if (interactive()) View(modality_finance)

# Export cooperation modalities table

write_csv(
  modality_finance,
  "outputs/cooperation_modalities.csv"
)
# ==================================================
# Climate Objectives Analysis
# ==================================================

# Examine adaptation and mitigation Rio markers

thesis_clean %>%
  count(
    provider_name,
    adaptation_objective_applies_to_rio_marked_data_only,
    mitigation_objective_applies_to_rio_marked_data_only
  ) %>%
  print(n = Inf, width = Inf)
# Examine climate share percentages

thesis_clean %>%
  count(
    provider_name,
    climate_share_percent
  ) %>%
  print(n = Inf, width = Inf)
# Prepare climate objective data for inspection

climate_objectives <- thesis_clean %>%
  transmute(
    year,
    recipient_name,
    provider_name,
    project_title,
    
    adaptation_marker =
      adaptation_objective_applies_to_rio_marked_data_only,
    
    mitigation_marker =
      mitigation_objective_applies_to_rio_marked_data_only,
    
    adaptation = as.numeric(
      adaptation_related_development_finance_includes_overlap_commitment_2024_usd_thousand
    ) / 1000,
    
    mitigation = as.numeric(
      mitigation_related_development_finance_includes_overlap_commitment_2024_usd_thousand
    ) / 1000,
    
    overlap = as.numeric(
      overlap_commitment_2024_usd_thousand
    ) / 1000,
    
    total = climate_finance_usd_million
  )

if (interactive()) View(climate_objectives)

# Investigate missing climate objective amounts

climate_objectives %>%
  group_by(
    provider_name,
    adaptation_marker,
    mitigation_marker
  ) %>%
  summarise(
    records = n(),
    missing_adaptation = sum(is.na(adaptation)),
    missing_mitigation = sum(is.na(mitigation)),
    missing_overlap = sum(is.na(overlap)),
    .groups = "drop"
  ) %>%
  print(n = Inf, width = Inf)
# Test whether blank component amounts behave like zeros

climate_check <- climate_objectives %>%
  mutate(
    calculated_total =
      coalesce(adaptation, 0) +
      coalesce(mitigation, 0) -
      coalesce(overlap, 0),
    
    difference = total - calculated_total
  )

if (interactive()) View(climate_check)

summary(climate_check$difference)
# Calculate non-overlapping climate finance amounts

climate_breakdown <- climate_check %>%
  mutate(
    adaptation_only =
      coalesce(adaptation, 0) - coalesce(overlap, 0),
    
    mitigation_only =
      coalesce(mitigation, 0) - coalesce(overlap, 0),
    
    both_objectives =
      coalesce(overlap, 0)
  )

# Validate the decomposition

stopifnot(
  all(climate_breakdown$adaptation_only >= -1e-8),
  all(climate_breakdown$mitigation_only >= -1e-8),
  all(climate_breakdown$both_objectives >= -1e-8),
  all(abs(climate_breakdown$difference) < 1e-8)
)

if (interactive()) View(climate_breakdown)

# Summarise financing by climate objective

objective_finance <- climate_breakdown %>%
  group_by(recipient_name, provider_name) %>%
  summarise(
    adaptation_only = sum(adaptation_only),
    mitigation_only = sum(mitigation_only),
    both_objectives = sum(both_objectives),
    total_finance = sum(total),
    .groups = "drop"
  )

if (interactive()) View(objective_finance)

# Restructure data and calculate objective shares

objective_long <- objective_finance %>%
  pivot_longer(
    cols = c(
      adaptation_only,
      mitigation_only,
      both_objectives
    ),
    names_to = "climate_objective",
    values_to = "commitments"
  ) %>%
  mutate(
    objective_share = commitments / total_finance * 100,
    
    climate_objective = recode(
      climate_objective,
      adaptation_only = "Adaptation only",
      mitigation_only = "Mitigation only",
      both_objectives = "Both objectives"
    )
  )

if (interactive()) View(objective_long)

# Validate climate objective shares

objective_long %>%
  group_by(recipient_name, provider_name) %>%
  summarise(
    total_share = sum(objective_share),
    total_commitments = sum(commitments),
    .groups = "drop"
  )
# Visualise climate finance objectives

objective_plot <- ggplot(
  objective_long,
  aes(
    x = recipient_name,
    y = objective_share,
    fill = climate_objective
  )
) +
  geom_col(width = 0.6) +
  facet_wrap(~ provider_name, ncol = 1) +
  scale_fill_manual(
    values = c(
      "Adaptation only" = "#4C9177",
      "Mitigation only" = "#306B91",
      "Both objectives" = "#C49A58"
    )
  ) +
  scale_y_continuous(
    labels = scales::label_percent(scale = 1)
  ) +
  labs(
    title = "Climate Objectives of EU Climate Finance",
    subtitle = "South Africa and DRC, 2021–2024",
    x = "Recipient country",
    y = "Share of reported commitments",
    fill = "Climate objective",
    caption = paste0(
      "Source: OECD CRDF, Recipient Perspective.",
      "\nOverlapping commitments counted once."
    )
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom",
    plot.title = element_text(face = "bold")
  )

objective_plot
# Export climate objectives graph

ggsave(
  filename = "figures/05_climate_objectives.png",
  plot = objective_plot,
  width = 10,
  height = 7,
  dpi = 300,
  bg = "white"
)

# Export climate objectives table

write_csv(
  objective_long,
  "outputs/climate_objectives.csv"
)
