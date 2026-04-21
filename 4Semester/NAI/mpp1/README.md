# MPP 1 – k-Nearest Neighbors (kNN) Classifier

## Description
Implements the k-Nearest Neighbors classification algorithm from scratch on the Iris dataset.

## Features
- Loads training and test data from `iris_training.txt` / `iris_test.txt`
- Accepts any number of conditional attributes (no hardcoded feature count)
- Prompts for `k` at runtime
- Reports correctly classified count and accuracy in percent
- Supports repeated manual entry of feature vectors for single-instance classification

## How to Run
1. Open `Main/` in VS Code with the Java Extension Pack installed
2. Run `Main.java` from `src/`
3. Enter `k` when prompted
4. Enter feature vectors for manual predictions; type `q` to quit

## Data Format
Whitespace-separated values; last column is the class label (e.g. `Iris-setosa`).  
Decimal separator: comma (European format, e.g. `5,4` = 5.4).

## Algorithm
- **Distance metric:** Euclidean distance (computed with arithmetic operations, no ML libraries)
- **Classification:** majority vote among k nearest neighbours

## Example Output
```
Training samples: 120
Test samples:     30
Enter k: 3

=== Test Results ===
Correctly classified: 28 / 30
Accuracy: 93.33%
```
