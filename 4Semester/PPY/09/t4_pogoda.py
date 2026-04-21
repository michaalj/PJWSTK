# Z4 (pogoda.csv) - Load and prepare weather data for machine learning.
#
# Steps:
#   1. Load and display data
#   2. Display row count before operations
#   3. Drop uninformative columns (high null ratio)
#   4. Drop rows with missing values
#   5. Display row count after
#   6. Display first 30 rows
#   7. Encode string columns to numeric
#   8. Display first 30 rows after encoding
#   9. Split into train / valid / test
#  10. Scale features + optional oversampling (SMOTE if imbalanced)

import pandas as pd
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import LabelEncoder, StandardScaler

# ── Optional: SMOTE for oversampling (install: pip install imbalanced-learn) ──
try:
    from imblearn.over_sampling import SMOTE
    SMOTE_AVAILABLE = True
except ImportError:
    SMOTE_AVAILABLE = False

# ═══════════════════════════════════════════════════════════════════════════════
# 1. Load and display data
# ═══════════════════════════════════════════════════════════════════════════════

print("=" * 60)
print("  Weather Dataset (pogoda.csv) — ML Preprocessing")
print("=" * 60)

df = pd.read_csv("pogoda.csv")

print("\n[1] Raw data sample (first 5 rows):")
print(df.head())
print("\nColumn dtypes:")
print(df.dtypes)

# ═══════════════════════════════════════════════════════════════════════════════
# 2. Row count before
# ═══════════════════════════════════════════════════════════════════════════════

print(f"\n[2] Row count BEFORE cleaning: {len(df)}")
print(f"    Column count             : {df.shape[1]}")

# ═══════════════════════════════════════════════════════════════════════════════
# 3. Drop uninformative columns
#    Criterion: columns with > 40% missing values OR identifier-like columns
# ═══════════════════════════════════════════════════════════════════════════════

THRESHOLD = 0.40
null_ratios = df.isnull().mean()
drop_cols = list(null_ratios[null_ratios > THRESHOLD].index)
# Also drop 'Date' and 'Location' — not ML features
drop_cols += [c for c in ["Date", "Location"] if c in df.columns and c not in drop_cols]

print(f"\n[3] Dropping columns (>{THRESHOLD*100:.0f}% nulls or non-informative): {drop_cols}")
df.drop(columns=drop_cols, inplace=True)

# ═══════════════════════════════════════════════════════════════════════════════
# 4. Drop rows with missing values
# ═══════════════════════════════════════════════════════════════════════════════

df.dropna(inplace=True)
df.reset_index(drop=True, inplace=True)

# ═══════════════════════════════════════════════════════════════════════════════
# 5. Row count after
# ═══════════════════════════════════════════════════════════════════════════════

print(f"\n[5] Row count AFTER cleaning : {len(df)}")
print(f"    Column count             : {df.shape[1]}")

# ═══════════════════════════════════════════════════════════════════════════════
# 6. First 30 rows after cleaning
# ═══════════════════════════════════════════════════════════════════════════════

print("\n[6] First 30 rows after cleaning:")
print(df.head(30).to_string())

# ═══════════════════════════════════════════════════════════════════════════════
# 7. Encode string columns to numeric
# ═══════════════════════════════════════════════════════════════════════════════

le = LabelEncoder()
string_cols = df.select_dtypes(include=["object", "str"]).columns.tolist()

print(f"\n[7] Encoding string columns: {string_cols}")

label_maps: dict[str, dict] = {}
for col in string_cols:
    df[col] = le.fit_transform(df[col].astype(str))
    label_maps[col] = dict(zip(le.classes_, le.transform(le.classes_)))
    print(f"    {col}: {label_maps[col]}")

# ═══════════════════════════════════════════════════════════════════════════════
# 8. First 30 rows after encoding
# ═══════════════════════════════════════════════════════════════════════════════

print("\n[8] First 30 rows after encoding:")
print(df.head(30).to_string())

# ═══════════════════════════════════════════════════════════════════════════════
# 9. Split into train / valid / test  (60% / 20% / 20%)
# ═══════════════════════════════════════════════════════════════════════════════

TARGET = "RainTomorrow"
X = df.drop(columns=[TARGET])
y = df[TARGET]

X_train, X_temp, y_train, y_temp = train_test_split(
    X, y, test_size=0.40, random_state=42, stratify=y
)
X_valid, X_test, y_valid, y_test = train_test_split(
    X_temp, y_temp, test_size=0.50, random_state=42, stratify=y_temp
)

print(f"\n[9] Dataset split:")
print(f"    Train : {len(X_train):>7} rows  ({len(X_train)/len(X)*100:.1f}%)")
print(f"    Valid : {len(X_valid):>7} rows  ({len(X_valid)/len(X)*100:.1f}%)")
print(f"    Test  : {len(X_test):>7}  rows  ({len(X_test)/len(X)*100:.1f}%)")
print(f"\n    Class distribution (train):")
print(y_train.value_counts())

# ═══════════════════════════════════════════════════════════════════════════════
# 10. Scale features (StandardScaler) + optional SMOTE oversampling
# ═══════════════════════════════════════════════════════════════════════════════

scaler = StandardScaler()
X_train_scaled = scaler.fit_transform(X_train)
X_valid_scaled = scaler.transform(X_valid)
X_test_scaled  = scaler.transform(X_test)

print(f"\n[10] Features scaled with StandardScaler.")
print(f"     X_train_scaled shape: {X_train_scaled.shape}")

if SMOTE_AVAILABLE:
    class_counts = y_train.value_counts()
    minority_ratio = class_counts.min() / class_counts.max()
    if minority_ratio < 0.80:
        print(f"\n     Class imbalance detected (ratio={minority_ratio:.2f}) → applying SMOTE")
        sm = SMOTE(random_state=42)
        X_train_scaled, y_train = sm.fit_resample(X_train_scaled, y_train)
        print(f"     After SMOTE — X_train shape: {X_train_scaled.shape}")
        print(f"     Class distribution after SMOTE:\n{pd.Series(y_train).value_counts()}")
    else:
        print(f"\n     Classes balanced (ratio={minority_ratio:.2f}) — SMOTE not needed.")
else:
    print("\n     [!] imbalanced-learn not installed. Skipping SMOTE.")
    print("         Install with: pip install imbalanced-learn")

print("\nPreprocessing complete. Data ready for model training.")
print(f"Features used: {list(X.columns)}")
