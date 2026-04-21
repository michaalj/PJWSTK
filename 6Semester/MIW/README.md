# MIW — Knowledge Engineering Methods
### *Metody Inżynierii Wiedzy* · PJWSTK · 6th Semester

A collection of assignments covering core techniques in machine learning and knowledge engineering — from probabilistic models and classical classifiers, through deep learning, to logic-based knowledge representation in Prolog.

---

## Assignments Overview

| # | Topic | Key Concepts | Language |
|---|-------|-------------|----------|
| [01](01/) | Rock, Paper, Scissors — Markov Chain | HMM, transition matrix, reinforcement learning | Python |
| [02](02/) | Multi-class Logistic Regression | Softmax, one-vs-rest, gradient descent | Python (Jupyter) |
| [03](03/) | Classical Classifiers Comparison | Decision Tree, Random Forest, SVM, Voting | Python (Jupyter) |
| [04](04/) | Neural Network — Backpropagation | ReLU, NumPy, manual gradient computation | Python (Jupyter) |
| [05](05/) | CNN Image Classification | Convolutional layers, CIFAR-10, Keras | Python (Jupyter) |
| [06](06/) | Time Series Forecasting | AR model, LSTM, stock prices | Python (Jupyter) |
| [07](07/) | Autoencoders — Unsupervised Learning | Convolutional autoencoder, KNN clustering | Python |
| [Projekt](Projekt/) | Home Navigation System | Prolog facts, rules, dynamic DB, BFS | Prolog |

---

## Folder Structure

Each assignment folder follows this layout:

```
XX/
├── README.md          # Assignment summary, results, instructions
├── assignment.txt     # Original task description (translated to English)
├── solution/          # Solution file(s)
│   └── solution.py / solution.ipynb / ...
└── references/        # Reference materials provided with the assignment (if any)
    └── ...
```

---

## Assignment Summaries

### 01 — Rock, Paper, Scissors (Markov Chain)
A self-learning agent plays against a fixed-strategy computer opponent. The 3×3 transition matrix is updated after each game using a multiplicative reinforcement rule. The cash balance is plotted over time to visualise learning progress.

### 02 — Softmax Logistic Regression
Three binary logistic regression classifiers are trained on the Iris dataset (one per class). Softmax normalization converts their raw scores into class probabilities. A decision boundary visualisation is included.

### 03 — Classical Classifiers
Systematic benchmarking of Decision Trees (Gini/Entropy), Random Forests, SVM, Logistic Regression, and a Voting Classifier on the synthetic `make_moons` dataset. SVM and the Voting Classifier achieve ~87% accuracy.

### 04 — Neural Network (ReLU Backpropagation)
Python/NumPy port of a MATLAB/Scilab two-layer network with ReLU activation. **Bug fixed:** the original reference code applied the sigmoid derivative during backpropagation of the ReLU layer — corrected to `(X > 0).astype(float)`.

### 05 — CNN on CIFAR-10
Binary classification (Animals vs Vehicles) with 1-, 2-, and 3-layer CNNs. The 2-layer model achieves 88.3% — the best result. The 3-layer model slightly overfits on the 30% training split.

### 06 — Time Series: AR vs LSTM
Stock price forecasting for Alior Bank. The linear AR model (OLS via pseudo-inverse) outperforms the LSTM (RMSE 0.52 vs 1.12), indicating strong linear autocorrelation in the data.

### 07 — Autoencoder + KNN
A convolutional autoencoder is trained on MNIST without labels. The encoder portion is extracted and used to generate latent feature vectors. KNN on these vectors achieves digit classification without explicit supervision. Cluster purity analysis shows how well the latent space separates digit classes.

### Projekt — Prolog Home Navigation
A 5-room apartment modelled in Prolog. Supports spatial queries (`near`, `between_objects`, `above`), agent navigation (`go_to`, `shortest_path`), object interaction (`pick_up`, `put_down`), dynamic fact management, and room description predicates.

---

## Requirements

### Python Assignments (01–07)
```
numpy
matplotlib
scikit-learn
tensorflow / keras
scipy
```

Install with:
```bash
pip install numpy matplotlib scikit-learn tensorflow scipy
```

### Prolog Project
- [SWI-Prolog](https://www.swi-prolog.org/) (recommended)
