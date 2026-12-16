#!/bin/bash
# Runs the whole study, from raw data to figures. Stops at the first error.
set -e
cd "$(dirname "$0")"

Rscript preprocessing/0_make_example_data.R   # delete this line when you use real data
Rscript preprocessing/1_clean_data.R
quarto render analysis/1_descriptives.qmd
quarto render analysis/2_main_analysis.qmd
Rscript check_repo.R
