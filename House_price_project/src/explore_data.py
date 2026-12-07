"""Data exploration: a first look at the house price data before preparing it."""

import pandas as pd
import matplotlib.pyplot as plt

df = pd.read_csv("data/raw/data.csv")

print("Rows and columns:", df.shape)
print()
print("Column types:")
print(df.dtypes)
print()
print("Missing values in each column:")
print(df.isnull().sum())
print()
print("Price summary:")
print(df["price"].describe())
print()
print("Houses with price 0:", (df["price"] == 0).sum())
print()
print("Number of different cities:", df["city"].nunique())
print("Countries:", df["country"].unique())
print()
print("Correlation of each numeric column with price:")
print(df.corr(numeric_only=True)["price"].sort_values(ascending=False))

# Price distribution (houses with price 0 are left out)
plt.hist(df.loc[df["price"] > 0, "price"], bins=50)
plt.xlabel("Price (USD)")
plt.ylabel("Number of houses")
plt.title("House price distribution")
plt.savefig("reports/price_distribution.png")
print()
print("Saved the plot to reports/price_distribution.png")