"""Load the trained model and predict the price of one house."""

import joblib

from src.data_preprocessing import prepare_input

MODEL_PATH = "models/model.pkl"


def load_model(path=MODEL_PATH):
    return joblib.load(path)


def predict_price(model, house):
    feature_names = list(model.feature_names_in_)
    features = prepare_input(house, feature_names)
    price = model.predict(features)[0]
    return float(price)