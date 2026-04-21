# Assignment 2 — Multi-class Logistic Regression (Softmax)

## Topic
Implementation of a multi-class softmax classifier using one-vs-rest binary logistic regression on the Iris dataset.

## Task Summary
Three binary logistic regression classifiers are trained — one per Iris species. Their raw scores are combined with softmax normalization to produce class probabilities.

## Algorithm
- **Dataset:** Iris (150 samples, 3 classes, 2 features: petal length & width)
- **Strategy:** One-vs-Rest (OvR) with gradient descent logistic regression
- **Softmax:** normalizes three binary classifier scores into a probability distribution
- **Split:** 70% train / 30% test

## Files
```
02/
├── assignment.txt
├── solution/
│   └── solution.ipynb           # Main notebook
└── references/
    ├── binary_logistic_regression.py  # Reference binary classifier
    └── plot_utils.py                  # Decision region plotting utility
```

## How to Run
Open `solution/solution.ipynb` in Jupyter and run all cells.

## Key Results
| Classifier | Training Accuracy |
|------------|------------------|
| Class 0 (Setosa) | ~100% |
| Class 1 (Versicolor) | ~67% |
| Class 2 (Virginica) | ~95% |
| **Test set (Softmax)** | **~67%** |

Class 1 (Iris versicolor) is challenging because it overlaps with class 2 in 2D petal feature space.
