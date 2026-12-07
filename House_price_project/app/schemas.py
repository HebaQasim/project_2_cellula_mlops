"""The shape of the data that the API accepts and returns."""

from pydantic import BaseModel, Field


class HouseFeatures(BaseModel):
    bedrooms: float = Field(ge=0, le=20)
    bathrooms: float = Field(ge=0, le=10)
    sqft_living: int = Field(gt=0)
    sqft_lot: int = Field(gt=0)
    floors: float = Field(ge=1, le=4)
    waterfront: int = Field(ge=0, le=1)
    view: int = Field(ge=0, le=4)
    condition: int = Field(ge=1, le=5)
    sqft_above: int = Field(ge=0)
    sqft_basement: int = Field(ge=0)
    yr_built: int = Field(ge=1800, le=2026)
    yr_renovated: int = Field(ge=0, le=2026)
    city: str

    # The example that Swagger shows in "Try it out"
    model_config = {
        "json_schema_extra": {
            "examples": [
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
                    "city": "Seattle",
                }
            ]
        }
    }


class PredictionResponse(BaseModel):
    predicted_price: float