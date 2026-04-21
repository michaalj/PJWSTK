# ✈️ Air Traffic Slot Allocation via Reinforcement Learning

> **ProSem — Data Science & AI Project**
> Exploratory analysis and agent-based optimisation of air traffic slot allocation using FlightRadar24 2023 data.

---

## Overview

This project frames airport slot allocation as a **sequential decision-making problem** and solves it with a **Proximal Policy Optimisation (PPO)** agent trained inside a custom [Gymnasium](https://gymnasium.farama.org/) environment.

The agent learns to approve or reject flight slot requests from 25 major European airlines across 5 geographic zones, maximising throughput while minimising capacity conflicts and ensuring fair treatment across carriers — a real-world challenge addressed operationally by [EUROCONTROL](https://www.eurocontrol.int/).

The trained PPO policy is benchmarked against three classical baselines (FCFS, Random, Greedy) and stress-tested under three disruption scenarios: airline strike, adverse weather, and holiday demand spike.

---

## Project Structure

```
prosem-slot-rl/
│
├── stage1_eda_demand_model.py          # EDA + XGBoost demand forecasting
├── stage2_gymnasium_env.py             # Custom Gymnasium environment
├── stage3_ppo_training.py              # PPO agent training (stable-baselines3)
├── stage4_baseline_comparison.py       # PPO vs FCFS vs Random vs Greedy
├── stage5_stress_testing_visualisation.py  # Shock scenarios + Plotly animation
│
├── requirements.txt
├── .gitignore
└── README.md
```

---

## Data

| File | Description |
|---|---|
| `2023_TransitAeri_FlightRadar_Ppal_Comp_Zona.csv` | Daily flight counts per airline × geographic zone, full year 2023 |

**Source:** FlightRadar24 via open data portal.
**Coverage:** 25 airlines · 5 zones (Spain, Europe, Asia, Africa, Americas) · 365 days · ~12,269 records.

> Place the CSV in the project root before running any stage.

---

## Installation

```bash
cd air_traffic_slot_rl
pip install -r requirements.txt
```

Python 3.10+ recommended.

---

## Running the Pipeline

Each stage must be run in order — artefacts (`.pkl`, `.zip`) produced by one stage are consumed by the next.

```bash
# Stage 1 — EDA & demand model
python stage1_eda_demand_model.py

# Stage 2 — environment sanity check (optional)
python stage2_gymnasium_env.py

# Stage 3 — PPO training (~20–40 min on CPU, faster on GPU)
python stage3_ppo_training.py

# Stage 4 — baseline comparison
python stage4_baseline_comparison.py

# Stage 5 — stress testing & interactive visualisation
python stage5_stress_testing_visualisation.py
```

---

## Stage Details

### Stage 1 — EDA + Demand Modeling

- Cleans and normalises the raw FlightRadar24 CSV
- Engineers temporal features: Fourier seasonality, lag-1/7/14, rolling means, peak-season flags
- Trains an **XGBoost regressor** with `TimeSeriesSplit` cross-validation (5 folds)
- Exposes a `DemandOracle` class — the interface used by the simulation in Stage 2

**Key outputs:** `demand_model_xgb.pkl`, `le_airline.pkl`, `le_zone.pkl`, `eda_overview.png`, `feature_importance.png`

---

### Stage 2 — Gymnasium Environment

Custom `AirportSlotEnv` implementing the `gymnasium.Env` API:

| Component | Detail |
|---|---|
| Observation | 39-dim vector: zone occupancy (×5) + time features (×4) + request queue (×10×3) |
| Action | `MultiBinary(10)` — approve/reject each queued request |
| Reward | `throughput − 2·conflict − 0.5·fairness(Gini)` |
| Episode | One full calendar year (365 steps) |

The `SlotRequestGenerator` draws requests from the `DemandOracle` predictions, adding ±10% noise to simulate real variability.

---

### Stage 3 — PPO Training

- **Algorithm:** PPO with MLP policy (two hidden layers, 128 units each)
- **Training:** 500,000 timesteps across 4 parallel environments
- **Validation:** `EvalCallback` on held-out November–December data
- **Logging:** per-rollout CSV + TensorBoard (`ppo_slot_agent/tb_logs/`)

To monitor training live:
```bash
tensorboard --logdir ppo_slot_agent/tb_logs
```

**Key outputs:** `ppo_slot_agent/best/best_model.zip`, `training_curves.png`, `training_log.csv`

---

### Stage 4 — Baseline Comparison

Three baselines implemented with the same `predict(obs, env)` interface:

| Policy | Description |
|---|---|
| **FCFS** | First Come, First Served — approve in queue order until capacity |
| **Random** | Approve each request independently with p = 0.5 |
| **Greedy** | Approve highest-priority requests first, subject to capacity |

Evaluation runs N=10 full-year episodes per policy. Results include mean ± std for throughput rate, conflict rate, Gini fairness coefficient, and total reward.

**Key outputs:** `comparison_results.csv`, `comparison_bar_chart.png`, `comparison_radar_chart.png`

---

### Stage 5 — Stress Testing & Visualisation

Three disruption scenarios injected via `AirportSlotEnv` subclasses:

| Scenario | Description |
|---|---|
| **Strike** | Vueling Airlines reduces 80% of requests for 14 days (July 1–14) |
| **Weather** | Random 30–60% capacity cut across all zones for 7 days (August 5–11) |
| **Holiday spike** | Demand ×1.8 across all routes for 10 days (December 22–31) |

Results presented as grouped bar charts, a relative-degradation heatmap, and an **interactive Plotly animation** (`animated_slot_timeline.html`) — open in any browser, no server required.

---

## Metrics

| Metric | Definition | Direction |
|---|---|---|
| Throughput rate | Approved flights / total daily capacity | ↑ higher is better |
| Conflict rate | Over-capacity flights / total capacity | ↓ lower is better |
| Fairness (Gini) | Gini coefficient of per-airline approvals | ↓ lower is better |
| Total reward | Weighted composite of the above | ↑ higher is better |

---

## Reproducibility

All random seeds are fixed (`seed=42` throughout). To reproduce results exactly:

```bash
pip install -r requirements.txt   # pin versions as listed
python stage1_eda_demand_model.py
python stage3_ppo_training.py
python stage4_baseline_comparison.py
python stage5_stress_testing_visualisation.py
```

Results may vary slightly across operating systems due to floating-point differences in XGBoost and PyTorch.

---

## Tech Stack

| Library | Role |
|---|---|
| `pandas` / `numpy` | Data wrangling and feature engineering |
| `xgboost` | Demand forecasting model |
| `scikit-learn` | Preprocessing, cross-validation, metrics |
| `gymnasium` | RL environment API |
| `stable-baselines3` | PPO implementation |
| `matplotlib` / `seaborn` | Static visualisations |
| `plotly` | Interactive animated charts |
| `shap` | (optional) Policy interpretability |

---

## Academic Context

This project was developed as part of a Data Science & AI semester project. The slot allocation problem is directly inspired by EUROCONTROL's Network Manager Operations Centre (NMOC) and the ATFM (Air Traffic Flow Management) slot regulation framework.

**Suggested citation format:**
> *Air Traffic Slot Allocation via Reinforcement Learning — ProSem 2024, [University Name]*

---

## License

For academic use only. Dataset copyright FlightRadar24 / respective data provider.