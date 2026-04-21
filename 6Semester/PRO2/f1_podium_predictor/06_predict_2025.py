"""
06_predict_2025.py
==================
Step 6: Live Podium Predictions for the 2025 F1 Season

Loads the best trained model and applies it to qualifying data
fetched live from the FastF1 API before each race weekend.

Usage
-----
Before each race, update ROUND to the current race number on the calendar,
then run:
    python 06_predict_2025.py

Output
------
Console: ranked list of drivers by predicted podium probability
File:    data/predictions/<year>_round<N>_<EventName>.csv
"""

import os
import fastf1
import pandas as pd
import numpy as np
import joblib

fastf1.Cache.enable_cache("data/cache")
os.makedirs("data/predictions", exist_ok=True)

# ---------------------------------------------------------------
# Load best model and metadata
# ---------------------------------------------------------------
best_model = joblib.load("data/models/best_model.pkl")
meta = joblib.load("data/models/model_meta.pkl")

FEATURES = meta["features"]
MODEL_NAME = meta["model_name"]

print(f"Model loaded: {MODEL_NAME}")
print(f"Features used: {FEATURES}\n")

# Historical data for computing context-dependent features
df_hist = pd.read_csv("data/processed/f1_features.csv")

CIRCUIT_TYPE = {
    "Monaco": "street",
    "Singapore": "street",
    "Baku": "street",
    "Jeddah": "street",
    "Las Vegas": "street",
    "Miami": "street",
    "Melbourne": "classic",
    "Monza": "classic",
    "Silverstone": "classic",
    "Spa": "classic",
    "Suzuka": "classic",
    "Bahrain": "classic",
    "Imola": "classic",
    "Barcelona": "classic",
    "Zandvoort": "classic",
    "Hungaroring": "classic",
    "Austin": "classic",
    "Mexico City": "classic",
    "São Paulo": "classic",
    "Abu Dhabi": "classic",
}


def predict_race(year: int, round_number: int) -> pd.DataFrame:
    """
    Fetches qualifying data from FastF1 and predicts podium probabilities.

    Parameters
    ----------
    year         : F1 season year (e.g. 2025)
    round_number : Race round number in the F1 calendar

    Returns
    -------
    DataFrame sorted by predicted podium probability (descending)
    """
    print(f"Fetching qualifying data: {year}, Round {round_number} ...")

    try:
        quali = fastf1.get_session(year, round_number, "Q")
        quali.load(laps=True, telemetry=False, weather=False, messages=False)
    except Exception as e:
        print(f"ERROR: Failed to fetch session data – {e}")
        return None

    event_name = quali.event["EventName"]
    circuit = quali.event["Location"]
    circuit_type = CIRCUIT_TYPE.get(circuit, "classic")

    # Best qualifying lap per driver
    best_quali = (
        quali.laps.pick_quicklaps()
        .groupby("Driver")["LapTime"]
        .min()
        .reset_index()
        .rename(columns={"LapTime": "BestQualiTime"})
    )
    best_quali["BestQualiTime_s"] = best_quali["BestQualiTime"].dt.total_seconds()

    # Grid positions
    grid = quali.results[["Abbreviation", "Position"]].rename(
        columns={"Abbreviation": "Driver", "Position": "GridPosition"}
    )

    df_race = best_quali.merge(grid, on="Driver", how="inner")

    # Feature: RelativeQualiGap
    session_avg = df_race["BestQualiTime_s"].mean()
    df_race["RelativeQualiGap"] = df_race["BestQualiTime_s"] - session_avg

    # Feature: DriverCircuitWinRate (from historical data)
    def get_circuit_win_rate(driver: str) -> float:
        past = df_hist[
            (df_hist["Driver"] == driver) &
            (df_hist["Circuit"] == circuit)
        ]
        return past["OnPodium"].mean() if len(past) > 0 else 0.0

    df_race["DriverCircuitWinRate"] = df_race["Driver"].apply(get_circuit_win_rate)

    # Feature: CircuitType_enc
    df_race["CircuitType_enc"] = int(circuit_type == "street")

    # Feature: DriverAvgFinish_5 (last 5 races from historical data)
    def get_avg_finish(driver: str) -> float:
        past = df_hist[df_hist["Driver"] == driver].tail(5)
        return past["FinishPosition"].mean() if len(past) > 0 else 10.0

    df_race["DriverAvgFinish_5"] = df_race["Driver"].apply(get_avg_finish)

    # Predict podium probabilities
    X_pred = df_race[FEATURES]
    df_race["PodiumProbability"] = best_model.predict_proba(X_pred)[:, 1]
    df_race["PredictedPodium"] = best_model.predict(X_pred)

    # Sort by probability
    result = (
        df_race[[
            "Driver", "GridPosition", "BestQualiTime_s",
            "DriverCircuitWinRate", "PodiumProbability", "PredictedPodium"
        ]]
        .sort_values("PodiumProbability", ascending=False)
        .reset_index(drop=True)
    )
    result.index += 1

    # Save predictions
    safe_event = event_name.replace(" ", "_")
    filename = f"data/predictions/{year}_round{round_number:02d}_{safe_event}.csv"
    result.to_csv(filename)

    # Print summary
    print(f"\nPodium Prediction – {event_name} {year}")
    print("=" * 55)
    podium_pred = result[result["PredictedPodium"] == 1]
    print(podium_pred[["Driver", "GridPosition", "PodiumProbability"]].to_string())
    print(f"\nFull results saved to: {filename}")

    return result


# ---------------------------------------------------------------
# Run prediction – update ROUND before each race weekend
# ---------------------------------------------------------------
if __name__ == "__main__":
    YEAR = 2025
    ROUND = 1   # <-- update this to the current race round number

    result = predict_race(YEAR, ROUND)

    if result is not None:
        print("\nFull driver ranking by podium probability:")
        print(
            result[["Driver", "GridPosition", "PodiumProbability"]]
            .to_string()
        )
