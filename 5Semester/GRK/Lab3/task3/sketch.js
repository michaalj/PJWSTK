// Midpoint (Bresenham) line algorithm — first octant only (dx ≥ 0, dy ≥ 0, dy ≤ dx)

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

  const dx = x1 - x0;
  const dy = y1 - y0;
  if (dx >= 0 && dy >= 0 && dy <= dx) {
    background(255);
    noStroke();
    fill('red');
    ellipse(x0, y0, 6);
    fill('green');
    ellipse(x1, y1, 6);
  }
}

function mouseReleased() {
  background(255);
  loadPixels();
  drawLine();
  updatePixels();
}

function setPixel(x, y, c) {
  const idx = Math.round((y * width + x) * 4);
  pixels[idx]     = c;
  pixels[idx + 1] = c;
  pixels[idx + 2] = c;
  pixels[idx + 3] = 255;
}

function drawLine() {
  const dx = x1 - x0;
  const dy = y1 - y0;

  if (!(dx >= 0 && dy >= 0 && dy <= dx)) return;

  const deq  = 2 * dy;
  let d       = deq - dx;
  const dinc  = d - dx;
  let y       = y0;

  for (let x = x0; x < x1; x++) {
    setPixel(x, y, 0);
    if (d < 0) {
      d += deq;
    } else {
      d += dinc;
      y++;
    }
  }
}
