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
  drawLine();
  updatePixels();
}

function setPixel(x, y, c) {
  const idx = (y * 512 + x) * 4;
  pixels[idx]     = c;
  pixels[idx + 1] = c;
  pixels[idx + 2] = c;
  pixels[idx + 3] = 255;
}

function drawLine() {
  const dx = x1 - x0;
  const dy = y1 - y0;

  // Handle vertical lines (dx = 0 would cause division by zero)
  if (dx === 0) {
    const startY = Math.min(y0, y1);
    const endY   = Math.max(y0, y1);
    for (let y = startY; y <= endY; y++) {
      setPixel(x0, y, 0);
    }
    return;
  }

  const a = dy / dx;
  const b = y0 - a * x0;

  for (let x = Math.min(x0, x1); x <= Math.max(x0, x1); x++) {
    setPixel(x, Math.round(a * x + b), 0);
  }
}
