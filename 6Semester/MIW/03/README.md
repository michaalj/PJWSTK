# Assignment 3 — Classical Classifiers Comparison

## Topic
Systematic comparison of classical machine learning classifiers on a synthetic non-linearly separable dataset.

## Task Summary
All classifiers are evaluated on the `make_moons` dataset (10,000 samples, noise=0.4), split 80/20 train/test. Decision boundaries are visualised and results compared.

## Classifiers Tested
| Classifier | Configuration | Test Accuracy |
|------------|--------------|---------------|
| Decision Tree (Gini) | max_depth=2 | 86.3% |
| Decision Tree (Entropy) | max_depth=2 | 86.3% |
| Random Forest | 100 trees | 85.5% |
| Logistic Regression | — | 84.2% |
| SVM | RBF kernel | 87.2% |
| **Voting Classifier** | RF + LR + SVM | **87.2%** |

## Files
```
03/
├── assignment.txt
└── solution/
    └── solution.ipynb    # Full comparison notebook
```

## How to Run
Open `solution/solution.ipynb` in Jupyter and run all cells.

## Key Findings
- SVM achieves the best individual accuracy on this non-linearly separable data
- Voting Classifier (soft voting) equals SVM performance by combining weaker classifiers
- Decision Trees with limited depth (=2) avoid overfitting effectively
- More RF trees beyond 100–200 yield diminishing returns on this dataset
