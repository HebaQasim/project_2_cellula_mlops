"""Tests for the model prediction and the FastAPI endpoints."""

import pytest

from src.predict import predict_price


# ----- predict_price -----

def test_predict_price_returns_a_number(model, valid_house):
    price = predict_price(model, valid_house)
    assert isinstance(price, float)


def test_predict_price_is_in_a_realistic_range(model, valid_house):
    price = predict_price(model, valid_house)
    # The model was trained on houses up to 2,000,000 USD
    assert 0 < price < 2000000


def test_predict_price_gives_the_expected_value(model, valid_house):
    # The price the week 1 model gives for this house. If the model changes, this test shows it.
    price = predict_price(model, valid_house)
    assert price == pytest.approx(500106.82, abs=1)


def test_predict_price_depends_on_the_city(model, valid_house):
    seattle_price = predict_price(model, valid_house)
    valid_house["city"] = "Bellevue"
    bellevue_price = predict_price(model, valid_house)
    assert bellevue_price != seattle_price


def test_predict_price_rejects_unknown_city(model, valid_house):
    valid_house["city"] = "Paris"
    with pytest.raises(ValueError):
        predict_price(model, valid_house)


# ----- FastAPI endpoints -----

def test_health(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_predict_endpoint_valid_house(client, valid_house):
    response = client.post("/predict", json=valid_house)
    assert response.status_code == 200
    assert response.json()["predicted_price"] == pytest.approx(500106.82, abs=1)


def test_predict_endpoint_unknown_city(client, valid_house):
    valid_house["city"] = "Paris"
    response = client.post("/predict", json=valid_house)
    assert response.status_code == 422
    assert response.json()["detail"] == "Unknown city: Paris"


def test_predict_endpoint_negative_area(client, valid_house):
    valid_house["sqft_living"] = -50
    response = client.post("/predict", json=valid_house)
    assert response.status_code == 422
    assert response.json()["detail"][0]["loc"] == ["body", "sqft_living"]


def test_predict_endpoint_missing_field(client, valid_house):
    del valid_house["city"]
    response = client.post("/predict", json=valid_house)
    assert response.status_code == 422
    assert response.json()["detail"][0]["type"] == "missing"


def test_predict_endpoint_wrong_type(client, valid_house):
    valid_house["bedrooms"] = "three"
    response = client.post("/predict", json=valid_house)
    assert response.status_code == 422
    assert response.json()["detail"][0]["type"] == "float_parsing"


def test_predict_batch_endpoint(client, valid_house):
    second_house = valid_house.copy()
    second_house["city"] = "Bellevue"
    response = client.post("/predict/batch", json=[valid_house, second_house])
    assert response.status_code == 200
    prices = response.json()
    assert len(prices) == 2
    assert prices[1]["predicted_price"] > prices[0]["predicted_price"]