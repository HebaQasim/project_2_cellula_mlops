"""Tests for the data preprocessing functions in src/data_preprocessing.py."""

import pandas as pd
import pytest

from src.data_preprocessing import clean_data, prepare_input


@pytest.fixture
def raw_data():
    # Three made-up houses with the same columns as data/raw/data.csv
    return pd.DataFrame({
        "date": ["2014-05-02 00:00:00"] * 3,
        "price": [0.0, 300000.0, 3000000.0],
        "bedrooms": [3.0, 2.0, 5.0],
        "bathrooms": [2.0, 1.0, 3.5],
        "sqft_living": [1800, 900, 4000],
        "sqft_lot": [5000, 3000, 9000],
        "floors": [1.0, 1.0, 2.0],
        "waterfront": [0, 0, 1],
        "view": [0, 0, 4],
        "condition": [3, 4, 5],
        "sqft_above": [1800, 900, 3000],
        "sqft_basement": [0, 0, 1000],
        "yr_built": [1990, 1955, 2005],
        "yr_renovated": [0, 2000, 0],
        "street": ["1 Main St", "2 Oak St", "3 Lake Rd"],
        "city": ["Seattle", "Kent", "Seattle"],
        "statezip": ["WA 98103", "WA 98030", "WA 98103"],
        "country": ["USA"] * 3,
    })


# ----- clean_data -----

def test_clean_data_removes_zero_price(raw_data):
    df = clean_data(raw_data, max_price=None)
    assert (df["price"] > 0).all()
    assert len(df) == 2


def test_clean_data_removes_prices_above_max(raw_data):
    df = clean_data(raw_data, max_price=2000000)
    assert df["price"].max() <= 2000000
    assert len(df) == 1


def test_clean_data_drops_unused_columns(raw_data):
    df = clean_data(raw_data, max_price=None)
    for column in ["date", "street", "statezip", "country"]:
        assert column not in df.columns


def test_clean_data_turns_city_into_columns(raw_data):
    df = clean_data(raw_data, max_price=None)
    assert "city" not in df.columns
    assert "city_Seattle" in df.columns
    assert "city_Kent" in df.columns


# ----- prepare_input -----

def test_prepare_input_has_the_model_columns_in_order(valid_house, feature_names):
    df = prepare_input(valid_house, feature_names)
    assert df.shape == (1, 56)
    assert list(df.columns) == feature_names


def test_prepare_input_sets_only_the_house_city(valid_house, feature_names):
    df = prepare_input(valid_house, feature_names)
    city_columns = [name for name in feature_names if name.startswith("city_")]
    assert df["city_Seattle"].iloc[0] == 1
    assert df[city_columns].sum(axis=1).iloc[0] == 1


def test_prepare_input_keeps_the_numbers(valid_house, feature_names):
    df = prepare_input(valid_house, feature_names)
    assert df["sqft_living"].iloc[0] == 1800
    assert df["bedrooms"].iloc[0] == 3


def test_prepare_input_rejects_unknown_city(valid_house, feature_names):
    valid_house["city"] = "Paris"
    with pytest.raises(ValueError, match="Unknown city"):
        prepare_input(valid_house, feature_names)