# How to use this template

## Start a new study

1. On GitHub, click **Use this template**, then **Create a new repository**. Make `vislearnlab` the owner, choose **Private**, and use a short lowercase name with hyphens, like `hybrid-draw`.
2. Clone it and open `study.Rproj` in RStudio.
3. Run `bash run_all.sh` in the Terminal. This runs the example study, so you know your setup works before you change anything.
4. Look through the example, then [clear it out](#clear-out-the-example).
5. Fill in the brackets in `README.md`.

## Where things go

The example follows one path, and your study should too:

```
experiment/  ->  data/raw/  ->  preprocessing/  ->  data/preprocessed/  ->  analysis/  ->  figures/
                 (not on GitHub)                    (de-identified)
```

| I have... | Put it in |
|---|---|
| jsPsych, Lookit/CHS, or PsychoPy code | `experiment/` |
| Images or audio shown to participants | `stimuli/`, with a row for each in `stimuli.csv` |
| A file downloaded from Prolific, CHS, MongoDB, or a tablet | `data/raw/` |
| A script that cleans or merges raw files | `preprocessing/` |
| A cleaned, de-identified table | `data/preprocessed/`, with its columns in the data dictionary |
| Model embeddings or similarity scores | Script in `preprocessing/`, small output tables in `data/preprocessed/` |
| A statistical model or a plot | `analysis/` |
| A function used in two or more files | `analysis/helpers.R` |
| Pilot data | `data/raw/pilot/` and `data/preprocessed/pilot/`, never mixed with the main sample |
| A password, token, or server path | `.env` (copy `.env_template`) |
| Video, audio recordings, or any very large file | The lab server, with its location in `README.md` |

## Data rules

**Never edit raw data.** Not in Excel, not by hand. If a value is wrong, fix it in a preprocessing script with a comment saying why.

**Raw data never goes on GitHub, even in a private repo.** Git keeps every version, so deleting a file later does not remove it. Everything in `data/raw/` is ignored by git for this reason. That also means GitHub is not backing it up: keep a copy on the lab server.

**De-identify in the first preprocessing script.** These should never leave `data/raw/`:

- names, emails, phone numbers, addresses
- birthdates and test dates (compute age, then drop them)
- Prolific IDs, CHS/Lookit IDs, IP addresses
- recordings of a child's face or voice
- free-text answers that nobody has read through

**Restricted data stays where its agreement says.** If a dataset has a data use agreement, read it first. Do not copy any of that data into a repo.

**Mark exclusions, don't delete rows.** Keep every participant in the participants file with `excluded` and `exclusion_reason` columns. Then anyone can count who was dropped and why.

**Keep tables tidy.** One row per observation, one column per variable, and the same `subject_id` in every file.

## Naming

- Lowercase, no spaces. Not `Final data (2).csv`.
- Data files say what one row is: `level-trials_data.csv`, `level-participants_data.csv`.
- Scripts start with the order they run in: `1_descriptives.qmd`, `2_main_analysis.qmd`.
- No `_v2`, `_new`, or `_final`. Git keeps the old versions.

## Code rules

- Build every path with `here("data", "preprocessed", ...)`. Never use `setwd()` or a path with your username in it.
- Every number and figure in a paper comes from a script in this repo.
- Keep preregistered and exploratory analyses under separate headings.
- Show individual participants in figures, not only averages.

## Before you push

```bash
Rscript check_repo.R
```

It looks for raw data files, identifying columns, emails, Prolific IDs, dates, paths with your username, very large files, and columns missing from the data dictionary. It catches common mistakes, not all of them, so look at your data files yourself too.

If you have already pushed something identifiable, tell Bria right away. Deleting the file is not enough.

## Before you share or submit

1. Run `renv::init()` to record package versions, and commit `renv.lock`.
2. Ask a labmate to clone the repo fresh and follow the README without your help.
3. Compare the numbers in the paper with the rendered analysis files.
4. Run `check_repo.R` again. Making a repo public also makes its whole history public.
5. Check with Bria before changing a repo to public.

## Clear out the example

The example is made-up data on a made-up study. When you are ready to start your own:

```bash
rm -f preprocessing/0_make_example_data.R data/raw/*.csv data/preprocessed/*.csv figures/*.png
```

Then remove the `0_make_example_data.R` line from `run_all.sh`, and replace the contents of `1_clean_data.R`, the two analysis files, `stimuli.csv`, and the rows of `data_dictionary.csv` with your own. Delete this guide whenever you no longer need it.
