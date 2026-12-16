# Functions used in more than one analysis file.

# Reads the two data files and joins them, leaving out excluded participants
load_trials <- function() {
  participants <- readr::read_csv(
    here::here("data", "preprocessed", "level-participants_data.csv"),
    show_col_types = FALSE
  )
  trials <- readr::read_csv(
    here::here("data", "preprocessed", "level-trials_data.csv"),
    show_col_types = FALSE
  )
  trials |>
    dplyr::inner_join(participants, by = "subject_id", relationship = "many-to-one") |>
    dplyr::filter(!excluded)
}

# Mean and 95% interval, resampling participants (one value per participant)
boot_mean <- function(x, n_boot = 2000) {
  boots <- replicate(n_boot, mean(sample(x, replace = TRUE)))
  tibble::tibble(
    mean = mean(x),
    lower = quantile(boots, 0.025),
    upper = quantile(boots, 0.975)
  )
}
