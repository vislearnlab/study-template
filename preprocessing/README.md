# Preprocessing

Scripts that read `data/raw/` and write `data/preprocessed/`, numbered in the order they run.

- `0_make_example_data.R`: simulates raw data for the example study. Delete it when you start your own.
- `1_clean_data.R`: removes identifying information, marks exclusions, and writes the shared tables.
