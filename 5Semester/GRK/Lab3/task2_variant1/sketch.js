// Variant 1 — raw perpendicular distance from the line

function setup() {
  createCanvas(512, 512);
  background(255);
}

let x0 = -1, y0 = -1;
let x1 = -1, y1 = -1;

function mousePressed() {
  x0 = mouseX;
  y0 = mouseY;
}

function mouseDragged() {
  x1 = mouseX;
  y1 = mouseY;
  background(255);
  noStroke();
  fill('red');
  ellipse(x0, y0, 6);
  fill('green');
  ellipse(x1, y1, 6);
}

function mouseReleased() {
  background(255);
  loadPixels();
  drawGradient();
  updatePixels();
}

function setPixel(x, y, c) {
  const idx = (y * width + x) * 4;
  pixels[idx]     = constrain(-c, 0, 255);
  pixels[idx + 1] = constrain(c,  0, 255);
  pixels[idx + 2] = 0;
  pixels[idx + 3] = 255;
}

function drawGradient() {
  const dx = x1 - x0;
  const dy = y1 - y0;

  for (let x = 0; x < width; x++) {
    for (let y = 0; y < height; y++) {
      // Signed distance from the line (not normalised)
      const Dxy = (dy / dx) * (x - x0) - (y - y0);
      setPixel(x, y, Dxy);
    }
  }
}
