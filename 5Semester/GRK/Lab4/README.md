# Lab 4 — 2D Affine Transformations

## Topic

2D affine transformations represented as 3×3 homogeneous matrices. All five basic transformations are implemented from scratch and applied to mouse-drawn vectors using matrix-vector multiplication.

## Tasks

### Task 1 — Vector Drawing on Dual Images
Sets up two 512×512 images (Image A — greenish, Image B — bluish).  
Dragging the mouse plots points on Image A.  
Toggle between images with **SPACE**.

### Task 2 — Transformation Matrix Definitions
Defines and displays all five 3×3 homogeneous transformation matrices:

| Matrix | Formula |
|--------|---------|
| Identity | `I` |
| Translation | tx/ty in the right column |
| Scale | sx/sy on the diagonal |
| Rotation | standard 2D rotation by angle θ |
| Shear | off-diagonal shx/shy coefficients |

Results are printed to the browser console **and** rendered on the canvas for quick inspection.

### Task 3 — Interactive Affine Transformation
Extends Task 1: each dragged point is also transformed by a selected matrix and plotted on Image B.  
Image A shows the **original** coordinates; Image B shows the **transformed** coordinates.  
Switch the active transformation by uncommenting the appropriate line in `mouseDragged()`.

Available transformations: Identity, Translation, Scale, Rotation, Shear.

### Task 4 — Composite Transformations (order matters)
Demonstrates that matrix multiplication is **not commutative** by applying two different orderings of the same three transforms to each point:

- **Image A** — `T × R × S` (Translation → Rotation → Scale)
- **Image B** — `S × T × R` (Scale → Translation → Rotation)

The resulting point clouds are visibly different, illustrating why transformation order matters.

**Bug fixed (Tasks 1, 3, 4):** the original code multiplied the pixel loop count by `pixelDensity()` when initialising `createImage` buffers. `createImage` always allocates `width × height × 4` bytes regardless of display density, so the multiplier was removed.

## Technologies
- [p5.js](https://p5js.org/) 1.9.x (loaded via CDN)

## Running

Open each task's `index.html` in a browser (local server recommended).

```
Lab4/
├── task1/   # Vector drawing — dual images
├── task2/   # Transformation matrix definitions
├── task3/   # Interactive single transformation
└── task4/   # Composite transformation comparison
```
