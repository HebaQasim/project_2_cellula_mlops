"""FastAPI app that serves the house price model."""

from fastapi import FastAPI, HTTPException

from app.schemas import HouseFeatures, PredictionResponse
from src.predict import load_model, predict_price

app = FastAPI(title="House Price Prediction API")

# Load the model once, when the app starts, not on every request
model = load_model()


def get_price(house):
    try:
        price = predict_price(model, house.model_dump())
    except ValueError as error:
        # An unknown city is bad input from the user, not a problem in the server
        raise HTTPException(status_code=422, detail=str(error))
    return round(price, 2)


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/predict", response_model=PredictionResponse)
def predict(house: HouseFeatures):
    return {"predicted_price": get_price(house)}


@app.post("/predict/batch", response_model=list[PredictionResponse])
def predict_batch(houses: list[HouseFeatures]):
    prices = []
    for house in houses:
        prices.append({"predicted_price": get_price(house)})
    return prices