# Lab 1 — Iris Classification

## Topic
Introduction to classification using the Iris dataset. Covers data loading, exploration, visualization, and two baseline classifiers.

## Files

| File | Description |
|---|---|
| `Lab1_Iris_Classification_S.ipynb` | Main notebook — all tasks solved |
| `Lab1_Specialization_Data.xlsx` | Non-programming exercise (specialization data) |
| `iris.csv.txt` | Iris dataset (150 samples, 4 features, 3 classes) |
| `Zadania1.pdf` | Lab task sheet (original) |

## Tasks Summary

| Task | Description | Result |
|---|---|---|
| 1 | Load Iris dataset from local disk | — |
| 2 | Data overview: shape, types, distribution | 50 samples per class |
| 3 | Correlation matrix + scatter plot | petal_width & petal_len most correlated |
| 4 | Box plots for all attributes | — |
| 5 | k-NN classifier (k=3) | Accuracy = 0.98 |
| 6 | Automatic k selection (k=1..10) | Best k found by accuracy |
| 7 | Naive Bayes classifier | Accuracy = 0.96 |
| 8 | Model comparison (k-NN vs NB) | k-NN: 0.98, NB: 0.96 (CV: 0.95) |

## Libraries
`pandas`, `matplotlib`, `scikit-learn`
