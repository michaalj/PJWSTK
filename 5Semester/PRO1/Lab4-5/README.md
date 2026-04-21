# Lab 4-5 — MNIST Ensemble Learning

## Topic
Ensemble learning methods on the MNIST handwritten digit dataset (60,000 training samples, 784 features). Covers Decision Trees with hyperparameter tuning, Random Forest, ExtraTree, XGBoost, and image augmentation.

## Files

| File | Description |
|---|---|
| `Lab5_MNIST_EnsembleLearning_S.ipynb` | Main notebook — all tasks solved |
| `Task3_EnsembleLearning.py` | Supporting script — ensemble experiments |
| `Task4_Augmentation.py` | Supporting script — image augmentation experiments |

> Note: MNIST data files (`mnist_train.csv`, `mnist_test.csv`) are stored in the `Lab3/` folder.

## Tasks Summary

| Task | Description | Best Result |
|---|---|---|
| 1 | Load MNIST, add column names, analyze class distribution | 60,000 train / 10,000 test |
| 2 | Visualize first 8 training + 8 test images | — |
| 3.1 | Decision Tree baseline | Accuracy: 0.8656 |
| 3.2 | DT hyperparameter optimization (depth, criterion) | max_depth=20, entropy → 0.8855 |
| 3.3 | Visualize tree, identify top-5 important features | pixel462, 379, 402, 543, 598 |
| 4 | Random Forest (n_estimators=100, max_depth=30) | Accuracy: 0.9474 |
| 5 | ExtraTree (n_estimators=150, max_depth=30) | Accuracy: 0.9504 |
| 6 | XGBoost (n_estimators=20) | Accuracy: 0.9592 |
| 7 | Image augmentation (shift up/down/left/right) | 5× training set size |
| 8 | Retrain all models on augmented data | — |
| 9 | Compare training times | DT: 72s, RF: 215s, ET: 258s, XGB: 103s |
| 10 | Summary: best model and parameters | XGBoost on augmented data |

## Libraries
`pandas`, `numpy`, `matplotlib`, `scikit-learn`, `xgboost`, `scipy`
