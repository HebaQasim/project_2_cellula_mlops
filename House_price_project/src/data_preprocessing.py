"""Prepare the raw house data for training, and save the train and test sets."""

import os

import pandas as pd
import yaml
from sklearn.model_selection import train_test_split

RAW_DATA = "data/raw/data.csv"
PROCESSED_DIR = "data/processed"


def load_params():
    with open("config/params.yaml") as f:
        return yaml.safe_load(f)


def clean_data(df, max_price):
    # A price of 0 is not a real sale price
    df = df[df["price"] > 0]

    # Optional: remove very expensive houses (outliers)
    if max_price is not None:
        df = df[df["price"] <= max_price]

    # Columns that do not help the model
    df = df.drop(columns=["date", "street", "statezip", "country"])

    # Turn the city names into 0/1 columns (one-hot encoding)
    df = pd.get_dummies(df, columns=["city"], dtype=int)

    return df

def prepare_input(house, feature_names):
    """Turn one house (a dict of raw values) into a one-row table with the model's columns."""
    # A city the model never saw has no column, so its price cannot be predicted
    if f"city_{house['city']}" not in feature_names:
        raise ValueError(f"Unknown city: {house['city']}")

    df = pd.DataFrame([house])

    # The same one-hot encoding as in clean_data
    df = pd.get_dummies(df, columns=["city"], dtype=int)

    # Add the missing city columns as 0, and put all the columns in the training order
    df = df.reindex(columns=feature_names, fill_value=0)

    return df


def main():
    params = load_params()["data"]

    df = pd.read_csv(RAW_DATA)
    print("Raw data:", df.shape)

    df = clean_data(df, params["max_price"])
    print("After cleaning:", df.shape)

    train, test = train_test_split(
        df, test_size=params["test_size"], random_state=params["random_state"]
    )

    os.makedirs(PROCESSED_DIR, exist_ok=True)
    train.to_csv(f"{PROCESSED_DIR}/train.csv", index=False)
    test.to_csv(f"{PROCESSED_DIR}/test.csv", index=False)
    print("Train set:", train.shape)
    print("Test set:", test.shape)


if __name__ == "__main__":
    main()