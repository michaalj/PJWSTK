# Lab 3 — Interactive Image Cropping and Feature Matching

Two tasks: interactive region cropping from reference images, and SIFT/ORB-based feature matching against a video stream.

## Scripts

| Script | Description |
|--------|-------------|
| `src/crop_images.py` | Interactive tool to crop ROIs from 13 reference images using trackbars |
| `src/feature_matching.py` | Detects and matches features in a video using both SIFT and ORB |

---

### crop_images.py

- Loads each reference image and opens an interactive window with 3 trackbars (`low`, `high`, `ksize`) to define a crop region.
- **`s`** — save crop to `output/cropped/`
- **`n`** — skip to next image
- **`q`** — quit

### feature_matching.py

- Extracts keypoints and descriptors from reference images using SIFT or ORB.
- Processes each video frame: finds the best-matching reference image using Lowe's ratio test (threshold = 0.75).
- If ≥ 4 good matches exist, computes a homography (RANSAC) and projects the reference object boundary onto the frame.
- Saves per-frame images, output video, and a match statistics `.txt` file to `output/results/`.

> **Note**: `ref_key_image_paths` in `feature_matching.py` is intentionally empty — populate it with paths to your reference object images before running.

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
Lab3/
├── src/
│   ├── crop_images.py
│   └── feature_matching.py
├── data/
│   ├── images/                 # 13 reference JPEG images
│   └── video/
│       └── MicrosoftTeams-video.mp4
├── output/
│   ├── cropped/                # Saved crops (gitignored)
│   └── results/                # Feature matching output (gitignored)
└── original/                   # Original Polish-language scripts (preserved)
```

## Usage

```bash
cd src
python crop_images.py        # interactive cropping
python feature_matching.py   # SIFT + ORB matching on video
```
