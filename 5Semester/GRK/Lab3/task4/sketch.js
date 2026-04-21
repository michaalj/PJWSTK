// Left-click drag to draw lines; right-click to flood-fill from the clicked point

function setup() {
  createCanvas(512, 512);
  background(255);
}

let lastX = -1;
let lastY = -1;

function mouseDragged() {
  if (mouseButton !== LEFT) return;
  if (lastX > 0) {
    line(lastX, lastY, mouseX, mouseY);
  }
  lastX = mouseX;
  lastY = mouseY;
}

function mouseReleased() {
  lastX = lastY = -1;
  if (mouseButton === RIGHT) {
    loadPixels();
    floodFill(mouseX, mouseY);
    updatePixels();
  }
}

function setPixel(x, y, c) {
  const idx = (y * width + x) * 4;
  pixels[idx]     = c;
  pixels[idx + 1] = c;
  pixels[idx + 2] = c;
  pixels[idx + 3] = 255;
}

function getPixel(x, y) {
  return pixels[(y * width + x) * 4];
}

function floodFill(startX, startY) {
  const targetColor = 255;
  const fillColor   = 157;

  const stack = [[startX, startY]];

  while (stack.length > 0) {
    const [px, py] = stack.pop();

    if (px < 0 || px >= width || py < 0 || py >= height) continue;
    if (getPixel(px, py) !== targetColor) continue;

    setPixel(px, py, fillColor);

    stack.push([px,     py - 1]);
    stack.push([px,     py + 1]);
    stack.push([px - 1, py    ]);
    stack.push([px + 1, py    ]);
  }
}
