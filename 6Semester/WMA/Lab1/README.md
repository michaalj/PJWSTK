# Lab 1 — Color-Based Object Detection and Tracking

Introduction to real-time object tracking using HSV color space masking and morphological operations in OpenCV.

## Tasks

| Script | Description |
|--------|-------------|
| `src/detect_ball_image.py` | Detects a red ball in a static image and marks its centroid |
| `src/track_ball_video.py` | Tracks a red ball across all frames of a video |
| `src/track_object_video.py` | Tracks a yellow/orange object in a custom video |

## How It Works

1. Convert each frame from BGR to HSV color space.
2. Define upper and lower HSV bounds for the target color.
3. Create a binary mask with `cv2.inRange`.
4. Remove noise with morphological opening and closing.
5. Find contours, select the largest, compute its centroid via image moments.
6. Draw a cross marker and label at the centroid position.

Red uses two HSV ranges (`[0–10]` and `[160–180]`) to cover the full hue wrap-around.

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
Lab1/
├── src/                        # Source scripts
│   ├── detect_ball_image.py
│   ├── track_ball_video.py
│   └── track_object_video.py
├── assets/                     # Input files
│   ├── ball.png
│   ├── movingball.mp4
│   └── IMG_6769.mp4
├── output/                     # Generated output videos (gitignored)
│   ├── output_movingball.avi
│   └── output_custom.avi
└── original/                   # Original Polish-language scripts (preserved)
```

## Usage

```bash
cd src
python detect_ball_image.py
python track_ball_video.py
python track_object_video.py
```

Press `q` to quit any preview window.
