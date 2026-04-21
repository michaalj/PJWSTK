# Lab 5 — Custom Object Detection with YOLOv5

Training and evaluating YOLOv5 models on a custom dataset collected from scratch.
Six experiments compare three model sizes (s / m / l) × two initialisation strategies (pretrained COCO weights vs. random initialisation).

---

## Custom Dataset

**Source:** Photos taken with an iPhone, annotated and exported via Roboflow.

| Split | Images | Labels |
|-------|--------|--------|
| Train | 65 | 65 |
| Val | 16 | 16 |
| **Total** | **81** | **81** |

**Classes (4):**

| ID | Class | Polish |
|----|-------|--------|
| 0 | Tree | Drzewo |
| 1 | Scooter | Hulajnoga |
| 2 | Car | Samochod |
| 3 | Traffic Sign | Znak_drogowy |

Dataset configuration: [`my_dataset/data.yaml`](my_dataset/data.yaml)

---

## Experiments

All runs: **50 epochs**, image size **640×640**, batch size **16**.

### Results

| Run | Model | Init | mAP@0.5 | mAP@0.5:0.95 |
|-----|-------|------|---------|---------------|
| yolov5m_pretrained | YOLOv5m | COCO pretrained | **0.8069** | **0.5618** |
| yolov5l_pretrained | YOLOv5l | COCO pretrained | 0.7797 | 0.5229 |
| yolov5s_pretrained3 | YOLOv5s | COCO pretrained | 0.7406 | 0.4658 |
| yolov5s_random | YOLOv5s | Random | 0.0183 | 0.0056 |
| yolov5m_random | YOLOv5m | Random | 0.0112 | 0.0017 |
| yolov5l_random | YOLOv5l | Random | 0.0059 | 0.0013 |

### Key Takeaway

With only 81 training images, **transfer learning is essential** — pretrained models reach mAP@0.5 of 0.74–0.81 while randomly initialised models completely fail (mAP < 0.02). The medium model (YOLOv5m pretrained) achieves the best balance of accuracy and size.

Training curves, confusion matrices, P/R/F1 curves, and sample batch visualisations for all six runs are stored in [`training_results/`](training_results/).

---

## Training Notebook

[`WMA.ipynb`](WMA.ipynb) — full training pipeline:
1. YOLOv5 setup
2. Six parallel training runs
3. Inference on video [`assets/IMG_9087.MP4`](assets/IMG_9087.MP4)

---

## Repository Structure

```
Lab5/
├── WMA.ipynb                     # Training & inference notebook
├── my_dataset/                   # Custom dataset (81 images, 4 classes)
│   ├── train/images/             # 65 training images
│   ├── train/labels/             # 65 YOLO-format annotation files
│   ├── valid/images/             # 16 validation images
│   ├── valid/labels/             # 16 YOLO-format annotation files
│   └── data.yaml                 # Dataset config (paths + class names)
├── assets/
│   └── IMG_9087.MP4              # Inference demo video
├── training_results/             # Metrics and plots (no weights)
│   ├── yolov5s_pretrained3/      # results.csv, curves, confusion matrix
│   ├── yolov5s_random/
│   ├── yolov5m_pretrained/
│   ├── yolov5m_random/
│   ├── yolov5l_pretrained/
│   └── yolov5l_random/
├── train.py                      # YOLOv5 training script
├── detect.py                     # YOLOv5 inference script
├── val.py                        # YOLOv5 validation script
├── models/                       # Model architecture configs
├── utils/                        # Utility modules
└── requirements.txt              # Python dependencies
```

---

## Quick Start

```bash
# Install dependencies
pip install -r requirements.txt

# Train on the custom dataset (small model, pretrained)
python train.py \
  --data my_dataset/data.yaml \
  --weights yolov5s.pt \
  --name my_run \
  --img 640 \
  --batch 16 \
  --epochs 50

# Run inference on the demo video
python detect.py \
  --weights runs/train/my_run/weights/best.pt \
  --source assets/IMG_9087.MP4 \
  --conf-thres 0.25

# Validate a trained model
python val.py \
  --weights runs/train/my_run/weights/best.pt \
  --data my_dataset/data.yaml
```

> Pretrained base weights (`yolov5s.pt`, `yolov5m.pt`, `yolov5l.pt`) are not committed
> (too large). Download them automatically by passing `--weights yolov5s.pt` — YOLOv5
> will fetch them from the Ultralytics release page on first run.

---

## Dependencies

```
torch>=1.8.0
torchvision>=0.9.0
opencv-python>=4.1.1
numpy>=1.23.5
PyYAML
matplotlib
tqdm
```

---

## License

YOLOv5 framework: [AGPL-3.0](https://github.com/ultralytics/yolov5/blob/master/LICENSE).
Custom dataset and training work: course lab assignment, PJWSTK 6th semester.
