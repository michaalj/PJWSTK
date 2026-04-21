"""
03_feature_engineering.py
=========================
Step 3: Feature Engineering
Creates six features used for model training:

  GridPosition          – starting grid position
  BestQualiTime_s       – best qualifying lap time in seconds
  RelativeQualiGap      – driver's quali time minus session average (relative pace)
  DriverCircuitWinRate  – historical podium rate for this driver at this circuit
  CircuitType_enc       – encoded circuit type: street=1, classic=0
  DriverAvgFinish_5     – rolling average finish position over last 5 races

Note: DriverCircuitWinRate is computed using only past data to prevent data leakage.

Output
------
data/processed/f1_features.csv
"""

import os
import pandas as pd
import numpy as np

os.makedirs("data/processed", exist_ok=True)

df = pd.read_csv("data/raw/f1_historical_data.csv")

# ---------------------------------------------------------------
# Feature 1: RelativeQualiGap
# How much faster or slower the driver is compared to the session average.
# Negative = faster than average (positive signal for podium)
# ---------------------------------------------------------------
session_avg_quali = df.groupby(["Year", "Round"])["BestQualiTime_s"].transform("mean")
df["RelativeQualiGap"] = df["BestQualiTime_s"] - session_avg_quali

# ---------------------------------------------------------------
# Feature 2: DriverCircuitWinRate
# Fraction of past races at this circuit where the driver finished on the podium.
# Only uses data from BEFORE the current event to avoid data leakage.
# ---------------------------------------------------------------
df_sorted = df.sort_values(["Year", "Round"]).copy()

circuit_win_rates = []
for idx, row in df_sorted.iterrows():
    past = df_sorted[
        (df_sorted["Driver"] == row["Driver"]) &
        (df_sorted["Circuit"] == row["Circuit"]) &
        (
            (df_sorted["Year"] < row["Year"]) |
            ((df_sorted["Year"] == row["Year"]) & (df_sorted["Round"] < row["Round"]))
        )
    ]
    if len(past) == 0:
        circuit_win_rates.append(0.0)  # no history – neutral value
    else:
        circuit_win_rates.append(past["OnPodium"].mean())

df_sorted["DriverCircuitWinRate"] = circuit_win_rates

# ---------------------------------------------------------------
# Feature 3: CircuitType_enc
# Binary encoding of circuit type: 1 = street circuit, 0 = classic track
# ---------------------------------------------------------------
df_sorted["CircuitType_enc"] = (df_sorted["CircuitType"] == "street").astype(int)

# ---------------------------------------------------------------
# Feature 4: DriverAvgFinish_5
# Rolling mean of the driver's finish position over the last 5 races.
# shift(1) ensures the current race is not included (no leakage).
# ---------------------------------------------------------------
df_sorted = df_sorted.sort_values(["Driver", "Year", "Round"])
df_sorted["DriverAvgFinish_5"] = (
    df_sorted.groupby("Driver")["FinishPosition"]
    .transform(lambda x: x.shift(1).rolling(window=5, min_periods=1).mean())
)
# Fill NaN for drivers with no rolling history (first races)
median_finish = df_sorted["DriverAvgFinish_5"].median()
df_sorted["DriverAvgFinish_5"] = df_sorted["DriverAvgFinish_5"].fillna(median_finish)

# ---------------------------------------------------------------
# Final feature set
# ---------------------------------------------------------------
FEATURES = [
    "GridPosition",
    "BestQualiTime_s",
    "RelativeQualiGap",
    "DriverCircuitWinRate",
    "CircuitType_enc",
    "DriverAvgFinish_5",
]
TARGET = "OnPodium"

METADATA = ["Driver", "Year", "Round", "EventName", "Circuit"]

df_final = df_sorted[FEATURES + [TARGET] + METADATA].copy()
df_final = df_final.dropna(subset=FEATURES)

df_final.to_csv("data/processed/f1_features.csv", index=False)

print("Feature engineering complete.")
print(f"Dataset shape: {df_final.shape}")
print(f"\nFeature statistics:\n{df_final[FEATURES].describe().round(3)}")
print(f"\nSample records:")
print(df_final.head(10).to_string())
