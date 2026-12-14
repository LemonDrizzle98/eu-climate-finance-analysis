# Run from the repository root: Rscript run_all.R
# Run only CRDF analysis (scripts 01–04): Rscript run_all.R --skip-crs
required <- c("tidyverse", "readxl", "janitor", "writexl", "scales")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Install missing R packages: ", paste(missing, collapse = ", "))
for (d in c("data/raw", "data/processed", "figures", "outputs")) {
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
}
scripts <- sort(list.files("scripts", pattern = "^[0-9]{2}_.*[.]R$", full.names = TRUE))
if (length(scripts) != 5L) stop("Run from the repository root with all five scripts present.")
if ("--skip-crs" %in% commandArgs(trailingOnly = TRUE)) scripts <- scripts[1:4]
for (script in scripts) {
  message("Running ", script)
  source(script, local = .GlobalEnv)
}
message("Workflow finished. Inspect figures/ and outputs/.")
print(sessionInfo())
