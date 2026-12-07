"""Shared test data (fixtures) that every test file can use."""

import pytest
from fastapi.testclient import TestClient

from app.main import app
from src.predict import load_model


@pytest.fixture
def valid_house():
    return {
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
        "city": "Seattle",
    }


@pytest.fixture
def model():
    return load_model()


@pytest.fixture
def feature_names(model):
    return list(model.feature_names_in_)


@pytest.fixture
def client():
    return TestClient(app)