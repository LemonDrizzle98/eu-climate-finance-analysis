# Data acquisition

Raw data are intentionally not redistributed. Use the original OECD files from the same release as the research, with commitments expressed in constant 2024 USD. Newer OECD releases may revise values or column names.

1. Obtain the four annual recipient-perspective CRDF workbooks from https://webfs.oecd.org/climate/RecipientPerspective/ and save them in `data/raw/` with these exact names:

   - `CRDF-RP_2021.xlsx` (sheet `2021`)
   - `CRDF-RP_2022.xlsx` (sheet `2022`)
   - `CRDF-RP_2023.xlsx` (sheet `2023`)
   - `CRDF-RP_2024.xlsx` (sheet `2024`)

2. For the supplementary coverage audit, obtain the 2024 bulk CRS flows file from [OECD Data Explorer](https://data-explorer.oecd.org/s/4bb) (Related files) and extract the pipe-delimited text file. Save it as `data/raw/CRS 2024 data.txt`.
3. Use the release with the expected schema. See `scripts/01_data_import.R` and `scripts/05_data_coverage.R` for expected names and fields. Exact source-release dates and checksums have not yet been recorded.

Methodological guidance: [OECD climate and development finance FAQ](https://www.oecd.org/en/data/insights/data-explainers/2024/12/climate-and-development-finance-faq.html). The supplementary audit searches project IDs and text for potential matches; this is not proof of completeness.

Source data remain subject to the OECD's applicable terms.
