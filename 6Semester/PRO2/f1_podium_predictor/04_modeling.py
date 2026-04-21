"""
04_modeling.py
==============
Step 4: Model Training and Comparison
Three binary classifiers are trained and evaluated:

  1. Logistic Regression  – interpretable linear baseline
  2. Random Forest        – ensemble method, handles non-linearity
  3. XGBoost              – gradient boosting, typically best performance

Validation strategy: Stratified K-Fold (k=5)
  – preserves class balance across all folds
  – more reliable than a single train/test split

Outputs
-------
data/models/cv_results.csv           – cross-validation scores for all models
data/models/best_model.pkl           – best model (by ROC-AUC), trained on full data
data/models/model_meta.pkl           – metadata: feature list, model name
data/models/<model_name>.pkl         – all individual trained models
"""

import os
import pandas as pd
import numpy as np
import joblib

from sklearn.linear_model import LogisticRegression
from sklearn.ensemble import RandomForestClassifier
from sklearn.preprocessing import StandardScaler
from sklearn.pipeline import Pipeline
from sklearn.model_selection import StratifiedKFold, cross_validate
from xgboost import XGBClassifier

os.makedirs("data/models", exist_ok=True)

# ---------------------------------------------------------------
# Load data
# ---------------------------------------------------------------
df = pd.read_csv("data/processed/f1_features.csv")

FEATURES = [
    "GridPosition",
    "BestQualiTime_s",
    "RelativeQualiGap",
    "DriverCircuitWinRate",
    "CircuitType_enc",
    "DriverAvgFinish_5",
]
TARGET = "OnPodium"

X = df[FEATURES]
y = df[TARGET]

print(f"Dataset shape: {X.shape}")
print(f"Class distribution: {y.value_counts().to_dict()}  (0=no podium, 1=podium)")
print(f"Positive class rate: {y.mean():.2%}\n")

# ---------------------------------------------------------------
# Model definitions
# ---------------------------------------------------------------
cv = StratifiedKFold(n_splits=5, shuffle=True, random_state=42)

# class_weight / scale_pos_weight compensate for class imbalance
# (~3 drivers per race finish on podium out of ~20 → ~15% positive rate)
pos_weight = (y == 0).sum() / (y == 1).sum()

models = {
    "Logistic Regression": Pipeline([
        ("scaler", StandardScaler()),
        ("clf", LogisticRegression(
            max_iter=1000,
            class_weight="balanced",
            random_state=42
        ))
    ]),
    "Random Forest": RandomForestClassifier(
        n_estimators=200,
        max_depth=8,
        class_weight="balanced",
        random_state=42
    ),
    "XGBoost": XGBClassifier(
        n_estimators=300,
        max_depth=5,
        learning_rate=0.05,
        scale_pos_weight=pos_weight,
        use_label_encoder=False,
        eval_metric="logloss",
        random_state=42
    ),
}

# ---------------------------------------------------------------
# Cross-validation for all models
# ---------------------------------------------------------------
SCORING = ["accuracy", "precision", "recall", "f1", "roc_auc"]
cv_results = {}

for name, model in models.items():
    print(f"Training: {name} ...")
    scores = cross_validate(model, X, y, cv=cv, scoring=SCORING, n_jobs=-1)
    cv_results[name] = {metric: scores[f"test_{metric}"].mean() for metric in SCORING}
    r = cv_results[name]
    print(
        f"  Accuracy: {r['accuracy']:.3f}  |  "
        f"F1: {r['f1']:.3f}  |  "
        f"ROC-AUC: {r['roc_auc']:.3f}  |  "
        f"Precision: {r['precision']:.3f}  |  "
        f"Recall: {r['recall']:.3f}"
    )

# ---------------------------------------------------------------
# Results summary
# ---------------------------------------------------------------
results_df = pd.DataFrame(cv_results).T.round(4)
print("\n=== Cross-Validation Summary (Stratified 5-Fold) ===")
print(results_df.to_string())
results_df.to_csv("data/models/cv_results.csv")

# ---------------------------------------------------------------
# Train best model on full dataset
# ---------------------------------------------------------------
best_model_name = results_df["roc_auc"].idxmax()
print(f"\nBest model by ROC-AUC: {best_model_name}")

best_model = models[best_model_name]
best_model.fit(X, y)
joblib.dump(best_model, "data/models/best_model.pkl")
joblib.dump(
    {"features": FEATURES, "target": TARGET, "model_name": best_model_name},
    "data/models/model_meta.pkl"
)

# Save all individual models
for name, model in models.items():
    model.fit(X, y)
    safe_name = name.lower().replace(" ", "_")
    joblib.dump(model, f"data/models/{safe_name}.pkl")
    print(f"Saved: data/models/{safe_name}.pkl")

print("\nAll models saved to data/models/")
