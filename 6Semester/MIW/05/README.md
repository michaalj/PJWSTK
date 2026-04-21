# Assignment 5 — CNN Image Classification (CIFAR-10)

## Topic
Binary image classification (Animals vs Vehicles) using convolutional neural networks on the CIFAR-10 dataset.

## Task Summary
Three CNN architectures with 1, 2, and 3 convolutional layers are compared on a 30/70 train/test split. Labels are remapped from 10 original classes to 2 binary categories.

## Label Mapping
| Binary Label | CIFAR-10 Classes |
|---|---|
| 1 — Animals | bird, cat, deer, dog, frog, horse (2–7) |
| 2 — Vehicles | airplane, automobile, ship, truck (0, 1, 8, 9) |

## Results
| Model | Architecture | Test Accuracy |
|-------|-------------|---------------|
| Model 1 | Conv(32) → Pool → Dense | 84.6% |
| **Model 2** | Conv(32) → Pool → Conv(64) → Pool → Dense | **88.3%** |
| Model 3 | Conv(32) → Pool → Conv(64) → Pool → Conv(128) → Pool → Dense | 87.7% |

## Files
```
05/
├── assignment.txt
└── solution/
    └── solution.ipynb    # CNN training and comparison notebook
```

## How to Run
1. Download CIFAR-10: https://www.cs.toronto.edu/~kriz/cifar.html
2. Extract `cifar-10-batches-py/` next to the notebook
3. Open `solution/solution.ipynb` and run all cells

## Key Finding
The 2-layer CNN is optimal. The 3-layer model slightly underperforms — the added depth introduces overfitting on the limited 30% training data.
