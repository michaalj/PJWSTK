# ZD6 - Classification on loty.csv using 4 classifiers:
#         k-Nearest Neighbours, Naive Bayes, Decision Tree, SVM
#   Builds on the preprocessing pipeline of Z4 (loty).

import pandas as pd
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import LabelEncoder, StandardScaler
from sklearn.neighbors import KNeighborsClassifier
from sklearn.naive_bayes import GaussianNB
from sklearn.tree import DecisionTreeClassifier
from sklearn.svm import SVC
from sklearn.metrics import (
    accuracy_score, precision_score, recall_score,
    f1_score, confusion_matrix, classification_report
)

# ── Preprocessing (same as Z4 loty) ──────────────────────────────────────────

print("=" * 65)
print("  ZD6 — Classification Demo on Airline Satisfaction (loty.csv)")
print("=" * 65)

df = pd.read_csv("loty.csv")

# Drop identifier columns
df.drop(columns=[c for c in ["Unnamed: 0", "id"] if c in df.columns], inplace=True)

# Drop rows with missing values
df.dropna(inplace=True)
df.reset_index(drop=True, inplace=True)

# Encode string columns
le = LabelEncoder()
for col in df.select_dtypes(include=["object", "str"]).columns:
    df[col] = le.fit_transform(df[col].astype(str))

TARGET = "satisfaction"
X = df.drop(columns=[TARGET])
y = df[TARGET]

# Split 60 / 20 / 20
X_train, X_temp, y_train, y_temp = train_test_split(
    X, y, test_size=0.40, random_state=42, stratify=y
)
X_valid, X_test, y_valid, y_test = train_test_split(
    X_temp, y_temp, test_size=0.50, random_state=42, stratify=y_temp
)

scaler = StandardScaler()
X_train_s = scaler.fit_transform(X_train)
X_valid_s = scaler.transform(X_valid)
X_test_s  = scaler.transform(X_test)

print(f"\nData prepared: {len(X_train)} train | {len(X_valid)} valid | {len(X_test)} test rows")
print(f"Features: {X.shape[1]}   Target: '{TARGET}'  Classes: {sorted(y.unique())}\n")

# ── Classifiers ───────────────────────────────────────────────────────────────

classifiers = {
    "K-Nearest Neighbours (k=5)": KNeighborsClassifier(n_neighbors=5, n_jobs=-1),
    "Naive Bayes (Gaussian)"     : GaussianNB(),
    "Decision Tree (max_depth=8)": DecisionTreeClassifier(max_depth=8, random_state=42),
    "Support Vector Machine"     : SVC(kernel="rbf", C=1.0, random_state=42),
}

results = []

for name, clf in classifiers.items():
    print("─" * 65)
    print(f"  Classifier: {name}")

    clf.fit(X_train_s, y_train)

    y_pred_valid = clf.predict(X_valid_s)
    y_pred_test  = clf.predict(X_test_s)

    acc_v = accuracy_score(y_valid, y_pred_valid)
    acc_t = accuracy_score(y_test,  y_pred_test)
    f1_t  = f1_score(y_test, y_pred_test, average="weighted")
    prec  = precision_score(y_test, y_pred_test, average="weighted", zero_division=0)
    rec   = recall_score(y_test, y_pred_test, average="weighted", zero_division=0)

    print(f"  Validation accuracy : {acc_v:.4f}")
    print(f"  Test accuracy       : {acc_t:.4f}")
    print(f"  Test F1 (weighted)  : {f1_t:.4f}")
    print(f"  Test Precision      : {prec:.4f}")
    print(f"  Test Recall         : {rec:.4f}")
    print(f"\n  Confusion matrix (test):")
    cm = confusion_matrix(y_test, y_pred_test)
    print(f"  {cm}")
    print(f"\n  Classification report (test):\n{classification_report(y_test, y_pred_test)}")

    results.append({
        "Classifier": name,
        "Val Acc":  round(acc_v, 4),
        "Test Acc": round(acc_t, 4),
        "F1":       round(f1_t,  4),
    })

# ── Summary ───────────────────────────────────────────────────────────────────

print("=" * 65)
print("  SUMMARY — All Classifiers")
print("=" * 65)
results_df = pd.DataFrame(results).sort_values("Test Acc", ascending=False)
print(results_df.to_string(index=False))

best = results_df.iloc[0]
print(f"\nBest classifier: {best['Classifier']}  (Test Acc = {best['Test Acc']})")
