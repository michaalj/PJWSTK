# Lab 1 — Introduction to Computer Graphics

## Topic

Pixel-level drawing using the [p5.js](https://p5js.org/) framework. Each task manipulates individual pixels directly via `set()` to produce images without using any built-in shape primitives.

## Tasks

### Task 1 — Solid Color Fill
Fills the entire 800×600 canvas with magenta `(255, 0, 255)` using nested loops over every pixel.

### Task 2 — Horizontal Gradient
Creates a horizontal grayscale gradient from black (left edge) to white (right edge).  
Formula: `brightness = (x / (width − 1)) × 255`

### Task 3 — Radial Gradient
Combines two gradients:
- **Red ↔ Green** — radial, based on Euclidean distance from the canvas centre (red at centre, green at edges)
- **Blue** — diagonal, based on the sum of `x + y` coordinates

### Task 4 — Scene Drawing (pixel-only)
Draws a complete landscape using only pixel operations:
- Light-blue sky
- Dark-green grass
- 1 000 randomly coloured flowers scattered on the grass
- Brown house facade
- Tomato-red triangular roof

### Task 5 — Sierpiński Triangle (Chaos Game)
Generates a Sierpiński Triangle fractal using the **chaos game** algorithm:
1. Place three fixed vertices.
2. Start at vertex 1.
3. Repeat 30 000 times: randomly pick one of the three vertices and jump halfway toward it.
4. Mark each landing point white.

## Technologies
- [p5.js](https://p5js.org/) 1.9.x (loaded via CDN)

## Running

Open any task's `index.html` in a browser (use a local server such as VS Code **Live Server** or `npx serve`).

```
Lab1/
├── task1/   # Solid color fill
├── task2/   # Horizontal gradient
├── task3/   # Radial gradient
├── task4/   # Scene drawing
└── task5/   # Sierpiński Triangle
```
