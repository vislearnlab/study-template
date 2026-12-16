> **This is the lab's template for new studies.** Click **Use this template** (top right) to start a repo from it, then follow [GUIDE.md](GUIDE.md). Everything below is the README for your study: fill in the brackets and delete this note.

# [Study name]

Stimuli, data, and analysis for a study on [one sentence: the question, and who took part].

- **Contact:** [name, email]
- **Status:** [piloting / collecting / analyzing / submitted]
- **Preregistration:** [OSF link]
- **Paper or preprint:** [link]
- **Raw data:** [where it is stored, and who to ask for access]

## What is in this repository

| Folder | Contents |
|---|---|
| `experiment/` | Code that runs the study |
| `stimuli/` | Images and audio, plus `stimuli.csv` describing each one |
| `preprocessing/` | Scripts that turn raw data into de-identified data |
| `data/raw/` | Raw data. Not on GitHub |
| `data/preprocessed/` | De-identified data that the analyses read |
| `data/data_dictionary.csv` | What every column in `data/preprocessed/` means |
| `analysis/` | Numbered Quarto files, run in order |
| `figures/` | Figures written by the analysis code |
| `writing/` | Manuscript, abstracts, posters |

## Reproducing the analyses

You need R, [Quarto](https://quarto.org), and these packages:

```r
install.packages(c("tidyverse", "here", "lme4"))
```

Open `study.Rproj` and render the files in `analysis/` in numbered order. They only need `data/preprocessed/`, which is included.

To run everything, starting from the raw data:

```bash
bash run_all.sh
```

## Participants and exclusions

[How many people took part, their ages, how many were excluded, and why.]

## Contributors

[Who did what: design, data collection, analysis, writing.]

## License

Code is under the MIT license (see `LICENSE`). Data and stimuli: [license, or "not for reuse"].
