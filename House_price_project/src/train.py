"""Train a model on the train set, and record the run with MLflow."""

import os

import joblib
import mlflow
import pandas as pd
import yaml
from sklearn.ensemble import RandomForestRegressor
from sklearn.linear_model import LinearRegression

TRAIN_DATA = "data/processed/train.csv"
MODEL_PATH = "models/model.pkl"
RUN_ID_PATH = "models/run_id.txt"


def load_params():
    with open("config/params.yaml") as f:
        return yaml.safe_load(f)


def build_model(params):
    if params["model"] == "linear_regression":
        return LinearRegression()
    if params["model"] == "random_forest":
        return RandomForestRegressor(
            n_estimators=params["n_estimators"],
            max_depth=params["max_depth"],
            random_state=params["random_state"],
        )
    raise ValueError(f"Unknown model: {params['model']}")


def main():
    params = load_params()
    train_params = params["train"]

    train = pd.read_csv(TRAIN_DATA)
    X_train = train.drop(columns=["price"])
    y_train = train["price"]

    mlflow.set_experiment(train_params["experiment_name"])

    with mlflow.start_run() as run:
        # Record the settings of this run
        mlflow.log_param("model", train_params["model"])
        if train_params["model"] == "random_forest":
            mlflow.log_param("n_estimators", train_params["n_estimators"])
            mlflow.log_param("max_depth", train_params["max_depth"])
        mlflow.log_param("max_price", params["data"]["max_price"])
        mlflow.log_param("train_rows", len(train))

        model = build_model(train_params)
        model.fit(X_train, y_train)

        # Save the model for the evaluation stage, and inside the MLflow run
        os.makedirs("models", exist_ok=True)
        joblib.dump(model, MODEL_PATH)
        mlflow.sklearn.log_model(
            model, name="model", skops_trusted_types=["sklearn.tree._tree.Tree"]
        )

        # Keep the run id, so evaluate.py can add its metrics to the same run
        with open(RUN_ID_PATH, "w") as f:
            f.write(run.info.run_id)

    print("Trained model:", train_params["model"])
    print("MLflow run id:", run.info.run_id)


if __name__ == "__main__":
    main()