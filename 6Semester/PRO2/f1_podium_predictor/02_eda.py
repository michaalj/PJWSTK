"""
02_eda.py
=========
Step 2: Exploratory Data Analysis (EDA)
Generates visualizations saved to data/plots/

Plots produced
--------------
01_grid_vs_podium.png        – grid position distribution by podium outcome
02_correlation_heatmap.png   – feature correlation matrix
03_circuit_type_podium.png   – podium rate: street vs. classic circuits
04_top_drivers_podium.png    – top 10 drivers by podium count (2022–2024)
"""

import os
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

os.makedirs("data/plots", exist_ok=True)

df = pd.read_csv("data/raw/f1_historical_data.csv")

# --- Basic overview ---
print("=== Dataset Overview ===")
print(df.info())
print(df.describe())
print(f"\nMissing values:\n{df.isnull().sum()}")
print(f"\nTarget class distribution:\n{df['OnPodium'].value_counts()}")
print(f"Podium rate: {df['OnPodium'].mean():.2%}")

# ---------------------------------------------------------------
# Plot 1: Grid position distribution – podium vs. no podium
# ---------------------------------------------------------------
fig, axes = plt.subplots(1, 2, figsize=(14, 5))
fig.suptitle("Grid Position vs. Race Outcome", fontsize=14, fontweight="bold")

sns.histplot(
    data=df, x="GridPosition", hue="OnPodium",
    multiple="stack", bins=20, ax=axes[0],
    palette=["#e74c3c", "#2ecc71"]
)
axes[0].set_title("Grid Position Distribution")
axes[0].set_xlabel("Starting Grid Position")
axes[0].legend(title="Podium", labels=["No", "Yes"])

podium_rate = df.groupby("GridPosition")["OnPodium"].mean().reset_index()
sns.barplot(
    data=podium_rate, x="GridPosition", y="OnPodium",
    ax=axes[1], color="#3498db"
)
axes[1].set_title("Podium Probability by Grid Position")
axes[1].set_xlabel("Starting Grid Position")
axes[1].set_ylabel("Podium Probability")

plt.tight_layout()
plt.savefig("data/plots/01_grid_vs_podium.png", dpi=150)
plt.close()
print("Saved: 01_grid_vs_podium.png")

# ---------------------------------------------------------------
# Plot 2: Correlation heatmap
# ---------------------------------------------------------------
numeric_cols = ["GridPosition", "BestQualiTime_s", "FinishPosition", "OnPodium"]
corr = df[numeric_cols].corr()

plt.figure(figsize=(8, 6))
sns.heatmap(
    corr, annot=True, fmt=".2f", cmap="coolwarm",
    square=True, linewidths=0.5, cbar_kws={"shrink": 0.8}
)
plt.title("Feature Correlation Heatmap", fontsize=13, fontweight="bold")
plt.tight_layout()
plt.savefig("data/plots/02_correlation_heatmap.png", dpi=150)
plt.close()
print("Saved: 02_correlation_heatmap.png")

# ---------------------------------------------------------------
# Plot 3: Podium rate by circuit type
# ---------------------------------------------------------------
circuit_podium = df.groupby("CircuitType")["OnPodium"].mean().reset_index()

plt.figure(figsize=(6, 4))
sns.barplot(
    data=circuit_podium, x="CircuitType", y="OnPodium",
    palette=["#e67e22", "#9b59b6"]
)
plt.title("Podium Rate: Street vs. Classic Circuits", fontsize=12, fontweight="bold")
plt.xlabel("Circuit Type")
plt.ylabel("Average Podium Rate")
plt.tight_layout()
plt.savefig("data/plots/03_circuit_type_podium.png", dpi=150)
plt.close()
print("Saved: 03_circuit_type_podium.png")

# ---------------------------------------------------------------
# Plot 4: Top 10 drivers by podium count
# ---------------------------------------------------------------
top_drivers = (
    df[df["OnPodium"] == 1]
    .groupby("Driver")
    .size()
    .sort_values(ascending=False)
    .head(10)
    .reset_index(name="PodiumCount")
)

plt.figure(figsize=(10, 5))
sns.barplot(data=top_drivers, x="Driver", y="PodiumCount", palette="viridis")
plt.title("Top 10 Drivers by Podium Count (2022–2024)", fontsize=12, fontweight="bold")
plt.xlabel("Driver")
plt.ylabel("Number of Podiums")
plt.tight_layout()
plt.savefig("data/plots/04_top_drivers_podium.png", dpi=150)
plt.close()
print("Saved: 04_top_drivers_podium.png")

print("\nEDA complete. All plots saved to: data/plots/")
