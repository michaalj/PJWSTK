"""
================================================================
 ProSem — Stage 1: Exploratory Data Analysis + Demand Modeling
 Dataset: FlightRadar24 2023 — Major Airlines by Geographic Zone
================================================================
 Goal:
   - Explore the dataset (seasonality, trends, distributions)
   - Engineer temporal features for time-series prediction
   - Train an XGBoost demand model used as the demand oracle
     by the Gymnasium simulation environment in Stage 2

 Outputs:
   demand_model_xgb.pkl   ← loaded by Stage 2
   le_airline.pkl         ← label encoder for airlines
   le_zone.pkl            ← label encoder for zones
   eda_overview.png
   feature_importance.png
   predictions_<airline>_<zone>.png
================================================================
"""

import warnings
warnings.filterwarnings("ignore")

import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.dates as mdates
import seaborn as sns
import joblib

from sklearn.preprocessing import LabelEncoder
from sklearn.model_selection import TimeSeriesSplit
from sklearn.metrics import mean_absolute_error, mean_squared_error, r2_score
import xgboost as xgb

# ── Plot style ────────────────────────────────────────────────────────────────
plt.rcParams.update({
    "figure.dpi": 130,
    "font.family": "DejaVu Sans",
    "axes.spines.top": False,
    "axes.spines.right": False,
    "axes.grid": True,
    "grid.alpha": 0.3,
})
PALETTE = ["#1D9E75", "#3B8BD4", "#D85A30", "#BA7517", "#9370DB", "#E24B4A"]


# ══════════════════════════════════════════════════════════════════════════════
# 1.  DATA LOADING & CLEANING
# ══════════════════════════════════════════════════════════════════════════════

def load_and_clean(path: str) -> pd.DataFrame:
    df = pd.read_csv(path)
    df.columns = ["date", "airline_code", "airline", "zone_code", "zone", "flights"]

    df["date"] = pd.to_datetime(df["date"])
    df = df.drop_duplicates().reset_index(drop=True)

    # Normalise Catalan zone names → English
    zone_map = {
        "Espanya":  "Spain",
        "Europa":   "Europe",
        "Àsia":     "Asia",
        "Àfrica":   "Africa",
        "Amèrica":  "Americas",
    }
    df["zone"] = df["zone"].map(zone_map).fillna(df["zone"])

    print("=" * 58)
    print("  STAGE 1 — EDA + DEMAND MODELING")
    print("=" * 58)
    print(f"\n[DATA]  Rows loaded   : {len(df):,}")
    print(f"        Date range    : {df['date'].min().date()} → {df['date'].max().date()}")
    print(f"        Airlines      : {df['airline'].nunique()}")
    print(f"        Zones         : {df['zone'].unique().tolist()}")
    print(f"        Missing values: {df.isnull().sum().sum()}")
    return df


# ══════════════════════════════════════════════════════════════════════════════
# 2.  FEATURE ENGINEERING
# ══════════════════════════════════════════════════════════════════════════════

FEATURES = [
    "airline_enc", "zone_enc",
    "day_of_week", "month", "week", "quarter",
    "is_weekend", "is_monday", "is_friday", "is_peak_season",
    "sin_day", "cos_day", "sin_week", "cos_week",
    "lag_1", "lag_7", "lag_14",
    "roll7", "roll14",
]
TARGET = "flights"


def add_features(df: pd.DataFrame) -> pd.DataFrame:
    """
    Creates temporal, cyclical, and lag features for the demand model.
    Label encoders are saved to disk for use in Stage 2 (Gymnasium env).
    """
    df = df.copy().sort_values(["airline", "zone", "date"]).reset_index(drop=True)

    # ── Calendar features ─────────────────────────────────────────────────────
    df["day_of_week"]  = df["date"].dt.dayofweek          # 0=Mon … 6=Sun
    df["day_of_year"]  = df["date"].dt.dayofyear
    df["month"]        = df["date"].dt.month
    df["week"]         = df["date"].dt.isocalendar().week.astype(int)
    df["quarter"]      = df["date"].dt.quarter
    df["is_weekend"]   = (df["day_of_week"] >= 5).astype(int)
    df["is_monday"]    = (df["day_of_week"] == 0).astype(int)
    df["is_friday"]    = (df["day_of_week"] == 4).astype(int)

    # ── Fourier (cyclic) features — better than raw month/weekday ────────────
    df["sin_day"]  = np.sin(2 * np.pi * df["day_of_year"] / 365)
    df["cos_day"]  = np.cos(2 * np.pi * df["day_of_year"] / 365)
    df["sin_week"] = np.sin(2 * np.pi * df["day_of_week"] / 7)
    df["cos_week"] = np.cos(2 * np.pi * df["day_of_week"] / 7)

    # ── Peak-season flag (Catalonia / Spain calendar) ────────────────────────
    summer   = df["month"].isin([7, 8])
    xmas     = (df["month"] == 12) & (df["date"].dt.day >= 22)
    xmas_jan = (df["month"] == 1)  & (df["date"].dt.day <= 6)
    easter   = (df["month"] == 4)  & (df["date"].dt.day.between(1, 15))
    df["is_peak_season"] = (summer | xmas | xmas_jan | easter).astype(int)

    # ── Lag features & rolling averages ──────────────────────────────────────
    group = ["airline", "zone"]
    for lag in [1, 7, 14]:
        df[f"lag_{lag}"] = df.groupby(group)["flights"].shift(lag)

    df["roll7"]  = df.groupby(group)["flights"].transform(
        lambda x: x.shift(1).rolling(7,  min_periods=1).mean())
    df["roll14"] = df.groupby(group)["flights"].transform(
        lambda x: x.shift(1).rolling(14, min_periods=1).mean())

    # ── Categorical encoding (saved for Stage 2) ──────────────────────────────
    le_airline = LabelEncoder()
    le_zone    = LabelEncoder()
    df["airline_enc"] = le_airline.fit_transform(df["airline"])
    df["zone_enc"]    = le_zone.fit_transform(df["zone"])

    joblib.dump(le_airline, "le_airline.pkl")
    joblib.dump(le_zone,    "le_zone.pkl")

    df = df.dropna().reset_index(drop=True)
    print(f"\n[FEATURES]  Shape after engineering: {df.shape}")
    return df


# ══════════════════════════════════════════════════════════════════════════════
# 3.  EXPLORATORY DATA ANALYSIS
# ══════════════════════════════════════════════════════════════════════════════

def run_eda(df: pd.DataFrame):
    fig, axes = plt.subplots(2, 3, figsize=(16, 9))
    fig.suptitle("EDA — Air Traffic 2023 (FlightRadar24)",
                 fontsize=14, fontweight="bold", y=1.01)

    # 3.1  Top-10 airlines by total flights
    ax = axes[0, 0]
    top10 = df.groupby("airline")["flights"].sum().nlargest(10)
    colors = [PALETTE[0]] + ["#9FE1CB"] * 9
    bars = ax.barh(top10.index[::-1], top10.values[::-1], color=colors[::-1])
    ax.set_title("Top 10 airlines — total flights 2023", fontsize=11)
    ax.set_xlabel("Number of flights")
    ax.bar_label(bars,
                 labels=[f"{v/1000:.0f}k" for v in top10.values[::-1]],
                 padding=4, fontsize=8)

    # 3.2  Traffic share by zone
    ax = axes[0, 1]
    zone_data = df.groupby("zone")["flights"].sum().sort_values(ascending=False)
    ax.pie(zone_data, labels=zone_data.index, autopct="%1.1f%%",
           colors=PALETTE[:len(zone_data)], startangle=90,
           wedgeprops={"linewidth": 0.5, "edgecolor": "white"})
    ax.set_title("Flight volume share by zone", fontsize=11)

    # 3.3  Monthly trend — top-5 airlines
    ax = axes[0, 2]
    top5 = df.groupby("airline")["flights"].sum().nlargest(5).index
    monthly = (df[df["airline"].isin(top5)]
               .groupby(["month", "airline"])["flights"].sum()
               .reset_index())
    month_labels = ["Jan","Feb","Mar","Apr","May","Jun",
                    "Jul","Aug","Sep","Oct","Nov","Dec"]
    for i, airline in enumerate(top5):
        sub = monthly[monthly["airline"] == airline]
        ax.plot(sub["month"], sub["flights"], marker="o", ms=4,
                label=airline.split()[0], color=PALETTE[i], linewidth=1.5)
    ax.set_title("Monthly trend — top 5 airlines", fontsize=11)
    ax.set_xlabel("Month")
    ax.set_ylabel("Flights")
    ax.legend(fontsize=7, loc="upper left")
    ax.set_xticks(range(1, 13))
    ax.set_xticklabels(month_labels, fontsize=8)

    # 3.4  Heatmap: day-of-week × month
    ax = axes[1, 0]
    heat = df.pivot_table(index="day_of_week", columns="month",
                          values="flights", aggfunc="mean")
    heat.index = ["Mon","Tue","Wed","Thu","Fri","Sat","Sun"]
    heat.columns = month_labels
    sns.heatmap(heat, ax=ax, cmap="YlOrRd", annot=False,
                linewidths=0.3, cbar_kws={"label": "avg flights/day"})
    ax.set_title("Seasonality: day-of-week × month", fontsize=11)
    ax.set_xlabel("Month")

    # 3.5  Average flights by day-of-week
    ax = axes[1, 1]
    dow = df.groupby("day_of_week")["flights"].mean()
    bar_colors = [PALETTE[2] if i >= 5 else PALETTE[0] for i in range(7)]
    bars = ax.bar(["Mon","Tue","Wed","Thu","Fri","Sat","Sun"],
                  dow.values, color=bar_colors)
    ax.set_title("Average flights by day of week", fontsize=11)
    ax.set_ylabel("Avg flights")
    ax.bar_label(bars,
                 labels=[f"{v:.1f}" for v in dow.values],
                 padding=2, fontsize=8)

    # 3.6  Lag-7 autocorrelation scatter
    ax = axes[1, 2]
    sample = df.sample(min(3000, len(df)), random_state=42)
    ax.scatter(sample["lag_7"], sample["flights"],
               alpha=0.25, s=10, color=PALETTE[1])
    z = np.polyfit(sample["lag_7"], sample["flights"], 1)
    x_range = np.linspace(sample["lag_7"].min(), sample["lag_7"].max(), 100)
    ax.plot(x_range, np.poly1d(z)(x_range),
            color=PALETTE[2], linewidth=1.5)
    corr = sample["lag_7"].corr(sample["flights"])
    ax.set_title(f"Lag-7 autocorrelation  (r = {corr:.3f})", fontsize=11)
    ax.set_xlabel("Flights 7 days ago")
    ax.set_ylabel("Flights today")

    plt.tight_layout()
    plt.savefig("eda_overview.png", bbox_inches="tight", dpi=130)
    plt.show()
    print("[EDA]  Saved: eda_overview.png")


# ══════════════════════════════════════════════════════════════════════════════
# 4.  DEMAND MODEL — XGBoost
# ══════════════════════════════════════════════════════════════════════════════

def train_demand_model(df: pd.DataFrame) -> xgb.XGBRegressor:
    """
    Trains an XGBoost regressor as the demand forecasting module.
    Uses TimeSeriesSplit to respect temporal ordering — no data leakage.
    The fitted model is saved as demand_model_xgb.pkl for Stage 2.
    """
    df_sorted = df.sort_values("date")
    X, y = df_sorted[FEATURES], df_sorted[TARGET]

    model = xgb.XGBRegressor(
        n_estimators=800,
        max_depth=6,
        learning_rate=0.05,
        subsample=0.8,
        colsample_bytree=0.8,
        reg_alpha=0.1,
        reg_lambda=1.0,
        random_state=42,
        n_jobs=-1,
        verbosity=0,
    )

    tscv = TimeSeriesSplit(n_splits=5)
    scores = {"mae": [], "rmse": [], "r2": []}

    print("\n[CV]  TimeSeriesSplit — 5 folds")
    for fold, (tr_idx, val_idx) in enumerate(tscv.split(X), 1):
        X_tr,  X_val = X.iloc[tr_idx],  X.iloc[val_idx]
        y_tr,  y_val = y.iloc[tr_idx],  y.iloc[val_idx]

        model.fit(X_tr, y_tr, eval_set=[(X_val, y_val)], verbose=False)
        preds = model.predict(X_val)

        mae  = mean_absolute_error(y_val, preds)
        rmse = np.sqrt(mean_squared_error(y_val, preds))
        r2   = r2_score(y_val, preds)
        scores["mae"].append(mae)
        scores["rmse"].append(rmse)
        scores["r2"].append(r2)
        print(f"      Fold {fold}:  MAE={mae:.2f}  RMSE={rmse:.2f}  R²={r2:.4f}")

    print(f"\n      Mean:     MAE={np.mean(scores['mae']):.2f} ± {np.std(scores['mae']):.2f}")
    print(f"                RMSE={np.mean(scores['rmse']):.2f} ± {np.std(scores['rmse']):.2f}")
    print(f"                R²={np.mean(scores['r2']):.4f} ± {np.std(scores['r2']):.4f}")

    # Final fit on full dataset
    model.fit(X, y, verbose=False)
    joblib.dump(model, "demand_model_xgb.pkl")
    print("\n[MODEL]  Saved: demand_model_xgb.pkl")
    return model


def plot_feature_importance(model: xgb.XGBRegressor):
    importance = (pd.Series(model.feature_importances_, index=FEATURES)
                  .sort_values(ascending=False))
    colors = [PALETTE[0] if i < 5 else "#9FE1CB" for i in range(len(importance))]

    fig, ax = plt.subplots(figsize=(10, 6))
    ax.barh(importance.index[::-1], importance.values[::-1], color=colors[::-1])
    ax.set_title("Feature importance — demand model (XGBoost)",
                 fontsize=13, fontweight="bold")
    ax.set_xlabel("Importance score")
    plt.tight_layout()
    plt.savefig("feature_importance.png", bbox_inches="tight", dpi=130)
    plt.show()
    print("[EDA]  Saved: feature_importance.png")


def plot_predictions(model: xgb.XGBRegressor, df: pd.DataFrame,
                     airline: str = "Vueling Airlines", zone: str = "Europe"):
    subset = df[(df["airline"] == airline) & (df["zone"] == zone)].sort_values("date")
    if len(subset) < 30:
        print(f"[WARN]  Not enough data for {airline} / {zone}")
        return

    preds = model.predict(subset[FEATURES])
    y     = subset[TARGET].values
    mae   = mean_absolute_error(y, preds)
    rmse  = np.sqrt(mean_squared_error(y, preds))

    fig, ax = plt.subplots(figsize=(14, 5))
    ax.plot(subset["date"], y,     label="Actual",     color=PALETTE[0], linewidth=1.5)
    ax.plot(subset["date"], preds, label="Predicted",  color=PALETTE[2],
            linewidth=1.5, linestyle="--", alpha=0.85)
    ax.fill_between(subset["date"], y, preds, alpha=0.1, color=PALETTE[2])
    ax.set_title(f"Demand prediction — {airline} ({zone})  |  MAE={mae:.1f}  RMSE={rmse:.1f}",
                 fontsize=12, fontweight="bold")
    ax.set_xlabel("Date")
    ax.set_ylabel("Flights")
    ax.legend()
    ax.xaxis.set_major_formatter(mdates.DateFormatter("%b"))
    ax.xaxis.set_major_locator(mdates.MonthLocator())
    plt.tight_layout()
    fname = f"predictions_{airline.split()[0]}_{zone}.png"
    plt.savefig(fname, bbox_inches="tight", dpi=130)
    plt.show()
    print(f"[EDA]  Saved: {fname}")


# ══════════════════════════════════════════════════════════════════════════════
# 5.  DEMAND ORACLE — interface consumed by Stage 2
# ══════════════════════════════════════════════════════════════════════════════

class DemandOracle:
    """
    Thin wrapper around the fitted XGBoost demand model.
    Used by the Gymnasium environment (Stage 2) to obtain
    expected flight demand for a given airline / zone / date.

    Usage in Stage 2:
        oracle = DemandOracle.load()
        demand = oracle.predict(
            airline="Vueling Airlines",
            zone="Europe",
            date=pd.Timestamp("2023-07-15"),
            lag_7=142.0,
        )
    """

    def __init__(self, model: xgb.XGBRegressor,
                 le_airline: LabelEncoder,
                 le_zone: LabelEncoder):
        self.model      = model
        self.le_airline = le_airline
        self.le_zone    = le_zone

    @classmethod
    def load(cls,
             model_path:      str = "demand_model_xgb.pkl",
             airline_enc_path: str = "le_airline.pkl",
             zone_enc_path:   str = "le_zone.pkl"):
        return cls(
            model      = joblib.load(model_path),
            le_airline = joblib.load(airline_enc_path),
            le_zone    = joblib.load(zone_enc_path),
        )

    def predict(self, airline: str, zone: str, date: pd.Timestamp,
                lag_1: float = 0, lag_7: float = 0, lag_14: float = 0,
                roll7: float = 0, roll14: float = 0) -> float:
        """Returns predicted flight demand (float, clipped to ≥ 0)."""
        row = {
            "airline_enc":    self._enc_airline(airline),
            "zone_enc":       self._enc_zone(zone),
            "day_of_week":    date.dayofweek,
            "month":          date.month,
            "week":           date.isocalendar()[1],
            "quarter":        date.quarter,
            "is_weekend":     int(date.dayofweek >= 5),
            "is_monday":      int(date.dayofweek == 0),
            "is_friday":      int(date.dayofweek == 4),
            "is_peak_season": self._is_peak(date),
            "sin_day":        np.sin(2 * np.pi * date.dayofyear / 365),
            "cos_day":        np.cos(2 * np.pi * date.dayofyear / 365),
            "sin_week":       np.sin(2 * np.pi * date.dayofweek / 7),
            "cos_week":       np.cos(2 * np.pi * date.dayofweek / 7),
            "lag_1": lag_1, "lag_7": lag_7, "lag_14": lag_14,
            "roll7": roll7, "roll14": roll14,
        }
        X = pd.DataFrame([row])[FEATURES]
        return float(max(0.0, self.model.predict(X)[0]))

    def _enc_airline(self, airline: str) -> int:
        try:
            return int(self.le_airline.transform([airline])[0])
        except ValueError:
            return -1

    def _enc_zone(self, zone: str) -> int:
        try:
            return int(self.le_zone.transform([zone])[0])
        except ValueError:
            return -1

    @staticmethod
    def _is_peak(date: pd.Timestamp) -> int:
        m, d = date.month, date.day
        return int(
            m in [7, 8]
            or (m == 12 and d >= 22)
            or (m == 1  and d <= 6)
            or (m == 4  and 1 <= d <= 15)
        )


# ══════════════════════════════════════════════════════════════════════════════
# 6.  ENTRY POINT
# ══════════════════════════════════════════════════════════════════════════════

if __name__ == "__main__":
    DATA_PATH = "2023_TransitAeri_FlightRadar_Ppal_Comp_Zona.csv"

    df_raw = load_and_clean(DATA_PATH)
    df     = add_features(df_raw)

    print("\n[EDA]  Generating visualisations ...")
    run_eda(df)

    print("\n[MODEL]  Training XGBoost demand model ...")
    model = train_demand_model(df)

    plot_feature_importance(model)
    plot_predictions(model, df, airline="Vueling Airlines", zone="Europe")
    plot_predictions(model, df, airline="Ryanair",          zone="Spain")

    # Smoke-test the oracle interface
    oracle = DemandOracle(model,
                          joblib.load("le_airline.pkl"),
                          joblib.load("le_zone.pkl"))
    test_date = pd.Timestamp("2023-07-15")
    pred = oracle.predict("Vueling Airlines", "Europe", test_date,
                          lag_1=145, lag_7=138, lag_14=131,
                          roll7=140, roll14=135)
    print(f"\n[ORACLE]  Demand forecast (Vueling / Europe / {test_date.date()}): {pred:.1f} flights")

    print("\n[DONE]  Stage 1 complete.")
    print("        Artefacts ready for Stage 2:")
    print("        → demand_model_xgb.pkl | le_airline.pkl | le_zone.pkl")
