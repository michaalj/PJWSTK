"""
05_evaluation.py
================
Step 5: Model Evaluation
Generates a comprehensive evaluation report including:

  - Confusion matrices for all three models
  - Full classification report (Precision, Recall, F1 per class)
  - ROC curves with AUC scores
  - Feature importance plots (Random Forest & XGBoost)
  - SHAP summary plot for XGBoost (model interpretability)

All plots saved to data/plots/
"""

import os
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
import joblib

from sklearn.model_selection import train_test_split
from sklearn.metrics import (
    confusion_matrix,
    classification_report,
    roc_curve,
    auc,
    ConfusionMatrixDisplay,
)

os.makedirs("data/plots", exist_ok=True)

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

# Stratified split preserves class proportions in both sets
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, stratify=y, random_state=42
)

# ---------------------------------------------------------------
# Load trained models
# ---------------------------------------------------------------
model_files = {
    "Logistic Regression": "data/models/logistic_regression.pkl",
    "Random Forest":        "data/models/random_forest.pkl",
    "XGBoost":              "data/models/xgboost.pkl",
}
models = {name: joblib.load(path) for name, path in model_files.items()}

# ---------------------------------------------------------------
# 1. Confusion matrices
# ---------------------------------------------------------------
fig, axes = plt.subplots(1, 3, figsize=(15, 4))
fig.suptitle("Confusion Matrices – Model Comparison", fontsize=13, fontweight="bold")

for ax, (name, model) in zip(axes, models.items()):
    y_pred = model.predict(X_test)
    cm = confusion_matrix(y_test, y_pred)
    disp = ConfusionMatrixDisplay(
        confusion_matrix=cm,
        display_labels=["No Podium", "Podium"]
    )
    disp.plot(ax=ax, colorbar=False, cmap="Blues")
    ax.set_title(name)

plt.tight_layout()
plt.savefig("data/plots/05_confusion_matrices.png", dpi=150)
plt.close()
print("Saved: 05_confusion_matrices.png")

# ---------------------------------------------------------------
# 2. Classification reports
# ---------------------------------------------------------------
print("\n=== Classification Reports (test set) ===")
for name, model in models.items():
    y_pred = model.predict(X_test)
    print(f"\n--- {name} ---")
    print(classification_report(y_test, y_pred, target_names=["No Podium", "Podium"]))

# ---------------------------------------------------------------
# 3. ROC curves
# ---------------------------------------------------------------
plt.figure(figsize=(8, 6))
colors = ["#e74c3c", "#2ecc71", "#3498db"]

for (name, model), color in zip(models.items(), colors):
    y_proba = model.predict_proba(X_test)[:, 1]
    fpr, tpr, _ = roc_curve(y_test, y_proba)
    roc_auc_score = auc(fpr, tpr)
    plt.plot(fpr, tpr, color=color, lw=2, label=f"{name} (AUC = {roc_auc_score:.3f})")

plt.plot([0, 1], [0, 1], "k--", lw=1, label="Random classifier")
plt.xlabel("False Positive Rate")
plt.ylabel("True Positive Rate")
plt.title("ROC Curves – Model Comparison", fontsize=13, fontweight="bold")
plt.legend(loc="lower right")
plt.tight_layout()
plt.savefig("data/plots/06_roc_curves.png", dpi=150)
plt.close()
print("Saved: 06_roc_curves.png")

# ---------------------------------------------------------------
# 4. Feature importance – Random Forest & XGBoost
# ---------------------------------------------------------------
fig, axes = plt.subplots(1, 2, figsize=(14, 5))
fig.suptitle("Feature Importance", fontsize=13, fontweight="bold")

for ax, model_name in zip(axes, ["Random Forest", "XGBoost"]):
    model = models[model_name]
    importances = model.feature_importances_
    fi_df = pd.DataFrame({"Feature": FEATURES, "Importance": importances})
    fi_df = fi_df.sort_values("Importance", ascending=True)
    ax.barh(fi_df["Feature"], fi_df["Importance"], color="#3498db")
    ax.set_title(model_name)
    ax.set_xlabel("Feature Importance")

plt.tight_layout()
plt.savefig("data/plots/07_feature_importance.png", dpi=150)
plt.close()
print("Saved: 07_feature_importance.png")

# ---------------------------------------------------------------
# 5. SHAP Summary Plot – XGBoost
# Provides per-feature directional impact on model output.
# High SHAP value = pushes prediction toward "Podium"
# ---------------------------------------------------------------
try:
    import shap

    xgb_model = models["XGBoost"]
    explainer = shap.TreeExplainer(xgb_model)
    shap_values = explainer.shap_values(X_test)

    plt.figure(figsize=(9, 5))
    shap.summary_plot(shap_values, X_test, feature_names=FEATURES, show=False)
    plt.title("SHAP Summary Plot – XGBoost", fontsize=12, fontweight="bold")
    plt.tight_layout()
    plt.savefig("data/plots/08_shap_summary.png", dpi=150, bbox_inches="tight")
    plt.close()
    print("Saved: 08_shap_summary.png")

except ImportError:
    print("WARNING: SHAP not installed. Run: pip install shap")

# ---------------------------------------------------------------
# 6. Cross-validation results summary
# ---------------------------------------------------------------
cv_results = pd.read_csv("data/models/cv_results.csv", index_col=0)
print("\n=== Cross-Validation Results Summary ===")
print(cv_results.to_string())

print("\nEvaluation complete. All plots saved to: data/plots/")
