"""Evaluate the trained model on the test set, and add the results to its MLflow run."""

import json
import os

import joblib
import matplotlib.pyplot as plt
import mlflow
import numpy as np
import pandas as pd
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score

TEST_DATA = "data/processed/test.csv"
MODEL_PATH = "models/model.pkl"
RUN_ID_PATH = "models/run_id.txt"
METRICS_PATH = "reports/metrics.json"
PLOT_PATH = "reports/actual_vs_predicted.png"


def main():
    test = pd.read_csv(TEST_DATA)
    X_test = test.drop(columns=["price"])
    y_test = test["price"]

    model = joblib.load(MODEL_PATH)
    predictions = model.predict(X_test)

    mse = mean_squared_error(y_test, predictions)
    metrics = {
        "mae": mean_absolute_error(y_test, predictions),
        "mse": mse,
        "rmse": np.sqrt(mse),
        "r2": r2_score(y_test, predictions),
    }

    # Save the metrics in a file
    os.makedirs("reports", exist_ok=True)
    with open(METRICS_PATH, "w") as f:
        json.dump(metrics, f, indent=4)

    # Plot: each dot is a house; on the red line, predicted price = actual price
    plt.scatter(y_test, predictions, alpha=0.4)
    line = [y_test.min(), y_test.max()]
    plt.plot(line, line, color="red")
    plt.xlabel("Actual price (USD)")
    plt.ylabel("Predicted price (USD)")
    plt.title("Actual vs predicted prices on the test set")
    plt.savefig(PLOT_PATH)

    # Add the metrics and the plot to the same run that train.py started
    with open(RUN_ID_PATH) as f:
        run_id = f.read().strip()

    with mlflow.start_run(run_id=run_id):
        mlflow.log_metrics(metrics)
        mlflow.log_artifact(METRICS_PATH)
        mlflow.log_artifact(PLOT_PATH)

    for name, value in metrics.items():
        print(f"{name}: {value:,.2f}")


if __name__ == "__main__":
    main()