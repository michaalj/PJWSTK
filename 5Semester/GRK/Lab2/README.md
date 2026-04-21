# Lab 2 — Colors and Histogram

## Topic

Image processing using the HSV color model and pixel histograms. The source image used across all tasks is the classic **astronaut** photo from the scikit-image dataset, loaded directly from GitHub.

## Tasks

### Task 1 — RGB Channel Decomposition
Splits a 256×256 image into its three color channels:
- **Red channel** — red values only, green and blue set to 0
- **Green channel** — green values only
- **Blue channel** — blue values only
- **Reconstructed image** — channels combined with additive `ADD` blending

Displayed in a 2×2 grid: `R | G / B | reconstructed`.

### Task 2 — HSV Value Channel
Converts each pixel from RGB to HSV and extracts the **V (Value)** component:

```
V = max(R, G, B)
```

Displayed: Value channel (left) | original image (right) in the lower half of a 512×512 canvas.

### Task 3 — HSV Saturation and Value
Extracts both the **S (Saturation)** and **V (Value)** channels from HSV:

```
V = Cmax
S = (Cmax − Cmin) / Cmax   (0 when Cmax = 0)
```

Displayed: Saturation (top-right) | Value (bottom-left) | original (bottom-right).

### Task 4 — Full HSV Decomposition (H, S, V)
Computes all three HSV components and visualises each as a greyscale image.  
The Hue formula:

```
H = 0                           if C = 0
H = ((G − B) / C) mod 6        if V = R
H = ((B − R) / C) + 2          if V = G
H = ((R − G) / C) + 4          if V = B
H /= 6  (normalise to [0, 1])
```

Displayed in a 2×2 grid: `H | S / V | original`.

### Task 5 — Grayscale Histogram
Converts the image to greyscale, then counts pixel occurrences for each brightness value (0–255).  
Draws the histogram as vertical lines scaled to fill the canvas height.

**Bug fixed:** the original code multiplied bar height by 10 (`* height * 10`), causing bars to overflow the 256 px canvas. Removed the factor to keep all bars within bounds.

## Technologies
- [p5.js](https://p5js.org/) 1.9.x (loaded via CDN)

## Running

Open each task's `index.html` in a browser. The astronaut image is fetched from GitHub — an internet connection is required.

```
Lab2/
├── task1/   # RGB channel decomposition
├── task2/   # HSV Value channel
├── task3/   # HSV Saturation + Value
├── task4/   # Full HSV decomposition
└── task5/   # Grayscale histogram
```
