// Two images side-by-side (toggled with spacebar).
// Drag the mouse to plot points on Image A.

let imgA, imgB;

function setup() {
  createCanvas(512, 512);
  background(255);

  imgA = createImage(512, 512);
  imgB = createImage(512, 512);

  imgA.loadPixels();
  imgB.loadPixels();

  // Fill imgA with a light greenish tint, imgB with a light bluish tint
  for (let i = 0; i < 512 * 512 * 4; i += 4) {
    imgA.pixels[i]     = 240;
    imgA.pixels[i + 1] = 250;
    imgA.pixels[i + 2] = 240;
    imgA.pixels[i + 3] = 255;

    imgB.pixels[i]     = 240;
    imgB.pixels[i + 1] = 240;
    imgB.pixels[i + 2] = 250;
    imgB.pixels[i + 3] = 255;
  }

  imgA.updatePixels();
  imgB.updatePixels();
}

function draw() {
  if (!keyIsDown(32)) {
    image(imgA, 0, 0);
    fill(0); noStroke();
    text('Image A (release SPACE)', 10, 20);
  } else {
    image(imgB, 0, 0);
    fill(0); noStroke();
    text('Image B (hold SPACE)', 10, 20);
  }
}

function makeVector(x, y) {
  return [x, y, 1];
}

function drawVector(img, vector) {
  img.set(vector[0], vector[1], color(0));
  img.updatePixels();
}

function mouseDragged() {
  const vec = makeVector(mouseX, mouseY);
  drawVector(imgA, vec);
}
