import numpy as np

prices = np.array([250000, 310000, 199000, 420000, 285000])

print("Hello again from my Dockerized Python app!")
print("Number of houses:", len(prices))
print(f"Average price: {prices.mean():,.0f}")
print(f"Median price: {np.median(prices):,.0f}")
print("numpy version:", np.__version__)
