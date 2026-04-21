function setup() {
  createCanvas(800, 600);
  noLoop();
}

function draw() {
  background(100);
  for (let y = 0; y < height; y++) {
    for (let x = 0; x < width; x++) {
      // Compute brightness as a fraction of canvas width, mapped to [0, 255]
      const colorValue = (x / (width - 1)) * 255;
      set(x, y, color(colorValue));
    }
  }
  updatePixels();
}
