# Lab 2 — Coin Detection and Tray Analysis

Detects Polish coins (5 zł and 5 gr) in images using the Hough Circle Transform, classifies them by size, locates an orange tray, and calculates total monetary value on and off the tray.

## Tasks

| Task | Description |
|------|-------------|
| Task 1–2 | Detect all coins using Hough circles; classify by radius into 5 zł / 5 gr |
| Task 3 | Detect the orange tray using HSV masking and find its bounding rectangle |
| Task 4 | Determine which coins are inside/outside the tray; compute monetary totals |

## How It Works

- **Coin detection**: Gaussian blur → `cv2.HoughCircles` with interactive trackbars for blur amount, detection threshold, and minimum radius.
- **Coin classification**: Radius threshold = midpoint between min and max detected radius.
- **Tray detection**: HSV range `[5–20]` hue for orange → morphological open/close → largest contour → minimum area rectangle.
- **Coin-in-tray test**: `cv2.pointPolygonTest` against the tray contour.

## Interactive Controls

| Trackbar | Effect |
|----------|--------|
| `Blur` | Gaussian blur kernel size (must be odd) |
| `Threshold` | Hough accumulator threshold (param2) |
| `Radius` | Minimum detected circle radius |

Press `q` or `Esc` to quit; any other key advances to the next image.

## Dependencies

```
opencv-python
numpy
```

Install with:
```bash
pip install opencv-python numpy
```

## Folder Structure

```
Lab2/
├── src/                        # Source scripts
│   └── coin_detection.py
├── data/                       # Input tray images (tray1.jpg … tray8.jpg)
├── exercises/                  # Lecturer reference exercises (cw4.py, cw5.py)
│   ├── cw4.py                  # HSV, morphology, contour, Hough circles demo
│   └── cw5.py                  # Extension with line detection and rotation
├── masks/                      # Pre-generated mask images
├── output/                     # Output files (gitignored)
└── original/                   # Original Polish-language scripts (preserved)
```

## Usage

```bash
cd src
python coin_detection.py
```
