"""
BTC Price Direction Forecasting
================================
Data Pipeline: Binance OHLCV + Fear & Greed Index
Supports prediction horizons: 1h, 4h, 24h
"""

import requests
import pandas as pd
import numpy as np
from datetime import datetime, timedelta
import time
import warnings
warnings.filterwarnings("ignore")


# ─── CONFIG ────────────────────────────────────────────────────────────────────

SYMBOL        = "BTCUSDT"
HORIZONS      = {1: "1h", 4: "4h", 24: "1d"}   # horizon_hours → Binance interval
BINANCE_BASE  = "https://api.binance.com/api/v3"
FNG_URL       = "https://api.alternative.me/fng/"
LIMIT         = 1000   # max candles per request


# ─── BINANCE OHLCV ─────────────────────────────────────────────────────────────

def fetch_ohlcv(symbol: str = SYMBOL, interval: str = "1h", limit: int = LIMIT) -> pd.DataFrame:
    """
    Fetch OHLCV candles from Binance (no API key required for public data).

    Args:
        symbol:   Trading pair, e.g. 'BTCUSDT'
        interval: Binance interval string: '1h', '4h', '1d'
        limit:    Number of candles (max 1000)

    Returns:
        DataFrame with columns: open, high, low, close, volume, datetime
    """
    url = f"{BINANCE_BASE}/klines"
    params = {"symbol": symbol, "interval": interval, "limit": limit}

    print(f"[Binance] Fetching {limit} × {interval} candles for {symbol}...")
    r = requests.get(url, params=params, timeout=15)
    r.raise_for_status()

    cols = [
        "open_time", "open", "high", "low", "close", "volume",
        "close_time", "quote_volume", "trades",
        "taker_buy_base", "taker_buy_quote", "ignore"
    ]
    df = pd.DataFrame(r.json(), columns=cols)

    # Parse & clean
    df["datetime"] = pd.to_datetime(df["open_time"], unit="ms")
    df = df.set_index("datetime")
    numeric_cols = ["open", "high", "low", "close", "volume", "quote_volume"]
    df[numeric_cols] = df[numeric_cols].astype(float)

    return df[["open", "high", "low", "close", "volume", "quote_volume"]].copy()


# ─── FEAR & GREED INDEX ────────────────────────────────────────────────────────

def fetch_fear_greed(limit: int = 1000) -> pd.DataFrame:
    """
    Fetch Fear & Greed Index from alternative.me API (free, no key needed).

    Returns:
        DataFrame indexed by date with columns: fng_value, fng_class
    """
    print(f"[F&G] Fetching {limit} days of Fear & Greed data...")
    r = requests.get(FNG_URL, params={"limit": limit, "format": "json"}, timeout=15)
    r.raise_for_status()

    data = r.json()["data"]
    df = pd.DataFrame(data)
    df["datetime"] = pd.to_datetime(df["timestamp"].astype(int), unit="s").dt.normalize()
    df = df.set_index("datetime")
    df["fng_value"] = df["value"].astype(int)
    df["fng_class"] = df["value_classification"]

    return df[["fng_value", "fng_class"]].sort_index()


# ─── MERGE & ALIGN ─────────────────────────────────────────────────────────────

def merge_with_sentiment(ohlcv: pd.DataFrame, fng: pd.DataFrame) -> pd.DataFrame:
    """
    Merge OHLCV with daily Fear & Greed by date (forward-fill on intra-day).
    """
    ohlcv = ohlcv.copy()
    ohlcv["date"] = ohlcv.index.normalize()

    fng_daily = fng[["fng_value"]].copy()
    fng_daily.index.name = "date"

    merged = ohlcv.merge(fng_daily, left_on="date", right_index=True, how="left")
    merged["fng_value"] = merged["fng_value"].ffill().bfill()
    merged = merged.drop(columns=["date"])

    print(f"[Merge] Shape after sentiment merge: {merged.shape}")
    return merged


# ─── FEATURE ENGINEERING ───────────────────────────────────────────────────────

def add_technical_indicators(df: pd.DataFrame) -> pd.DataFrame:
    """
    Add technical indicators manually (no ta-lib dependency).
    Indicators: RSI, MACD, Bollinger Bands, ATR, OBV, lag returns.
    """
    df = df.copy()
    close = df["close"]
    high  = df["high"]
    low   = df["low"]

    # — Returns
    df["return_1"]  = close.pct_change(1)
    df["return_3"]  = close.pct_change(3)
    df["return_6"]  = close.pct_change(6)
    df["return_12"] = close.pct_change(12)

    # — RSI (14)
    delta = close.diff()
    gain  = delta.clip(lower=0).rolling(14).mean()
    loss  = (-delta.clip(upper=0)).rolling(14).mean()
    rs    = gain / (loss + 1e-9)
    df["rsi_14"] = 100 - (100 / (1 + rs))

    # — MACD
    ema12       = close.ewm(span=12, adjust=False).mean()
    ema26       = close.ewm(span=26, adjust=False).mean()
    df["macd"]  = ema12 - ema26
    df["macd_signal"] = df["macd"].ewm(span=9, adjust=False).mean()
    df["macd_hist"]   = df["macd"] - df["macd_signal"]

    # — Bollinger Bands (20)
    sma20       = close.rolling(20).mean()
    std20       = close.rolling(20).std()
    df["bb_upper"] = sma20 + 2 * std20
    df["bb_lower"] = sma20 - 2 * std20
    df["bb_width"] = (df["bb_upper"] - df["bb_lower"]) / sma20
    df["bb_pos"]   = (close - df["bb_lower"]) / (df["bb_upper"] - df["bb_lower"] + 1e-9)

    # — ATR (14)
    tr = pd.concat([
        high - low,
        (high - close.shift()).abs(),
        (low  - close.shift()).abs()
    ], axis=1).max(axis=1)
    df["atr_14"] = tr.rolling(14).mean()

    # — OBV (On-Balance Volume)
    obv = (np.sign(close.diff()) * df["volume"]).fillna(0).cumsum()
    df["obv"] = obv
    df["obv_change"] = obv.pct_change(5)

    # — Volume ratio
    df["volume_ratio"] = df["volume"] / df["volume"].rolling(20).mean()

    # — Rolling stats
    for w in [6, 12, 24]:
        df[f"close_std_{w}"] = close.rolling(w).std()
        df[f"close_mean_{w}"] = close.rolling(w).mean()

    # — FNG lag
    df["fng_lag1"] = df["fng_value"].shift(1)
    df["fng_change"] = df["fng_value"].diff()

    print(f"[Features] Added technical indicators. Shape: {df.shape}")
    return df


def create_target(df: pd.DataFrame, horizon_hours: int = 1) -> pd.DataFrame:
    """
    Binary target: 1 if close price N steps ahead > current close, else 0.

    Args:
        horizon_hours: 1, 4, or 24 — also acts as step count for shift
                       (assumes 1h candles; for 4h/1d, step = 1 always)
    """
    df = df.copy()
    # For intra-day (1h candles) → shift by horizon_hours steps
    # For 4h/1d candles → shift by 1 (already aggregated)
    df["target"] = (df["close"].shift(-horizon_hours) > df["close"]).astype(int)
    df = df.dropna()
    print(f"[Target] Horizon={horizon_hours}h | Class balance: {df['target'].value_counts().to_dict()}")
    return df


# ─── MAIN PIPELINE ─────────────────────────────────────────────────────────────

def build_dataset(horizon_hours: int = 1) -> pd.DataFrame:
    """
    Full pipeline: fetch → merge → engineer features → create target.

    Args:
        horizon_hours: 1, 4, or 24

    Returns:
        Clean DataFrame ready for modelling.
    """
    assert horizon_hours in HORIZONS, f"horizon_hours must be one of {list(HORIZONS.keys())}"

    interval = HORIZONS[horizon_hours]

    ohlcv = fetch_ohlcv(symbol=SYMBOL, interval=interval, limit=LIMIT)
    fng   = fetch_fear_greed(limit=LIMIT)

    df = merge_with_sentiment(ohlcv, fng)
    df = add_technical_indicators(df)
    df = create_target(df, horizon_hours=1)   # always 1-step ahead on chosen candle

    # Drop raw price cols to avoid look-ahead leakage in model input
    feature_cols = [c for c in df.columns if c not in ["target", "open_time", "close_time"]]
    df = df[feature_cols].dropna()

    print(f"\n✅ Dataset ready | Shape: {df.shape} | Horizon: {horizon_hours}h")
    return df


if __name__ == "__main__":
    os.makedirs("data", exist_ok=True)
    for h in [1, 4, 24]:
        df = build_dataset(horizon_hours=h)
        df.to_csv(f"data/btc_{h}h.csv")
        print(f"Saved → data/btc_{h}h.csv\n{'─'*50}")
