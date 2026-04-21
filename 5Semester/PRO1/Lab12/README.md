# Lab 12 — Introduction to Neural Networks

## Topic
Building and optimizing neural networks with Keras for binary classification (Diabetes dataset) and multi-class classification (MNIST). Includes both high-level Sequential API and low-level manual layer construction with TensorFlow.

## Files

| File | Description |
|---|---|
| `Lab12_Intro_SNN_S.ipynb` | Main notebook — all tasks solved |
| `diabetes.csv` | Pima Indians Diabetes dataset (768 records, 9 features) |

> Note: MNIST data files (`mnist_train.csv`, `mnist_test.csv`) are stored in the `Lab3/` folder.

## Tasks Summary

### Part 1: Diabetes Classification
| Task | Description | Result |
|---|---|---|
| 1 | Load diabetes.csv, handle zero values (replace with column mean) | 768 records, 9 columns |
| 2 | Baseline Sequential model (32 → sigmoid) | Accuracy: 0.643 |
| 3 | Optimize: add hidden layer, tune loss function, analyze ROC curve | +hidden layer improves accuracy |

### Part 2: MNIST Image Classification
| Task | Description | Result |
|---|---|---|
| 4 | Load MNIST, normalize to [0, 1] | 60,000 / 10,000 samples |
| 5 | Sequential network with shared activation | — |
| 6 | Architecture tuning (layers, neurons) for best accuracy | — |
| 7 | Manual layer-by-layer architecture (TF v1 style) | Val accuracy: 0.9784 |
| 8 | Optimize layer parameters for maximum accuracy | — |
| 9 | Summary: Diabetes classification results | — |
| 10 | Summary: MNIST — architecture, max accuracy, training time | — |

## Libraries
`pandas`, `numpy`, `matplotlib`, `tensorflow`, `keras`, `scikit-learn`
