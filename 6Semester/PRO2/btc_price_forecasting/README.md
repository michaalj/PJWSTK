# 📈 BTC Price Direction Forecasting
### *Deep Learning for Cryptocurrency Market Prediction with Sentiment Fusion*

> An academic Data Science and Deep Learning project — predicting the price movement direction of Bitcoin (BTC/USDT) using a hybrid LSTM + Self-Attention model enriched with market sentiment data (Fear & Greed Index).

---

## 🎯 Project Goal

Binary classification: **will the BTC price go up or down** in the next time interval?

The project compares three neural network architectures across three prediction horizons:

| Horizon | Candle Interval | Use Case |
|---------|----------------|----------|
| **1h**  | 1-hour         | Short-term trading |
| **4h**  | 4-hour         | Swing trading |
| **24h** | Daily          | Long-term positions |

---

## 🧠 Models

```
CNN1D           — 1D Convolutional Network (baseline)
LSTMModel       — Vanilla LSTM (2 layers)
LSTMAttention   — LSTM + Scaled Dot-Product Self-Attention  ← main model
```

Every model is trained using **walk-forward cross-validation** (5 folds) — a realistic evaluation scheme for time-series data that prevents any leakage of future information into training.

---

## 📦 Data & APIs

All data is fetched live — no API keys, no registration required.

| Source | Data | Endpoint |
|--------|------|----------|
| **Binance** | OHLCV (open, high, low, close, volume) | `api.binance.com/api/v3/klines` |
| **Alternative.me** | Fear & Greed Index (0–100) | `api.alternative.me/fng/` |

---

## 🗂️ Project Structure

```
btc_price_forecasting/
│
├── data_pipeline.py       # Data fetching & feature engineering
├── models.py              # CNN1D, LSTM, LSTMAttention architectures (PyTorch)
├── train.py               # Training loop, walk-forward CV, metrics, plots
├── main.py                # CLI runner — launches experiments
├── requirements.txt       # Python dependencies
│
├── notebooks/
│   └── 01_EDA.ipynb       # Exploratory data analysis with visualizations
│
├── data/                  # Fetched datasets (auto-generated)
│   ├── btc_1h.csv
│   ├── btc_4h.csv
│   └── btc_24h.csv
│
├── plots/                 # Output charts (auto-generated)
│   ├── loss_*.png
│   ├── attention.png
│   └── model_comparison.csv
│
└── checkpoints/           # Saved model weights
```

---

## ⚙️ Installation

```bash
# 1. Navigate to project directory
cd btc_price_forecasting

# 2. Create a virtual environment (optional but recommended)
python -m venv .venv
source .venv/bin/activate        # Linux/Mac
.venv\Scripts\activate           # Windows

# 3. Install dependencies
pip install -r requirements.txt

# 4. (GPU) PyTorch with CUDA support — see: https://pytorch.org/get-started
```

**Requirements:** Python 3.10+, ~2 GB RAM, optional GPU (CUDA 11.8+)

---

## 🚀 Usage

### Single experiment

```bash
# LSTM + Attention, 1h horizon
python main.py --horizon 1 --model lstm_attention

# CNN1D baseline, 4h horizon
python main.py --horizon 4 --model cnn1d

# Vanilla LSTM, daily horizon
python main.py --horizon 24 --model lstm
```

### Full experiment matrix (3 models × 3 horizons)

```bash
python main.py --all
```

### Data exploration (Jupyter)

```bash
jupyter notebook notebooks/01_EDA.ipynb
```

---

## 🛠️ Tech Stack

| Category | Libraries |
|----------|-----------|
| **Deep Learning** | PyTorch 2.x |
| **Data** | pandas, numpy, requests |
| **Preprocessing** | scikit-learn (RobustScaler) |
| **Visualization** | matplotlib, seaborn |
| **Environment** | Jupyter, Google Colab (GPU) |

---

## 📊 Evaluation Metrics

The project reports four metrics per walk-forward CV fold:

| Metric | Why it matters |
|--------|---------------|
| **Accuracy** | Basic classification correctness |
| **F1 Score** | Balances precision and recall (important for imbalanced classes) |
| **ROC-AUC** | Threshold-independent ranking quality |
| **MCC** | Matthews Correlation Coefficient — most reliable binary metric |

---

## ✨ Academic Value

**Walk-forward validation** instead of a naive `train_test_split` — the correct methodology for financial time series, widely used in published research.

**Sentiment fusion** — Fear & Greed Index as an external input feature; analysis of how market sentiment affects predictive accuracy.

**Attention heatmaps** — self-attention weight visualization as a model interpretability tool (`plots/attention.png`).

**Horizon comparison** — the same architecture evaluated at 1h / 4h / 24h reveals which interval the model handles best.

**Naive baseline benchmark** — model results compared against a simple always-buy strategy (~52–54% accuracy) to establish a meaningful performance floor.

---

## 📐 Main Model Architecture (LSTMAttention)

```
Input (batch, seq_len=48, n_features=28)
        │
   ┌────▼────┐
   │  LSTM   │  hidden=128, layers=2, dropout=0.3
   └────┬────┘
        │ (batch, seq_len, 128)
   ┌────▼────────────────┐
   │  Self-Attention      │  Scaled Dot-Product
   │  Q, K, V = Linear   │  weights → heatmap
   └────┬────────────────┘
        │ mean-pool → (batch, 128)
   ┌────▼────┐
   │LayerNorm│
   │ Linear  │  128 → 64 → 1
   │  GELU   │
   └────┬────┘
        │
   BCEWithLogitsLoss
```

---

## 📋 Input Features (Feature Engineering)

**Price:** open, high, low, close, volume, quote_volume

**Returns:** return_1, return_3, return_6, return_12

**Technical indicators:**
- RSI(14)
- MACD, MACD Signal, MACD Histogram
- Bollinger Bands: width, position
- ATR(14)
- OBV change
- Volume ratio (vs. 20-period average)
- Rolling std & mean (6, 12, 24 periods)

**Sentiment:**
- `fng_value` — current Fear & Greed Index
- `fng_lag1` — previous day's F&G value
- `fng_change` — delta (day-over-day change)

---

## 📄 License

MIT License — academic project, free to use with attribution.

---

## 👤 Author

Academic Data Science & AI project.
Models: CNN1D · LSTM · LSTM+Attention | Data: Binance API · Alternative.me