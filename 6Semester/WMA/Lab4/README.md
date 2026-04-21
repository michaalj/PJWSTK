# Lab 4 — CNN-Based Face Recognition

Trains convolutional neural networks on extracted video frames to perform real-time face recognition via webcam and video files. Includes both multi-class and binary classification approaches.

## Scripts

| Script | Description |
|--------|-------------|
| `src/extract_frames.py` | Extracts frames from `.mov` video files and organizes them by person |
| `src/face_recognition_multiclass.py` | 5-class CNN classifier (fede, mbappe, vini, belli_j, inne) |
| `src/face_recognition_binary.py` | Binary CNN classifier — detects one specific person (vini) vs. all others |

---

### Workflow

1. **Frame extraction** (`extract_frames.py`): reads `.mov` files from `data/videos/`, saves JPEG frames to `data/frames/<person_name>/`.
2. **Training**: loads frames, resizes to 64×64, normalizes to `[0, 1]`, splits 80/20 train/val.
3. **Inference**: Haar Cascade face detector locates faces in webcam/video frames; the CNN classifies each detected region.

### Model Architecture

**Multi-class** (5 classes, softmax):
```
Conv2D(32) → MaxPool → Conv2D(64) → MaxPool → Conv2D(128) → MaxPool → Flatten → Dense(128) → Dense(5)
```

**Binary** (1 class, sigmoid):
```
Conv2D(32) → MaxPool → Conv2D(64) → MaxPool → Flatten → Dense(64) → Dense(1)
```

Both trained with `Adam(lr=0.001)`, batch size 32.

## Dependencies

```
opencv-python
numpy
tensorflow
scikit-learn
matplotlib
```

Install with:
```bash
pip install opencv-python numpy tensorflow scikit-learn matplotlib
```

## Folder Structure

```
Lab4/
├── src/
│   ├── extract_frames.py
│   ├── face_recognition_multiclass.py
│   └── face_recognition_binary.py
├── data/
│   ├── videos/                 # Source .mp4 and .mov files
│   └── frames/                 # Extracted frames organized by person
│       ├── fede/
│       ├── mbappe/
│       ├── vini/
│       └── belli_j/
└── original/                   # Original Polish-language scripts (preserved)
```

## Usage

```bash
# Step 1 — extract frames from .mov videos
cd src
python extract_frames.py

# Step 2 — train and run multi-class recognition
python face_recognition_multiclass.py

# Step 2 (alt) — train and run binary recognition (vini vs others)
python face_recognition_binary.py
```

Press `q` to quit any preview window, `s` to save a screenshot.
