# Lab 3 — Drawing Algorithms

## Topic

Implementation of fundamental rasterisation algorithms from scratch using p5.js pixel manipulation. All lines are drawn by writing individual pixel values — no p5.js `line()` primitive is used (except in Task 4 for the user-drawn canvas before the fill).

## Tasks

### Task 1 — Basic Line Drawing (slope-intercept)
Draws a straight line between two mouse-selected points using the explicit equation `y = ax + b`.

**Bug fixed:** the original code would divide by zero for vertical lines (`dx = 0`). Added a guard that draws vertical lines separately using a simple `y` loop.

**How to use:** press and drag the mouse to set start/end points; release to draw.

### Task 2 — Line Gradient Visualisation (Variant 2)
Colours every pixel on the canvas according to its signed perpendicular distance from a user-drawn line, scaled by `2 * dx`:
- Pixels to the left of the line → **red**
- Pixels to the right → **green**
- On the line → black

**How to use:** same as Task 1.

### Task 2 (Variant 1) — Line Gradient Visualisation
Same concept as Variant 2 but uses the raw (unscaled) signed distance value, producing a narrower gradient band.

### Task 3 — Midpoint Line Algorithm (First Octant)
Integer-only Bresenham-style midpoint algorithm restricted to the first octant (`dx ≥ 0`, `dy ≥ 0`, `dy ≤ dx`). Uses only addition — no floating-point arithmetic.

Preview dots are shown during drag only when the line is within the first octant.

### Task 4 — Flood Fill
Interactive paint tool:
- **Left-click drag** — draw lines on the canvas
- **Right-click** — flood-fill the region clicked, replacing all connected white pixels with grey

Uses an iterative stack-based flood fill (avoids call-stack overflow compared to a recursive approach).

### Task 5 — Generalised Bresenham's Algorithm (All Octants)
Handles lines in all 8 directions by detecting the dominant axis and swapping coordinates when `dy > dx`.

**Bug fixed:** the original code computed `sx`/`sy` step directions before swapping the axes, leaving them pointing in the wrong direction after the swap. Added `[sx, sy] = [sy, sx]` immediately after the axis swap so both step directions stay consistent.

## Technologies
- [p5.js](https://p5js.org/) 1.9.x (loaded via CDN)

## Running

Open each task's `index.html` in a browser (local server recommended).

```
Lab3/
├── task1/          # Slope-intercept line
├── task2/          # Gradient visualisation — Variant 2
├── task2_variant1/ # Gradient visualisation — Variant 1
├── task3/          # Midpoint algorithm (first octant)
├── task4/          # Flood fill
└── task5/          # Bresenham — all octants
```
