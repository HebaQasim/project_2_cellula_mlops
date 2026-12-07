# House Price Prediction - Reproducible ML Project

A house price model built to practice the MLOps workflow: tracking experiments with MLflow, versioning data with DVC, and making every result reproducible.

The model is kept simple on purpose. The focus of this project is on how the work is tracked, versioned and reproduced.

## Dataset

- Source: [House Price Prediction (Kaggle: shree1992/housedata)](https://www.kaggle.com/datasets/shree1992/housedata), file `data.csv`
- 4,600 house sales and 18 columns (price, bedrooms, bathrooms, living area, lot size, year built, city, ...)
- Target: `price`

What the data exploration found (`src/explore_data.py`, full output in `reports/data_exploration.txt`):

- There are no missing values.
- 49 houses have a price of 0, so they are removed.
- Prices are very skewed: most houses are under 1M, but a few go up to 26.59M.
- `sqft_living` has the highest correlation with price (0.43).
- All houses are in the USA, in 44 different cities.

![Price distribution](reports/price_distribution.png)

## Project structure

```
Reproducible_ml_project/
├── config/
│   └── params.yaml           # all settings: split, seed, model, max_price
├── data/
│   ├── raw/data.csv.dvc      # DVC pointer to the raw data (hash of data.csv)
│   └── processed/            # train.csv and test.csv, made by the pipeline
├── models/                   # model.pkl and run_id.txt, made by the pipeline
├── reports/                  # metrics, plots and screenshots
├── src/
│   ├── explore_data.py       # data exploration
│   ├── data_preprocessing.py # cleaning and train/test split
│   ├── train.py              # training + MLflow logging
│   └── evaluate.py           # metrics, plot + MLflow logging
├── dvc.yaml                  # the pipeline stages
├── dvc.lock                  # hashes of all inputs and outputs of the last run
├── main.py                   # runs the whole pipeline
└── requirements.txt          # pinned library versions
```

## How to run

1. Create a virtual environment (Python 3.10) and install the libraries:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

2. Download `data.csv` from the Kaggle link above and put it in `data/raw/`.
   The data is tracked by DVC and is not stored in git. This project has no DVC remote, so the data has to be downloaded once.

3. Run the pipeline:

```bash
python main.py
```

This runs `dvc repro` and prints the final metrics. `dvc repro` can also be used directly.

4. Open the MLflow UI to see and compare the runs:

```bash
mlflow ui
```

Then open http://127.0.0.1:5000

The current settings in `config/params.yaml` are the final ones: Linear Regression on data v2.

## Pipeline (DVC)

| Stage | Runs | Inputs | Outputs |
|---|---|---|---|
| preprocess | `src/data_preprocessing.py` | `data/raw/data.csv`, params `data` | `train.csv`, `test.csv` |
| train | `src/train.py` | `train.csv`, params `train` | `model.pkl`, `run_id.txt` |
| evaluate | `src/evaluate.py` | `test.csv`, `model.pkl`, `run_id.txt` | `metrics.json`, `actual_vs_predicted.png` |

DVC saves the hash of every input and output in `dvc.lock`, so `dvc repro` only reruns the stages whose inputs changed.

Preprocessing steps:

- Remove houses with a price of 0.
- If `max_price` is set, remove houses above it.
- Drop `date`, `street`, `statezip` and `country` (`country` is always USA, `street` is almost unique for every house, and `city` is kept as the location).
- One-hot encode `city`.
- Split into 80% train and 20% test with `random_state: 42`.

## Experiment tracking (MLflow)

Every training run is logged in the experiment `house-price-prediction`:

- Parameters: model type, `n_estimators` and `max_depth` (Random Forest only), `max_price`, number of training rows
- Metrics: MAE, MSE, RMSE, R²
- Artifacts: `metrics.json`, the actual vs predicted plot, and the trained model

The evaluate stage logs its metrics into the same run as the train stage, using the run id saved in `models/run_id.txt`.

### Experiments on data v1 (all prices)

| Model | MAE | RMSE | R² |
|---|---|---|---|
| Linear Regression | 131,459 | 218,880 | 0.68 |
| Random Forest (100 trees, max depth 10) | 142,199 | 317,365 | 0.32 |
| Random Forest (300 trees, max depth 20) | 129,293 | 283,831 | 0.46 |

RMSE is the main metric, because a very wrong price is worse than a few small errors and RMSE punishes large errors more.
Linear Regression is the best model by RMSE and R².
The deeper Random Forest has a slightly lower MAE, but a much higher RMSE, which means it makes a few very large errors, most likely on the very expensive houses.

MLflow runs:

![MLflow runs](reports/mlflow_runs.png)

Comparing the runs in the MLflow UI:

![MLflow compare](reports/mlflow_compare.png)

![MLflow parallel coordinates plot](reports/mlflow_parallel_plot.png)

## Data versioning (DVC)

The raw data is tracked with `dvc add`. Git only keeps `data/raw/data.csv.dvc`, which holds the md5 hash of the file, and the file itself is stored in the DVC cache.

Two data versions were made by changing `max_price` in `config/params.yaml`. Each version is a git commit with a tag:

| Version | Git tag | max_price | Houses after cleaning | Train / Test |
|---|---|---|---|---|
| v1 | `data-v1` | none | 4,551 | 3,640 / 911 |
| v2 | `data-v2` | 2,000,000 (removes 47 houses, about 1%) | 4,504 | 3,603 / 901 |

Linear Regression on both versions:

| Version | MAE | RMSE | R² |
|---|---|---|---|
| v1 | 131,459 | 218,880 | 0.68 |
| v2 | 99,788 | 151,326 | 0.69 |

The errors in dollars are much smaller in v2, but this comparison is not fully fair: v2 also removes the expensive houses from the test set, and these are the hardest houses to predict.
R² takes the spread of the test prices into account, and it almost did not change. So the model is about as good as before, and most of the drop in RMSE comes from an easier test set.
What v2 gives is a model built for 99% of the houses, without being pulled by a few very expensive ones. The cost is that it is not reliable for houses above 2M.

Actual vs predicted prices (v2):

![Actual vs predicted](reports/actual_vs_predicted.png)

### Retrieving a previous version

```bash
git checkout data-v1   # code, params, dvc.lock and metrics go back to v1
dvc checkout           # data and model go back to v1, from the DVC cache

git checkout master    # back to the latest version
dvc checkout
```

`git checkout` only changes the files that git tracks. The data and the model stay as they were until `dvc checkout` reads the hashes in `dvc.lock` and brings the matching files from the DVC cache.

Going back to v1 (the train set has 3,640 houses + the header line, and `dvc status` shows that everything matches):

![Retrieve v1](reports/dvc_retrieve_v1.png)

Going back to v2:

![Back to v2](reports/dvc_back_to_v2.png)

Note: this works here because the DVC cache has both versions. On a fresh clone without a DVC remote, run `dvc repro` after `git checkout data-v1` to rebuild v1 from the raw data.

## Reproducibility

- Fixed seeds: `random_state: 42` for the train/test split and for the Random Forest.
- All settings are in `config/params.yaml`, not inside the code.
- Library versions are pinned in `requirements.txt` (Python 3.10).
- The DVC pipeline and `dvc.lock` record exactly which data, code and settings produced each result.

Running `dvc repro` again with the same settings gave exactly the same metrics (MAE 131,458.59, RMSE 218,879.58). DVC also restored the trained model from its run cache instead of training it again.

## Notes

- The MLflow tracking data (`mlflow.db`, `mlruns/`) is not in the repository. It is about 80 MB because it keeps a copy of every trained model, and it contains paths that only work on my machine. The screenshots in `reports/` show the runs instead.
- There is no DVC remote, so the data and models are only in the local DVC cache.

## Next steps

- Add the zip code from `statezip` as a feature. It gives a more exact location than `city`, and location is a big part of a house price.
- Add a DVC remote (for example Google Drive) so the data versions can be shared with `dvc push` and `dvc pull`.