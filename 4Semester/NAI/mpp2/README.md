# MPP 2 – Perceptron (Delta Rule) Binary Classifier

## Description
Trains a single perceptron using the delta (Widrow-Hoff) learning rule to distinguish  
**Iris-setosa** from the other two Iris classes.

## Features
- Loads training and test data from `iris_training.txt` / `iris_test.txt`
- Accepts any number of conditional attributes
- Trains until convergence (all samples correctly classified) or max epochs
- Reports accuracy on the test set
- Supports repeated manual entry of feature vectors for classification

## How to Run
1. Open `Main/` in VS Code with the Java Extension Pack installed
2. Run `Main.java` from `src/`
3. Enter feature vectors for manual predictions after training; type `q` to quit

## Algorithm
- **Activation function:** step function (output 0 or 1)
- **Learning rule:** delta rule — `w += η * (d − y) * x`, `θ -= η * (d − y)`
- **Learning rate:** 0.01
- No ML libraries used

## Example Output
```
Training perceptron (Iris-setosa vs rest) using delta rule...
Converged after 12 epoch(s).

=== Test Results ===
Correctly classified: 30 / 30
Accuracy: 100.00%
```
