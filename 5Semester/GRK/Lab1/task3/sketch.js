function setup() {
  createCanvas(800, 600);
  noLoop();
}

function draw() {
  background(100);

  const centerX = width / 2;
  const centerY = height / 2;
  const maxDist = sqrt(centerX * centerX + centerY * centerY);

  for (let y = 0; y < height; y++) {
    for (let x = 0; x < width; x++) {
      // Blue increases diagonally from top-left to bottom-right
      const blue = ((x + y) / (width + height)) * 255;

      // Red is strongest at center, green at edges (based on distance from center)
      const dx = x - centerX;
      const dy = y - centerY;
      const distance = sqrt(dx * dx + dy * dy);
      const red = 255 - (distance / maxDist) * 255;
      const green = (distance / maxDist) * 255;

      set(x, y, color(red, green, blue));
    }
  }
  updatePixels();
}
