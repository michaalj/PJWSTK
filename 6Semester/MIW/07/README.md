# Assignment 7 — Autoencoder for Unsupervised Learning (MNIST)

## Topic
Unsupervised digit recognition using a convolutional autoencoder as a feature extractor, followed by KNN classification on the learned latent codes.

## Pipeline
1. Train a convolutional autoencoder on MNIST (60,000 images, labels ignored)
2. Strip decoder layers → keep encoder only
3. Encode all images into compact latent vectors
4. Train KNN classifier on a subset of encoded training data (with labels for evaluation)
5. Evaluate KNN predictions on the test set
6. Analyse cluster purity — how cleanly the encoder separates digit classes

## Autoencoder Architecture
```
Encoder:  Conv2D(16) → MaxPool → Conv2D(8) → MaxPool → Conv2D(4)
Decoder:  UpSample → ConvTranspose(8) → UpSample → ConvTranspose(16) → ConvTranspose(1, sigmoid)
```

## Files
```
07/
├── assignment.txt
└── solution/
    └── autoencoder_mnist.py    # Complete autoencoder + KNN pipeline
```

## Requirements
```
tensorflow / keras
scikit-learn
numpy
matplotlib
scipy
```

## How to Run
```bash
cd solution/
python autoencoder_mnist.py
```
MNIST data is downloaded automatically on first run.

## Key Results
- The encoder learns a meaningful latent space where digits cluster visibly
- KNN on latent codes achieves strong classification accuracy without explicit feature engineering
- Cluster purity analysis reveals which digits are most (and least) separable in latent space
