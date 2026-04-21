# MPP 4 – Naive Bayes Classifier (Iris Dataset)

## Description
Implements a Gaussian Naive Bayes classifier from scratch on the Iris dataset.

## Features
- Loads training and test data from `iris_training.txt` / `iris_test.txt`
- Computes per-class, per-feature Gaussian parameters (mean and variance)
- Prints parameters before and after smoothing
- Applies Laplace-style variance smoothing wherever variance is zero;  
  always force-smooths feature 0 as required by the assignment
- Outputs accuracy and a full confusion matrix
- Supports repeated manual entry of feature vectors for classification

## How to Run
1. Open `Main/` in VS Code with the Java Extension Pack installed
2. Run `Main.java` from `src/`
3. Results are printed automatically; enter feature vectors at the `>` prompt; type `q` to quit

## Algorithm
- **Model:** Gaussian Naive Bayes — P(x | C) modelled as Gaussian PDF
- **Prediction:** argmax over log-posterior: log P(C) + Σ log P(xᵢ | C)
- **Smoothing:** ε = 1×10⁻⁶ added to variance when zero (forced on feature 0)
- No ML libraries used

## Example Output
```
=== Gaussian parameters before smoothing ===
  Iris-setosa:
    feature 0: mean=5.0060, variance=0.123400

=== Test Results ===
Accuracy: 96.67% (29 / 30)

Confusion matrix (rows = actual, columns = predicted):
                    Iris-setosa         Iris-versicolor     Iris-virginica
Iris-setosa         10                  0                   0
Iris-versicolor     0                   9                   1
Iris-virginica      0                   0                   10
```
