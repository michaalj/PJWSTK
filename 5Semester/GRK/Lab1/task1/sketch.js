function setup() {
  createCanvas(800, 600);
  noLoop();
}

function draw() {
  background(100);
  for (let y = 0; y < height; y++) {
    for (let x = 0; x < width; x++) {
      set(x, y, color(255, 0, 255));
    }
  }
  updatePixels();
}
