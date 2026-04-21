# PRO2 — Data Science & AI Projects

**Course:** Intelligent Data Processing Systems 2 (PRO2)  
**University:** Polish-Japanese Academy of Information Technology (PJWSTK)  
**Semester:** 6

---

## Overview

Three independent Machine Learning and AI projects, each covering a full pipeline — from data collection and exploratory analysis, through feature engineering and modelling, to evaluation and visualisation.

---

## Projects

### 1. [F1 Podium Predictor](f1_podium_predictor/)

Binary classification predicting whether a Formula 1 driver will finish on the podium (Top 3) in the 2025 season.  
Historical data from the 2022–2024 seasons fetched via the FastF1 API.

**Stack:** `fastf1` · `scikit-learn` · `xgboost` · `shap`  
**Models:** Logistic Regression · Random Forest · XGBoost  
**Validation:** Stratified K-Fold (k=5)

```bash
cd f1_podium_predictor
pip install -r requirements.txt
python 01_data_collection.py   # ~15–30 min on first run
python 02_eda.py
python 03_feature_engineering.py
python 04_modeling.py
python 05_evaluation.py
python 06_predict_2025.py
```

---

### 2. [Air Traffic Slot Allocation via Reinforcement Learning](air_traffic_slot_rl/)

Airport slot allocation framed as a sequential decision-making problem.  
A PPO (Proximal Policy Optimisation) agent trained inside a custom Gymnasium environment on FlightRadar24 2023 data.

**Stack:** `gymnasium` · `stable-baselines3` · `xgboost` · `plotly`  
**Agent:** PPO with MLP policy (2 × 128 hidden units)  
**Baselines:** FCFS · Random · Greedy

```bash
cd air_traffic_slot_rl
pip install -r requirements.txt
python stage1_eda_demand_model.py
python stage2_gymnasium_env.py
python stage3_ppo_training.py        # ~20–40 min on CPU
python stage4_baseline_comparison.py
python stage5_stress_testing_visualisation.py
```

> Requires `2023_TransitAeri_FlightRadar_Ppal_Comp_Zona.csv` in the project folder before running.

---

### 3. [BTC Price Direction Forecasting](btc_price_forecasting/)

Predicting the price movement direction of Bitcoin (BTC/USDT) across three time horizons (1h, 4h, 24h)  
using a hybrid LSTM + Self-Attention model enriched with the Fear & Greed sentiment index.

**Stack:** `torch` · `scikit-learn` · `requests` · `matplotlib`  
**Models:** CNN1D · LSTM · LSTM + Scaled Dot-Product Attention  
**Validation:** Walk-forward cross-validation (5 folds)  
**Data:** Binance API (OHLCV) + Alternative.me (Fear & Greed Index) — no API key required

```bash
cd btc_price_forecasting
pip install -r requirements.txt

# Single experiment
python main.py --horizon 1 --model lstm_attention

# Full matrix (3 models × 3 horizons)
python main.py --all
```

---

## Repository Structure

```
PRO2/
├── f1_podium_predictor/          # Project 1 — ML classification, F1 racing
│   ├── 01_data_collection.py
│   ├── 02_eda.py
│   ├── 03_feature_engineering.py
│   ├── 04_modeling.py
│   ├── 05_evaluation.py
│   ├── 06_predict_2025.py
│   ├── requirements.txt
│   ├── .gitignore
│   └── README.md
│
├── air_traffic_slot_rl/          # Project 2 — RL slot optimisation
│   ├── stage1_eda_demand_model.py
│   ├── stage2_gymnasium_env.py
│   ├── stage3_ppo_training.py
│   ├── stage4_baseline_comparison.py
│   ├── stage5_stress_testing_visualisation.py
│   ├── requirements.txt
│   ├── .gitignore
│   └── README.md
│
├── btc_price_forecasting/        # Project 3 — Deep Learning, BTC
│   ├── data_pipeline.py
│   ├── models.py
│   ├── train.py
│   ├── main.py
│   ├── notebooks/
│   │   └── 01_EDA.ipynb
│   ├── requirements.txt
│   ├── .gitignore
│   └── README.md
│
├── .gitignore                    # Global gitignore for PRO2
└── README.md                     # This file
```

---

## Requirements

| Project | Python | Key dependencies |
|---------|--------|-----------------|
| F1 Podium Predictor | 3.10+ | fastf1, xgboost, scikit-learn, shap |
| Air Traffic Slot RL | 3.10+ | gymnasium, stable-baselines3, xgboost |
| BTC Price Forecasting | 3.10+ | torch 2.x, scikit-learn, requests |

Each project has its own `requirements.txt`. Using separate virtual environments is recommended.

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```
