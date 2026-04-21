// Bresenham's line algorithm — generalised for all 8 octants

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
  drawLine(x0, y0, x1, y1);
  updatePixels();
}

function setPixel(x, y, c) {
  const idx = (y * width + x) * 4;
  pixels[idx]     = c;
  pixels[idx + 1] = c;
  pixels[idx + 2] = c;
  pixels[idx + 3] = 255;
}

function drawLine(px0, py0, px1, py1) {
  let dx = Math.abs(px1 - px0);
  let dy = Math.abs(py1 - py0);

  let sx = px0 < px1 ? 1 : -1;
  let sy = py0 < py1 ? 1 : -1;

  let swapped = false;

  // When dy > dx, swap axes so the major axis is always x
  if (dy > dx) {
    [px0, py0] = [py0, px0];
    [px1, py1] = [py1, px1];
    [dx, dy]   = [dy, dx];
    [sx, sy]   = [sy, sx]; // Fix: step directions must follow the swapped axes
    swapped    = true;
  }

  let err = dx / 2;
  let x   = px0;
  let y   = py0;

  while (x !== px1) {
    swapped ? setPixel(y, x, 0) : setPixel(x, y, 0);

    err -= dy;
    if (err < 0) {
      y   += sy;
      err += dx;
    }
    x += sx;
  }
}
