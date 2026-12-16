# Data

- `raw/`: files exactly as downloaded, which may identify participants. Not on GitHub.
- `preprocessed/`: de-identified tables made by `preprocessing/`. The analyses read only these.
- `data_dictionary.csv`: one row for every column of every file in `preprocessed/`.

| File | One row is |
|---|---|
| `level-participants_data.csv` | one participant, including those excluded |
| `level-trials_data.csv` | one trial from one participant |

The example data are simulated. No real children took part.
