# NAI – Artificial Intelligence Assignments

PJWSTK · 4th Semester · Artificial Intelligence Lab  
Language: Java · No ML libraries — all algorithms implemented from scratch.

---

## Projects

| # | Topic | Key Algorithm | Data |
|---|-------|--------------|------|
| [mpp1](mpp1/) | k-Nearest Neighbors | kNN (Euclidean distance) | Iris dataset |
| [mpp2](mpp2/) | Binary Perceptron | Delta rule (Widrow-Hoff) | Iris dataset |
| [mpp3](mpp3/) | Language Detection | Single-layer perceptron network | Letter-frequency vectors |
| [mpp4](mpp4/) | Naive Bayes Classifier | Gaussian NB + Laplace smoothing | Iris dataset |
| [mpp5](mpp5/) | k-Means Clustering | k-Means (squared Euclidean) | Iris dataset |
| [mpp6](mpp6/) | Knapsack Problem | Brute force (2ⁿ) + Greedy heuristic | 15 custom datasets |
| [mpp7](mpp7/) | Huffman Coding | Huffman tree (min-heap) | User-supplied strings |

---

## Rules
- No external or ML libraries — only `java.lang`, `java.util`, `java.io`, `java.lang.Math`
- All distances and computations done with arithmetic operations in loops
- Each project lives in `mppN/Main/` and is a standalone VS Code Java project

## Structure
```
NAI/
├── mpp1/          kNN classifier
├── mpp2/          Perceptron binary classifier
├── mpp3/          Language detection (perceptron network)
│   └── Main/
│       ├── TrainingFiles/{english,polish,spanish}/
│       └── TestFiles/{english,polish,spanish}/
├── mpp4/          Naive Bayes classifier
├── mpp5/          k-Means clustering
├── mpp6/          Knapsack: brute force + heuristic
└── mpp7/          Huffman coding
```

## How to Run Any Project
1. Open the project's `Main/` folder in VS Code
2. Install the **Extension Pack for Java** if not already installed
3. Open `src/Main.java` and click **Run** (or press F5)
