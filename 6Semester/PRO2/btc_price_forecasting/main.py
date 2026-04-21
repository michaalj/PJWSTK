"""
BTC Price Direction Forecasting — Main Experiment Runner
=========================================================
Run this file to execute the full pipeline for all horizons and models.
Or import individual functions for Jupyter exploration.

Usage:
    python main.py --horizon 1 --model lstm_attention
    python main.py --all   # runs everything
"""

import argparse
import os
import pandas as pd
from data_pipeline import build_dataset
from train import train_model, plot_loss_curves, compare_models

os.makedirs("data",  exist_ok=True)
os.makedirs("plots", exist_ok=True)
os.makedirs("checkpoints", exist_ok=True)

# ─── FEATURE COLUMNS (adjust after EDA) ────────────────────────────────────────

FEATURE_COLS = [
    "open", "high", "low", "close", "volume", "quote_volume",
    "return_1", "return_3", "return_6", "return_12",
    "rsi_14", "macd", "macd_signal", "macd_hist",
    "bb_width", "bb_pos",
    "atr_14", "obv_change", "volume_ratio",
    "close_std_6", "close_std_12", "close_std_24",
    "close_mean_6", "close_mean_12", "close_mean_24",
    "fng_value", "fng_lag1", "fng_change",        # ← sentiment features
]

MODEL_NAMES  = ["cnn1d", "lstm", "lstm_attention"]
HORIZONS     = [1, 4, 24]


def run_experiment(horizon: int, model_name: str) -> dict:
    print(f"\n{'═'*60}")
    print(f"  EXPERIMENT: horizon={horizon}h | model={model_name}")
    print(f"{'═'*60}")

    # Load or fetch data
    data_path = f"data/btc_{horizon}h.csv"
    if os.path.exists(data_path):
        print(f"[Data] Loading cached dataset: {data_path}")
        df = pd.read_csv(data_path, index_col=0, parse_dates=True)
    else:
        df = build_dataset(horizon_hours=horizon)
        df.to_csv(data_path)

    # Select only available feature cols
    available = [c for c in FEATURE_COLS if c in df.columns]
    print(f"[Features] Using {len(available)} features")

    results = train_model(
        model_name    = model_name,
        df            = df,
        feature_cols  = available,
        horizon_hours = horizon,
        seq_len       = 48,
        epochs        = 60,
        patience      = 8,
        batch_size    = 64,
        lr            = 1e-3,
    )

    plot_loss_curves(results, save_path=f"plots/loss_{model_name}_{horizon}h.png")
    return results


def run_all():
    all_results = []
    for horizon in HORIZONS:
        for model_name in MODEL_NAMES:
            results = run_experiment(horizon, model_name)
            all_results.append(results)

    print("\n\n" + "█" * 60)
    print("  FULL COMPARISON TABLE")
    print("█" * 60)
    compare_models(all_results)


# ─── CLI ───────────────────────────────────────────────────────────────────────

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="BTC Direction Forecasting")
    parser.add_argument("--horizon", type=int, choices=[1, 4, 24], default=1)
    parser.add_argument("--model",   type=str, choices=["cnn1d", "lstm", "lstm_attention"],
                        default="lstm_attention")
    parser.add_argument("--all",     action="store_true", help="Run all horizons × models")
    args = parser.parse_args()

    if args.all:
        run_all()
    else:
        run_experiment(args.horizon, args.model)
