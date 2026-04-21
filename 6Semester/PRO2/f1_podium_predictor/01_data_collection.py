"""
01_data_collection.py
=====================
Step 1: Historical F1 Data Collection via FastF1 API
Seasons: 2022, 2023, 2024
Data collected: race results, qualifying lap times, grid positions

Output
------
data/raw/f1_historical_data.csv
"""

import os
import fastf1
import pandas as pd

# Enable local cache to speed up repeated runs
fastf1.Cache.enable_cache("data/cache")
os.makedirs("data/cache", exist_ok=True)
os.makedirs("data/raw", exist_ok=True)

# Circuit classification: street circuits vs. classic race tracks
# This categorical variable is a key differentiator in feature engineering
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

SEASONS = [2022, 2023, 2024]

all_records = []

for year in SEASONS:
    schedule = fastf1.get_event_schedule(year, include_testing=False)

    for _, event in schedule.iterrows():
        round_number = event["RoundNumber"]
        circuit_name = event["Location"]

        print(f"[{year}] Round {round_number}: {event['EventName']} – {circuit_name}")

        try:
            # --- Qualifying data ---
            quali = fastf1.get_session(year, round_number, "Q")
            quali.load(laps=True, telemetry=False, weather=False, messages=False)

            # Best qualifying lap time per driver
            best_quali = (
                quali.laps
                .pick_quicklaps()
                .groupby("Driver")["LapTime"]
                .min()
                .reset_index()
                .rename(columns={"LapTime": "BestQualiTime"})
            )
            # Convert timedelta to seconds
            best_quali["BestQualiTime_s"] = best_quali["BestQualiTime"].dt.total_seconds()

            # Grid (starting) position
            grid = quali.results[["Abbreviation", "Position"]].rename(
                columns={"Abbreviation": "Driver", "Position": "GridPosition"}
            )

            # --- Race data ---
            race = fastf1.get_session(year, round_number, "R")
            race.load(laps=False, telemetry=False, weather=False, messages=False)

            race_results = race.results[["Abbreviation", "Position", "Points"]].rename(
                columns={"Abbreviation": "Driver", "Position": "FinishPosition"}
            )

            # --- Merge all ---
            merged = best_quali.merge(grid, on="Driver", how="inner")
            merged = merged.merge(race_results, on="Driver", how="inner")

            merged["Year"] = year
            merged["Round"] = round_number
            merged["EventName"] = event["EventName"]
            merged["Circuit"] = circuit_name
            merged["CircuitType"] = CIRCUIT_TYPE.get(circuit_name, "classic")

            # Target variable: 1 = podium (Top 3), 0 = outside podium
            merged["OnPodium"] = (merged["FinishPosition"] <= 3).astype(int)

            all_records.append(merged)

        except Exception as e:
            print(f"  WARNING: Skipped round {round_number} ({e})")
            continue

# Save to CSV
df = pd.concat(all_records, ignore_index=True)
df.to_csv("data/raw/f1_historical_data.csv", index=False)

print(f"\nData collection complete.")
print(f"Total records saved: {len(df)}")
print(f"Output: data/raw/f1_historical_data.csv")
print(f"\nTarget class distribution:\n{df['OnPodium'].value_counts()}")
print(df.head())
