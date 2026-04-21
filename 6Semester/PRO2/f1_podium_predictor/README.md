# 🏎️ F1 Podium Predictor 2025

A machine learning project that predicts whether a Formula 1 driver will finish on the podium (Top 3) during the 2025 season. Unlike regression-based approaches that estimate race times, this project frames the problem as **binary classification**, enabling richer model comparison and probabilistic outputs.

---

## 🎯 Project Goal

Predict the probability of a driver finishing in the Top 3 for any given 2025 F1 race, using historical data from the 2022–2024 seasons and qualifying session results.

---

## 🧠 Methodology

| Step | Description |
|------|-------------|
| Data Collection | FastF1 API – lap times, qualifying results, race outcomes |
| Feature Engineering | 6 engineered features including relative quali gap, circuit win rate, rolling avg finish |
| Modeling | 3 classifiers compared: Logistic Regression, Random Forest, XGBoost |
| Validation | Stratified K-Fold (k=5) cross-validation |
| Evaluation | Accuracy, Precision, Recall, F1-score, ROC-AUC, Confusion Matrix, SHAP values |
| Prediction | Podium probability scores for each driver before a 2025 race |

---

## 🗂️ Project Structure

```
f1_podium_predictor/
│
├── data/
│   ├── cache/               # FastF1 local cache (auto-generated)
│   ├── raw/                 # raw collected data
│   ├── processed/           # engineered features
│   ├── models/              # trained model files (.pkl)
│   └── plots/               # all saved visualizations
│
├── 01_data_collection.py    # fetch historical F1 data via FastF1
├── 02_eda.py                # exploratory data analysis & visualizations
├── 03_feature_engineering.py# feature creation and dataset preparation
├── 04_modeling.py           # train and cross-validate 3 ML models
├── 05_evaluation.py         # metrics, ROC curves, SHAP values
├── 06_predict_2025.py       # live podium predictions for 2025 races
│
├── requirements.txt
├── .gitignore
└── README.md
```

---

## ⚙️ Installation

```bash
cd f1_podium_predictor
pip install -r requirements.txt
```

---

## 🚀 Usage

Run the scripts in order:

```bash
python 01_data_collection.py      # ~15–30 min on first run (downloads 3 seasons)
python 02_eda.py
python 03_feature_engineering.py
python 04_modeling.py
python 05_evaluation.py
python 06_predict_2025.py         # change ROUND variable before each race
```

### Expected output from `06_predict_2025.py`:

```
🏆 Model in use: XGBoost
🏁 Podium Prediction – Australian Grand Prix 2025
=======================================================
   Driver  GridPosition  PodiumProbability
1     VER             1              0.821
2     LEC             2              0.674
3     NOR             4              0.589
...
```

---

## 📊 Features Used

| Feature | Description |
|---------|-------------|
| `GridPosition` | Starting position on the grid |
| `BestQualiTime_s` | Best qualifying lap time (seconds) |
| `RelativeQualiGap` | Driver's quali time minus session average (relative speed) |
| `DriverCircuitWinRate` | Historical podium rate for this driver at this circuit |
| `CircuitType_enc` | Circuit type: street (1) or classic (0) |
| `DriverAvgFinish_5` | Rolling average finish position over last 5 races |

---

## 📈 Models Compared

- **Logistic Regression** – interpretable baseline
- **Random Forest Classifier** – ensemble, handles non-linearity
- **XGBoost Classifier** – gradient boosting, typically best performance

All models evaluated using Stratified 5-Fold cross-validation.

---

## 🔍 Key Differentiators vs. Regression Approaches

- Binary classification (podium / no podium) instead of predicting race time
- Three models compared with full cross-validation
- SHAP values for model interpretability
- Circuit-type feature (street vs. classic circuits)
- Rolling driver form feature (last 5 races)
- Leakage-safe historical win rate computation

---

## 📦 Data Source

All data is fetched via the **[FastF1](https://theoehrly.github.io/Fast-F1/)** Python library, which accesses official Formula 1 timing data. No manual downloads required.

Alternative: [Formula 1 World Championship Dataset on Kaggle](https://www.kaggle.com/datasets/rohanrao/formula-1-world-championship-1950-2020)

---

## 📜 License

MIT License
