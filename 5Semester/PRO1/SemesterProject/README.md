# Semester Project — Letter Recognition

## Topic
Multi-class classification of handwritten letters (A–Z) from the UCI Letter Recognition dataset. Compares k-NN, Neural Networks, Naive Bayes, and k-Means clustering across different configurations.

## Files

| File | Description |
|---|---|
| `SemesterProject_LetterRecognition.ipynb` | Main project notebook — fully solved |
| `letter+recognition/` | UCI Letter Recognition dataset directory |
| `letter+recognition/letter-recognition.data` | Dataset (20,000 examples, 16 features, 26 classes) |

## Dataset
- **Source:** UCI Machine Learning Repository
- **Records:** 20,000
- **Features:** 16 numerical attributes (pixel statistics, 0–15)
- **Classes:** 26 letters A–Z
- **Balance:** ~770–810 samples per class (~3.8% each)
- **Split:** 16,000 training / 4,000 test

## Results Summary

| Model | Test Accuracy | Notes |
|---|---|---|
| k-NN (k=3, CV=10) | 95.03% | Best k via GridSearchCV |
| Neural Network — Variant 1 (64, 32) | 87.55% | 100 epochs |
| Neural Network — Variant 2 (128, 64, 32) | 92.53% | 100 epochs |
| **Neural Network — Variant 3 (256, 128, 64, 32)** | **95.30%** | **Best model** |
| Neural Network — Variant 4 (512, 256, 128, 64, 32) | 94.38% | Diminishing returns |
| Gaussian Naive Bayes | 62.52% | Weak on this dataset |
| k-Means clustering | 28.58% | Unsupervised baseline |

## Stages

| Stage | Content |
|---|---|
| 1 | Data loading, exploration, train/test split, class distribution |
| 2 | Visualization (4×4 pixel grid per letter) |
| 3 | k-NN with GridSearchCV (k=[2..9], CV=[5,7,10]) |
| 3 | Neural network — 4 architecture variants × 5 epoch counts |
| 3 | Gaussian Naive Bayes |
| 3 | k-Means clustering (26 clusters) |

## Libraries
`pandas`, `numpy`, `matplotlib`, `scikit-learn`, `tensorflow`, `keras`
