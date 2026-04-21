# Assignment 4 — Neural Network with Backpropagation (ReLU)

## Topic
Python/NumPy translation of a MATLAB/Scilab two-layer neural network with ReLU activation and manual backpropagation.

## Task Summary
A 1-hidden-layer network (5 ReLU neurons → linear output) is trained on regression data using gradient descent. The implementation correctly computes the ReLU derivative during backpropagation.

## Architecture
```
Input (1) → Hidden (5, ReLU) → Output (1, Linear)
```

## Bug Fixed
The original Scilab reference code incorrectly used the sigmoid derivative in the backpropagation step for a ReLU activation function:
```python
# WRONG (sigmoid derivative):
sigmoid_derivative = np.exp(X) / (1 + np.exp(X))

# CORRECT (ReLU derivative):
relu_derivative = (X > 0).astype(float)
```

## Files
```
04/
├── assignment.txt
├── solution/
│   └── solution.ipynb    # Python NumPy implementation
└── references/
    ├── relu.m             # MATLAB ReLU reference
    ├── relu.sce           # Scilab ReLU reference
    ├── siec.m             # MATLAB base network
    └── siec.sce           # Scilab base network
```

## How to Run
1. Place `dane14.txt` in `solution/`
2. Open `solution/solution.ipynb` and run all cells

## Hyperparameters
- Learning rate: 0.001
- Hidden neurons: 5
- Epochs: 200
