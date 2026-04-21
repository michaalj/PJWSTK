# Lab 3 — Decision Trees & Regression

## Topic
Decision Tree and Random Forest regression on the Housing dataset, with IQR-based outlier removal and comparison against linear models (Ridge, Lasso).

## Files

| File | Description |
|---|---|
| `Lab3_DecisionTrees_Regression_Housing.ipynb` | Main notebook — all tasks solved |
| `Lab3_Regression_Housing_script.py` | Original Python script (pre-notebook version) |
| `Car_examples.xlsx` | Non-programming exercise — decision tree for car classification |
| `mnist_train.csv` | MNIST training data (60,000 samples) |
| `mnist_test.csv` | MNIST test data (10,000 samples) |
| `Cw4_DT_RF_2024.pdf` | Lab task sheet — Decision Trees & Random Forest |

## Tasks Summary

| Task | Description |
|---|---|
| 1 | Load Housing.csv, encode categorical feature, fill missing values |
| 2 | Remove outliers (IQR method) |
| 3 | Train/test split (70/30) |
| 4 | Linear Regression — RMSE |
| 5 | Ridge regression with GridSearchCV |
| 6 | Lasso regression |
| 7 | Decision Tree Regressor (max_depth=11) |
| 8 | Random Forest Regressor (n_estimators=100) |
| 9 | Visualization: predicted vs. true values |
| 10 | Summary: model comparison by RMSE |

## Non-Programming Exercise
`Car_examples.xlsx` contains a car dataset for manually constructing a decision tree (attribute selection, splitting criteria) — solved in the Excel file.

## Libraries
`pandas`, `numpy`, `matplotlib`, `scikit-learn`
