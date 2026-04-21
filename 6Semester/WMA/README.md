# WMA — Machine Vision

Laboratory projects from the **WMA** course at PJWSTK (6th semester). The course covers classical and deep-learning computer vision using OpenCV, TensorFlow/Keras, and YOLOv5.

## Labs Overview

| Lab | Topic | Key Techniques |
|-----|-------|----------------|
| [Lab1](Lab1/README.md) | Color-Based Object Detection | HSV masking, morphology, contours, centroid detection |
| [Lab2](Lab2/README.md) | Coin Detection and Tray Analysis | Hough Circle Transform, HSV tray detection, polygon test |
| [Lab3](Lab3/README.md) | Interactive Cropping & Feature Matching | SIFT, ORB, BFMatcher, Lowe's ratio test, homography |
| [Lab4](Lab4/README.md) | CNN Face Recognition | Custom CNN, Haar Cascade, binary & multi-class classification |
| [Lab5](Lab5/LAB_README.md) | YOLOv5 Custom Object Detection | Custom dataset (81 images, 4 classes), transfer learning vs. random init, 6-model comparison |

## Dependencies by Lab

| Dependency | Lab1 | Lab2 | Lab3 | Lab4 | Lab5 |
|-----------|------|------|------|------|------|
| `opencv-python` | ✓ | ✓ | ✓ | ✓ | ✓ |
| `numpy` | ✓ | ✓ | ✓ | ✓ | ✓ |
| `tensorflow` / `keras` | | | | ✓ | |
| `scikit-learn` | | | | ✓ | |
| `matplotlib` | | | | ✓ | ✓ |
| `torch` / `torchvision` | | | | | ✓ |

## Quick Install

**Labs 1–3:**
```bash
pip install opencv-python numpy
```

**Lab 4:**
```bash
pip install opencv-python numpy tensorflow scikit-learn matplotlib
```

**Lab 5:**
```bash
cd Lab5
pip install -r requirements.txt
```

## Folder Structure

```
WMA/
├── Lab1/          # Color detection and tracking
├── Lab2/          # Coin detection and analysis
├── Lab3/          # Cropping tools and feature matching
├── Lab4/          # CNN face recognition
├── Lab5/          # YOLOv5 object detection framework
├── .gitignore
└── README.md
```

## Notes

- Each lab contains a `src/` directory with English-translated source scripts and an `original/` directory preserving the original Polish-language files.
- `Lab2/exercises/` contains reference scripts (`cw4.py`, `cw5.py`) provided by the lecturer demonstrating HSV operations, morphology, Hough transforms, and image transformations.
- Lab5 includes the full [Ultralytics YOLOv5 v7.0.0](https://github.com/ultralytics/yolov5) framework alongside a custom dataset (Drzewo / Hulajnoga / Samochod / Znak_drogowy) and six trained model runs comparing transfer learning with random initialisation. Full results and training notebook are in `Lab5/training_results/` and `Lab5/WMA.ipynb`.
