# Raw data -> de-identified data
# Reads:  data/raw/participants.csv, data/raw/trials.csv
# Writes: data/preprocessed/level-participants_data.csv
#         data/preprocessed/level-trials_data.csv

library(tidyverse)
library(here)

min_trials <- 12 # children with fewer trials are excluded

participants_raw <- read_csv(here("data", "raw", "participants.csv"), show_col_types = FALSE)
trials_raw <- read_csv(here("data", "raw", "trials.csv"), show_col_types = FALSE)

# Check that the files are what we expect before doing anything else
stopifnot(
  !anyDuplicated(participants_raw$subject_id),
  !anyDuplicated(select(trials_raw, subject_id, trial_number)),
  all(trials_raw$subject_id %in% participants_raw$subject_id),
  all(trials_raw$correct %in% c(0, 1))
)

trial_counts <- count(trials_raw, subject_id, name = "n_trials")

# Compute age, mark exclusions, and keep only columns that are safe to share.
# Naming the columns to keep is safer than naming the ones to drop: a new
# identifying column in the raw file will not slip through.
participants <- participants_raw |>
  left_join(trial_counts, by = "subject_id", relationship = "one-to-one") |>
  mutate(
    n_trials = replace_na(n_trials, 0),
    age_months = floor(as.numeric(test_date - birthdate) / 30.4375),
    excluded = n_trials < min_trials,
    exclusion_reason = if_else(excluded, "too few trials", NA)
  ) |>
  select(subject_id, age_months, n_trials, excluded, exclusion_reason)

trials <- trials_raw |>
  select(subject_id, trial_number, item, condition, correct, rt_ms) |>
  arrange(subject_id, trial_number)

write_csv(participants, here("data", "preprocessed", "level-participants_data.csv"))
write_csv(trials, here("data", "preprocessed", "level-trials_data.csv"))

message(nrow(participants), " participants, ", sum(participants$excluded), " excluded")
