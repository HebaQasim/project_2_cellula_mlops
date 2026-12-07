# House Price Prediction - From a Reproducible Pipeline to a Deployable API

A house price model built in two steps of the Cellula MLOps internship:

- **Week 1:** a reproducible ML workflow. Experiments are tracked with MLflow, data is versioned with DVC, and a DVC pipeline rebuilds every result.
- **Week 2:** the trained model is served through a FastAPI app with Pydantic validation, packed in a Docker image, and checked by an automated Pytest suite.

The model is kept simple on purpose (Linear Regression). The focus of this project is on how the work is tracked, served, packaged and tested.

## Quick start with Docker

```bash
docker build -t house-price-api:1.0 .
docker run -d --name house-api -p 8000:8000 house-price-api:1.0
```

Open http://localhost:8000/docs to use the Swagger UI, or send the example house from the terminal:

```bash
curl -s -X POST localhost:8000/predict -H "Content-Type: application/json" -d @sample_house.json
```

Response:

```json
{"predicted_price": 500106.82}
```

Only Docker is needed on the machine. The image has Python 3.10, the libraries, the code and the trained model.

## Prediction API (FastAPI)

| Method | Path | Input | Output |
|---|---|---|---|
| GET | `/health` | nothing | `{"status": "ok"}` |
| POST | `/predict` | one house | `{"predicted_price": 500106.82}` |
| POST | `/predict/batch` | a list of houses | a list of predicted prices, in the same order |

Request body for one house (the same as `sample_house.json`):

```json
{
  "bedrooms": 3,
  "bathrooms": 2.0,
  "sqft_living": 1800,
  "sqft_lot": 5000,
  "floors": 1.0,
  "waterfront": 0,
  "view": 0,
  "condition": 3,
  "sqft_above": 1800,
  "sqft_basement": 0,
  "yr_built": 1990,
  "yr_renovated": 0,
  "city": "Seattle"
}
```

Prices are in USD.

### How a request is handled

1. **Pydantic** (`app/schemas.py`) checks every field: required fields, types and allowed ranges.
2. **`prepare_input`** (`src/data_preprocessing.py`) turns the house into the 56 columns the model was trained on.
3. **`predict_price`** (`src/predict.py`) gets the price from `models/model.pkl`. The model is loaded once, when the app starts.

Step 2 is needed because the model was trained on 12 number columns and 44 one-hot city columns (`city_Seattle`, `city_Kent`, ...). A user sends one city name, so `pd.get_dummies` on one house makes only one city column, 13 columns in total, and the model rejects it. `prepare_input` uses `reindex` to add the missing city columns as 0 and to put all the columns in the training order.

### Input validation

| Rule | Bad value | Response |
|---|---|---|
| All 13 fields are required | no `city` | 422, type `missing` |
| Numbers must be numbers | `"bedrooms": "three"` | 422, type `float_parsing` |
| `sqft_living` and `sqft_lot` must be above 0 | `"sqft_living": -50` | 422, type `greater_than` |
| `condition` 1 to 5, `view` 0 to 4, `waterfront` 0 or 1, `floors` 1 to 4 | `"condition": 9` | 422 |
| `city` must be one of the 44 cities the model knows | `"city": "Paris"` | 422, `"Unknown city: Paris"` |

Pydantic errors return a list of problems, each with the field name in `loc`. An unknown city is found later, in `prepare_input`, and the endpoint turns its `ValueError` into a 422 with one message.
So a wrong input never reaches the model, and it never causes a 500 server error.

### Run the API without Docker

```bash
source .venv/bin/activate
uvicorn app.main:app --reload
```

Then open http://localhost:8000/docs. The example in "Try it out" is a valid house.

## Docker

What the `Dockerfile` does, and why:

- Starts from `python:3.10.22-slim`, a pinned tag with the same Python version that was used for training.
- Installs only `requirements-api.txt`: the 8 libraries the API needs. MLflow, DVC, matplotlib and pytest are for training and testing, so they are not in the image. The image is 656 MB on disk (149 MB compressed), which is smaller than the full virtual environment alone (870 MB).
- Uses `scikit-learn==1.7.2`, the same version that saved `model.pkl`, so the pickle loads correctly.
- Copies and installs `requirements-api.txt` before the code, so a change in the code does not reinstall the libraries (build cache).
- Copies only `src/`, `app/` and `models/model.pkl`. The `.dockerignore` keeps `.venv`, the data, the MLflow runs and the reports out of the build context, so only 19 kB is sent to Docker.
- Runs uvicorn with `--host 0.0.0.0`, because requests reach the container from Docker's network (`172.17.0.1` in the logs), not from its own localhost.

The image was also built from a fresh clone of this repository, to check that everything the build needs is in Git.

## Tests (Pytest)

```bash
pytest -v
```

20 tests, all passing:

| File | What it tests |
|---|---|
| `tests/conftest.py` | Shared fixtures: a valid house, the loaded model, its feature names, and a FastAPI `TestClient` |
| `tests/test_preprocessing.py` | `clean_data`: removes price 0 and prices above `max_price`, drops the unused columns, one-hot encodes `city`. `prepare_input`: 56 columns in the training order, only the house's city is 1, the numbers are kept, an unknown city is rejected |
| `tests/test_model.py` | `predict_price`: returns a float, in a realistic range, the expected value (500,106.82) for the sample house, depends on the city, rejects an unknown city. The endpoints: health, a valid house, an unknown city, a negative area, a missing field, a wrong type, and a batch of two houses |

The expected value test also protects the model: if the model is retrained and its predictions change, this test fails.

The two warnings in the pytest output come from inside FastAPI and Starlette (deprecation notices). They are not from this project's code.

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
House_price_project/
├── app/
│   ├── main.py               # FastAPI app: /health, /predict, /predict/batch
│   └── schemas.py            # Pydantic models for the request and the response
├── config/
│   └── params.yaml           # all settings: split, seed, model, max_price
├── data/
│   ├── raw/data.csv.dvc      # DVC pointer to the raw data (hash of data.csv)
│   └── processed/            # train.csv and test.csv, made by the pipeline
├── models/
│   └── model.pkl             # the trained model, made by the pipeline and kept in Git for Docker
├── reports/                  # metrics, plots and screenshots
├── src/
│   ├── explore_data.py       # data exploration
│   ├── data_preprocessing.py # cleaning, train/test split, and prepare_input for one house
│   ├── predict.py            # loads the model and predicts the price of one house
│   ├── train.py              # training + MLflow logging
│   └── evaluate.py           # metrics, plot + MLflow logging
├── tests/
│   ├── __init__.py
│   ├── conftest.py           # shared fixtures
│   ├── test_preprocessing.py
│   └── test_model.py
├── .dockerignore
├── Dockerfile
├── dvc.yaml                  # the pipeline stages
├── dvc.lock                  # hashes of all inputs and outputs of the last run
├── main.py                   # runs the whole pipeline
├── requirements.txt          # all pinned libraries: training, API and tests
├── requirements-api.txt      # only the libraries the API needs (used by Docker)
└── sample_house.json         # an example request for /predict
```

## Train the model again (DVC pipeline)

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
For example, adding `prepare_input` to `src/data_preprocessing.py` made DVC run the preprocess stage again. It produced the same train and test files, so DVC skipped training and evaluation.

`model.pkl` has `cache: false` in `dvc.yaml`, like `metrics.json`. DVC still knows that it is an output of the pipeline, but Git stores it, so the Docker image can be built from a fresh clone. The model is only 2.6 kB. The data stays in DVC.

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

Two data versions were made by changing `max_price` in `config/params.yaml`. Each version is a git commit with a tag. The tags are in the week 1 repository, [project_1_cellula_mlops](https://github.com/HebaQasim/project_1_cellula_mlops), where this project started.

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

### Retrieving a previous version (in the week 1 repository)

```bash
git checkout data-v1   # code, params, dvc.lock and metrics go back to v1
dvc checkout           # data and model go back to v1, from the DVC cache

git checkout main      # back to the latest version
dvc checkout
```

`git checkout` only changes the files that git tracks. The data and the model stay as they were until `dvc checkout` reads the hashes in `dvc.lock` and brings the matching files from the DVC cache.

Going back to v1 (the train set has 3,640 houses + the header line, and `dvc status` shows that everything matches):

![Retrieve v1](reports/dvc_retrieve_v1.png)

Going back to v2:

![Back to v2](reports/dvc_back_to_v2.png)

Note: this works there because the DVC cache has both versions. On a fresh clone without a DVC remote, run `dvc repro` after `git checkout data-v1` to rebuild v1 from the raw data.

## Reproducibility

- Fixed seeds: `random_state: 42` for the train/test split and for the Random Forest.
- All settings are in `config/params.yaml`, not inside the code.
- Library versions are pinned in `requirements.txt` (Python 3.10), and `requirements-api.txt` uses the same versions.
- The DVC pipeline and `dvc.lock` record exactly which data, code and settings produced each result.
- The same house gets the same price in the virtual environment and in the Docker container (500,106.82 for `sample_house.json`).

Running `dvc repro` again with the same settings gave exactly the same metrics (MAE 131,458.59, RMSE 218,879.58). DVC also restored the trained model from its run cache instead of training it again.

## Notes

- The MLflow tracking data (`mlflow.db`, `mlruns/`) is not in the repository. It keeps a copy of every trained model, and it contains paths that only work on my machine. The screenshots in `reports/` show the runs instead.
- There is no DVC remote, so the data is only in the local DVC cache. The trained model is in Git (see the Pipeline section).

## Next steps

- Add the zip code from `statezip` as a feature. It gives a more exact location than `city`, and location is a big part of a house price.
- Add a DVC remote (for example Google Drive) so the data versions can be shared with `dvc push` and `dvc pull`.
- Run the tests automatically on every push with GitHub Actions, and build the Docker image only if they pass.
