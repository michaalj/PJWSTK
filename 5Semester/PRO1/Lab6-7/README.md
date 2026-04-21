# Lab 6-7 — Dimensionality Reduction (PCA)

## Topic
Principal Component Analysis (PCA) applied to MNIST. Explores variance explained by different numbers of components, compresses the data to 90% explained variance, and compares classifier performance and training time on original vs. reduced data.

## Files

| File | Description |
|---|---|
| `Lab6_7_MNIST_dimRed_S.ipynb` | Main notebook — all tasks solved |

> Note: MNIST data files (`mnist_train.csv`, `mnist_test.csv`) are stored in the `Lab3/` folder.

## Tasks Summary

| Task | Description | Result |
|---|---|---|
| 1 | Load MNIST, initial analysis | 60,000 × 784 features |
| 2 | PCA analysis — explained variance ratio | — |
| 2.1 | Find dimensions for 90% variance | 87 dimensions |
| 2.2 | Variance vs. dimensions in range [10, 150] | — |
| 3 | Apply PCA (90% variance), transform train & test | 784 → 87 features |
| 4 | Visualize original vs. compressed images | — |
| 5 | Decision Tree on original data | Time: 817s, Accuracy: 88.09% |
| 6 | Decision Tree on compressed data | Time: 616s, Accuracy: 84.48% |
| 7 | Logistic Regression on original data | Time: 812s, Accuracy: 92.13% |
| 8 | Logistic Regression on compressed data | Time: 372s, Accuracy: 91.97% |
| 9 | k-NN on original vs. compressed data | k-NN original: 96.88% / reduced: 97.28% |
| 10 | Summary: time savings and accuracy trade-offs | k-NN gains accuracy; LR saves 54% time |

## Key Conclusion
PCA reduces training time significantly (up to 54% for Logistic Regression) with minimal accuracy loss. k-NN on PCA-reduced data is both faster and slightly more accurate.

## Libraries
`pandas`, `numpy`, `matplotlib`, `scikit-learn`
