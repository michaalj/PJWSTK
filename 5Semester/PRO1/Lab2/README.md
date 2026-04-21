# Lab 2 — Housing Price Prediction (Regression)

## Topic
Regression models for predicting median house values using the California Housing dataset. Covers linear models, regularization, and tree-based regressors.

## Files

| File | Description |
|---|---|
| `Lab2_HousingPrice_Prediction_S.ipynb` | Main notebook — all tasks solved |
| `Lab2_Classification_Exercises.xlsx` | Non-programming exercise (classification tasks) |
| `Housing.csv` | California Housing dataset (20,640 records, 9 features) |
| `Cw2_Classification.pdf` | Lab task sheet — classification exercises |
| `Cw3_Classification_Python2.pdf` | Lab task sheet — Python classification |

## Tasks Summary

| Task | Description |
|---|---|
| 1 | Load `Housing.csv`, encode `ocean_proximity`, fill missing values |
| 2 | Remove outliers using IQR method |
| 3 | Train/test split (70/30) |
| 4 | Linear Regression — evaluate RMSE |
| 5 | Ridge regression with GridSearchCV (alpha search) |
| 6 | Lasso regression (alpha=0.01) |
| 7 | Decision Tree Regressor (max_depth=11) |
| 8 | Random Forest Regressor (n_estimators=100) |
| 9 | Visualize predicted vs. true values |

## Libraries
`pandas`, `numpy`, `matplotlib`, `scikit-learn`
