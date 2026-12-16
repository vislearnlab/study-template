# Simulates raw data for a made-up study, so the template runs from start to finish.
# 40 children pick which of two pictures matches a word. The wrong picture is
# either related to the word or unrelated. Delete this file when you have real data.

library(tidyverse)
library(here)

set.seed(2026)
n_children <- 40

items <- read_csv(here("stimuli", "stimuli.csv"), show_col_types = FALSE)$item

# Like a real download, this has identifying columns that must not be shared
participants <- tibble(
  subject_id = sprintf("S%03d", 1:n_children),
  parent_email = sprintf("parent%d@example.com", 1:n_children),
  test_date = as.Date("2026-01-15") + sample(0:90, n_children, replace = TRUE),
  birthdate = test_date - round(runif(n_children, 3, 7) * 365.25),
  ability = rnorm(n_children, 0, 0.6)
)

# Some items are harder than others
item_effects <- tibble(item = items, item_ease = rnorm(length(items), 0, 0.5))

# Every child sees each item once per condition
trials <- expand_grid(
  subject_id = participants$subject_id,
  item = items,
  condition = c("related", "unrelated")
) |>
  left_join(participants, by = "subject_id") |>
  left_join(item_effects, by = "item") |>
  group_by(subject_id) |>
  slice_sample(prop = 1) |>
  mutate(trial_number = row_number()) |>
  ungroup() |>
  mutate(
    age = as.numeric(test_date - birthdate) / 365.25,
    p_correct = plogis(1 + 0.4 * (age - 5) + 0.8 * (condition == "unrelated") + ability + item_ease),
    correct = rbinom(n(), 1, p_correct),
    rt_ms = round(rlnorm(n(), log(2200) - 0.1 * (age - 5), 0.35))
  ) |>
  # Two children stopped early
  filter(!(subject_id %in% c("S007", "S023") & trial_number > 8))

write_csv(select(participants, -ability), here("data", "raw", "participants.csv"))
write_csv(
  select(trials, subject_id, trial_number, item, condition, correct, rt_ms),
  here("data", "raw", "trials.csv")
)
