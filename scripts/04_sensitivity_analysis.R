# ==================================================
# Project: Mapping EU Climate Finance
# Author: Lena Kyony
# Script 04: Rio Marker Sensitivity Analysis
# ==================================================

library(tidyverse)
library(scales)

# Retain EU institutions using the Rio marker methodology

rio_data <- thesis_clean %>%
  filter(
    provider_name == "EU Institutions (excl. EIB)"
  )

# Verify the number of observations

dim(rio_data)
# Classify each record using its highest Rio marker

rio_data <- rio_data %>%
  mutate(
    adaptation_marker =
      adaptation_objective_applies_to_rio_marked_data_only,
    
    mitigation_marker =
      mitigation_objective_applies_to_rio_marked_data_only,
    
    rio_classification = case_when(
      adaptation_marker == "Principal" |
        mitigation_marker == "Principal" ~ "Principal",
      
      adaptation_marker == "Significant" |
        mitigation_marker == "Significant" ~ "Significant",
      
      TRUE ~ "Unclassified"
    )
  )

# Inspect classifications

rio_data %>%
  count(recipient_name, rio_classification)

# Ensure every record has been classified

stopifnot(
  all(rio_data$rio_classification %in%
        c("Principal", "Significant"))
)
# Apply alternative climate finance accounting scenarios
# Principal records count in full; significant records are weighted by scenario.
rio_data <- rio_data %>%
  mutate(
    strict_estimate = if_else(rio_classification == "Principal",
                              climate_finance_usd_million, 0),
    weighted_estimate = if_else(rio_classification == "Principal",
                                climate_finance_usd_million,
                                0.4 * climate_finance_usd_million),
    broad_estimate = climate_finance_usd_million
  )

# Calculate country-level sensitivity estimates

sensitivity_finance <- rio_data %>%
  group_by(recipient_name) %>%
  summarise(
    strict_estimate = sum(strict_estimate),
    weighted_estimate = sum(weighted_estimate),
    broad_estimate = sum(broad_estimate),
    records = n(),
    .groups = "drop"
  ) %>%
  mutate(
    weighted_reduction_pct =
      (broad_estimate - weighted_estimate) /
      broad_estimate * 100,
    
    strict_reduction_pct =
      (broad_estimate - strict_estimate) /
      broad_estimate * 100
  )

if (interactive()) View(sensitivity_finance)

# Validate the ordering of accounting scenarios

stopifnot(
  all(sensitivity_finance$strict_estimate <=
        sensitivity_finance$weighted_estimate),
  
  all(sensitivity_finance$weighted_estimate <=
        sensitivity_finance$broad_estimate),
  
  sum(sensitivity_finance$records) == 30
)

# Compare broad estimates with original reported amounts

rio_data %>%
  group_by(recipient_name) %>%
  summarise(
    original_total = sum(climate_finance_usd_million),
    broad_total = sum(broad_estimate),
    difference = original_total - broad_total,
    .groups = "drop"
  )
# Inspect country-level sensitivity results

print(
  as.data.frame(sensitivity_finance),
  digits = 6,
  row.names = FALSE
)
# Restructure sensitivity data for visualisation

sensitivity_long <- sensitivity_finance %>%
  pivot_longer(
    cols = c(
      strict_estimate,
      weighted_estimate,
      broad_estimate
    ),
    names_to = "scenario",
    values_to = "commitments"
  ) %>%
  mutate(
    scenario = factor(
      scenario,
      levels = c(
        "strict_estimate",
        "weighted_estimate",
        "broad_estimate"
      ),
      labels = c(
        "Strict estimate",
        "Weighted estimate",
        "Broad estimate"
      )
    )
  )

if (interactive()) View(sensitivity_long)

# Visualise alternative accounting scenarios

sensitivity_plot <- ggplot(
  sensitivity_long,
  aes(
    x = scenario,
    y = commitments,
    fill = recipient_name
  )
) +
  geom_col(
    position = "dodge",
    width = 0.7
  ) +
  scale_fill_manual(
    values = c(
      "Democratic Republic of the Congo" = "#C49A58",
      "South Africa" = "#306B91"
    )
  ) +
  labs(
    title = "Sensitivity of EU Climate Finance Estimates",
    subtitle = "EU institutions excluding EIB, 2021–2024",
    x = "Accounting scenario",
    y = "Commitments (constant 2024 USD million)",
    fill = "Recipient country",
    caption = paste0(
      "Source: OECD CRDF, Recipient Perspective; author's calculations.",
      "\nPrincipal objectives: 100% in all scenarios.",
      "\nSignificant objectives: 0%, 40% and 100%, respectively."
    )
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom",
    plot.title = element_text(face = "bold")
  )

sensitivity_plot
# Export sensitivity analysis graph

ggsave(
  filename = "figures/06_sensitivity_analysis.png",
  plot = sensitivity_plot,
  width = 10,
  height = 7,
  dpi = 300,
  bg = "white"
)

# Export country-level sensitivity estimates

write_csv(
  sensitivity_finance,
  "outputs/sensitivity_analysis.csv"
)

# Export individual record-level calculations

write_csv(
  rio_data,
  "data/processed/rio_marker_scenarios.csv"
)
# ==================================================
# Final Methodological Validation
# ==================================================

# Verify climate shares in Rio-marked records

rio_data %>%
  count(
    provider_name,
    rio_classification,
    climate_share_percent
  ) %>%
  print(n = Inf, width = Inf)
# Summarise underlying Rio-marked commitments

rio_validation <- rio_data %>%
  group_by(
    recipient_name,
    rio_classification
  ) %>%
  summarise(
    records = n(),
    total_commitments = sum(climate_finance_usd_million),
    .groups = "drop"
  )

print(rio_validation, n = Inf, width = Inf)

if (interactive()) View(rio_validation)

# Verify accounting scenario calculations

rio_validation_check <- rio_data %>%
  group_by(recipient_name) %>%
  summarise(
    strict = sum(strict_estimate),
    weighted = sum(weighted_estimate),
    broad = sum(broad_estimate),
    .groups = "drop"
  )

if (interactive()) View(rio_validation_check)

# Display final sensitivity analysis results

print(
  rio_validation_check,
  n = Inf,
  width = Inf
)
# Export methodological validation results

write_csv(
  rio_validation,
  "outputs/rio_marker_validation.csv"
)

write_csv(
  rio_validation_check,
  "outputs/rio_scenario_validation.csv"
)
list.files("outputs")
