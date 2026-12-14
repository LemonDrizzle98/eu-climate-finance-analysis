# EU Institutional Climate Finance in South Africa and the DRC (2021–2024)

**Lena Kyony | R · Development finance · Comparative policy analysis**

A quantitative research portfolio project examining reported European Union institutional climate-related development finance in South Africa and the Democratic Republic of the Congo (DRC). The analysis distinguishes European Commission/European Development Fund (EDF) financing from European Investment Bank (EIB) financing, investigates allocation patterns, and tests alternative climate-finance accounting assumptions.

## Research scope

- OECD Climate-Related Development Finance (CRDF), recipient perspective, 2021–2024; supplementary 2024 Creditor Reporting System (CRS) coverage audit.
- The original combined dataset was reported to contain 122,729 records. The selected output tables contain 33 reporting observations: 21 DRC and 12 South Africa. These are not necessarily distinct projects.
- Financial amounts are reported commitments, in millions of constant 2024 US dollars.
- Bilateral financing by individual EU Member States is outside the scope.

## Selected results

| Recipient | Non-EIB commitments | EIB commitments identified | Records |
| --- | ---: | ---: | ---: |
| DRC | $317.53m | No matching records | 21 |
| South Africa | $105.57m | $347.81m | 12 |

The non-EIB records are reported as standard grants; the three EIB records are reported as standard loans. Missing EIB records for the DRC do not establish an absence of EIB activity. The two provider categories use different accounting methodologies.

![Annual reported commitments](figures/01_annual_climate_finance.png)

### Sensitivity analysis

Thirty Rio-marked records are evaluated under three scenarios. Principal objectives count in full; significant objectives count at 0%, 40% or 100%. Where both adaptation and mitigation are marked, the highest marker determines the coefficient. EIB records are excluded from this exercise because of their climate-component accounting methodology. The DRC has higher reported non-EIB commitments under all three scenarios. The coefficients are illustrative accounting assumptions, not estimates of actual climate-specific expenditure.

![Sensitivity analysis](figures/06_sensitivity_analysis.png)

Other figures: [financial instruments](figures/02_financial_instruments.png) · [sectoral allocation](figures/03_sectoral_allocation.png) · [delivery channels](figures/04_delivery_channels.png) · [climate objectives](figures/05_climate_objectives.png). The associated CSV summaries are in `outputs/`.

## Workflow

| Script | Purpose |
| --- | --- |
| `01_data_import.R` | Import and combine annual OECD workbooks |
| `02_data_cleaning.R` | Filter recipients and providers; standardise financial variables |
| `03_descriptive_analysis.R` | Aggregate commitments and create descriptive visualisations |
| `04_sensitivity_analysis.R` | Apply three Rio-marker accounting scenarios |
| `05_data_coverage.R` | Investigate coverage gaps and supplementary CRS records |

## Reproduce the analysis

1. Clone or download the repository. Open the repository root in RStudio or a terminal.
2. Install the required packages in R:

   ```r
   install.packages(c("tidyverse", "readxl", "janitor", "writexl", "scales"))
   ```

3. Follow [data acquisition instructions](data/README.md).
4. From the repository root, run `Rscript run_all.R` in the terminal (all five scripts), or `Rscript run_all.R --skip-crs` for scripts 01–04 only. In RStudio, `source("run_all.R")` runs the complete workflow. The scripts share objects and are intended to be executed in sequence. Running the workflow overwrites the corresponding exported figures and tables.

### Validation status

The supplied CSVs were reconciled across annual, instrument, sector, channel, modality and climate-objective summaries. Sensitivity totals were independently recalculated from the exported principal/significant subtotals. A missing record-level calculation in the saved sensitivity script was restored; interactive `View()` calls were guarded and a sequential runner was added. The original exported figures and tables are retained. Full execution against the original raw files in a clean R session is pending. Package versions and exact OECD source-release checksums are not yet pinned.

## Limitations

The analysis describes reported commitments, not disbursements, actual climate-specific expenditure or project outcomes. Missing reporting combinations are treated as unavailable, not zero financing. Different institutional accounting conventions constrain comparability. The supplementary CRS investigation is limited to 2024 and keyword/identifier matching; it does not establish complete coverage or the reasons for missing records. The project does not estimate causal effects, loan concessionality or mobilised private finance.

## Sources and attribution

- [OECD CRDF recipient-perspective workbooks](https://webfs.oecd.org/climate/RecipientPerspective/)
- [OECD CRS flows](https://data-explorer.oecd.org/s/4bb)
- [OECD climate and development finance FAQ](https://www.oecd.org/en/data/insights/data-explainers/2024/12/climate-and-development-finance-faq.html)
- EIB project identifiers used for the coverage check: [20220185](https://www.eib.org/en/projects/all/20220185), [20230383](https://www.eib.org/en/projects/all/20230383), [20220490](https://www.eib.org/en/projects/all/20220490).

Data: OECD. Calculations and figures: author's analysis. This project forms part of ongoing master's research. It is not an official OECD or EU publication. Raw data are not included; see the source providers' terms. A code licence has not yet been selected.
