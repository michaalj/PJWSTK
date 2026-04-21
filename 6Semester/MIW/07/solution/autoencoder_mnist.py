"""
Assignment 7: Autoencoder for Unsupervised Learning on MNIST

Pipeline:
1. Train convolutional autoencoder on MNIST (ignoring labels)
2. Strip decoder layers to get the encoder only
3. Encode training images → latent codes
4. Apply KNN to find cluster labels for the codes
5. Compare KNN-assigned clusters with true digit labels
"""

import numpy as np
import matplotlib.pyplot as plt
from sklearn.neighbors import KNeighborsClassifier
from sklearn.metrics import accuracy_score, confusion_matrix, classification_report
from sklearn.preprocessing import LabelEncoder
from scipy.stats import mode

import tensorflow as tf
from tensorflow import keras
from keras import layers, models
from keras.datasets import mnist


# ─── 1. Build Autoencoder ────────────────────────────────────────────────────

def create_autoencoder(input_shape):
    model = models.Sequential([
        # Encoder
        layers.Conv2D(16, (3, 3), padding='same', activation='relu', input_shape=input_shape),
        layers.MaxPooling2D((2, 2)),
        layers.Conv2D(8, (3, 3), padding='same', activation='relu'),
        layers.MaxPooling2D((2, 2)),
        layers.Conv2D(4, (3, 3), padding='same', activation='relu'),
        # Decoder
        layers.UpSampling2D((2, 2)),
        layers.Conv2DTranspose(8, (3, 3), padding='same', activation='relu'),
        layers.UpSampling2D((2, 2)),
        layers.Conv2DTranspose(16, (3, 3), padding='same', activation='relu'),
        layers.Conv2DTranspose(1, (3, 3), padding='same', activation='sigmoid'),
    ])
    model.compile(optimizer='adam', loss='binary_crossentropy')
    return model


# ─── 2. Load and Preprocess MNIST ────────────────────────────────────────────

(train_images, train_labels), (test_images, test_labels) = mnist.load_data()

train_images = train_images.reshape((60000, 28, 28, 1)).astype('float32') / 255
test_images = test_images.reshape((10000, 28, 28, 1)).astype('float32') / 255

print(f"Training images: {train_images.shape}")
print(f"Test images:     {test_images.shape}")


# ─── 3. Train Autoencoder ────────────────────────────────────────────────────

autoencoder = create_autoencoder(input_shape=(28, 28, 1))
autoencoder.summary()

autoencoder.fit(train_images, train_images, epochs=5, batch_size=64, validation_split=0.1)
autoencoder.save_weights('autoencoder_weights.h5')


# ─── 4. Reconstruct Sample Images ────────────────────────────────────────────

reconstructed = autoencoder.predict(test_images[:10])

fig, axes = plt.subplots(2, 10, figsize=(20, 4))
for i in range(10):
    axes[0, i].imshow(test_images[i].reshape(28, 28), cmap='gray')
    axes[0, i].set_title(f'Original\n{test_labels[i]}')
    axes[0, i].axis('off')
    axes[1, i].imshow(reconstructed[i].reshape(28, 28), cmap='gray')
    axes[1, i].set_title('Reconstructed')
    axes[1, i].axis('off')
plt.suptitle('Autoencoder Reconstruction Quality')
plt.tight_layout()
plt.show()


# ─── 5. Extract Encoder ──────────────────────────────────────────────────────

# Keep only the encoder portion (first 5 layers = 3 Conv + 2 MaxPool)
encoder = models.Sequential(autoencoder.layers[:5])
encoder.summary()


# ─── 6. Generate Latent Codes ────────────────────────────────────────────────

SAMPLE_SIZE = 5000
train_codes = encoder.predict(train_images[:SAMPLE_SIZE])
test_codes = encoder.predict(test_images)

# Flatten spatial dims into feature vector
a, b, c, d = train_codes.shape
train_codes_flat = train_codes.reshape(a, b * c * d)
test_codes_flat = test_codes.reshape(test_codes.shape[0], b * c * d)

print(f"Encoder output shape (per sample): {train_codes.shape[1:]}")
print(f"Flattened code dimension: {train_codes_flat.shape[1]}")


# ─── 7. KNN Classifier on Latent Codes ───────────────────────────────────────

# Train KNN using true labels on training encodings
knn = KNeighborsClassifier(n_neighbors=5, n_jobs=-1)
knn.fit(train_codes_flat, train_labels[:SAMPLE_SIZE])

# Predict digit classes for test set
knn_preds = knn.predict(test_codes_flat)

accuracy = accuracy_score(test_labels, knn_preds)
print(f"\nKNN on encoder codes — Test Accuracy: {accuracy:.4f}")
print("\nClassification Report:")
print(classification_report(test_labels, knn_preds))


# ─── 8. Confusion Matrix ─────────────────────────────────────────────────────

cm = confusion_matrix(test_labels, knn_preds)

fig, ax = plt.subplots(figsize=(9, 7))
im = ax.imshow(cm, interpolation='nearest', cmap='Blues')
plt.colorbar(im, ax=ax)
ax.set_xticks(range(10))
ax.set_yticks(range(10))
ax.set_xlabel('Predicted Label')
ax.set_ylabel('True Label')
ax.set_title('Confusion Matrix — KNN on Encoder Codes')
for i in range(10):
    for j in range(10):
        ax.text(j, i, str(cm[i, j]), ha='center', va='center',
                color='white' if cm[i, j] > cm.max() / 2 else 'black')
plt.tight_layout()
plt.show()


# ─── 9. Unsupervised Clustering Analysis ─────────────────────────────────────
# Analyse how well the encoder separates digit classes without using labels.
# For each cluster (assigned by knn on unlabeled codes), find the majority true label.

print("\nUnsupervised cluster purity analysis:")
print("(How consistently each predicted class maps to one true digit)")
for digit in range(10):
    mask = knn_preds == digit
    if mask.sum() == 0:
        continue
    true_in_cluster = test_labels[mask]
    majority = mode(true_in_cluster, keepdims=True).mode[0]
    purity = (true_in_cluster == majority).mean()
    print(f"  Cluster {digit}: majority digit = {majority}, purity = {purity:.2%} ({mask.sum()} samples)")
