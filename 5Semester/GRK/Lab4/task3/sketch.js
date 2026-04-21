// Drag the mouse to draw a point on Image A (original) and Image B (transformed).
// Hold SPACE to switch between the two images.
// The active transformation is set by the variable below — uncomment one at a time.

let imgA, imgB;

const identityMatrix    = makeIdentity();
const translationMatrix = makeTranslation(50, 50);
const scaleMatrix       = makeScale(1.5, 1.5);
const rotationMatrix    = makeRotation(Math.PI / 6);
const shearMatrix       = makeShear(0.5, 0.2);

function setup() {
  createCanvas(512, 512);
  background(255);

  imgA = createImage(512, 512);
  imgB = createImage(512, 512);

  imgA.loadPixels();
  imgB.loadPixels();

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
    text('Image A — original (release SPACE)', 10, 20);
  } else {
    image(imgB, 0, 0);
    fill(0); noStroke();
    text('Image B — transformed (hold SPACE)', 10, 20);
  }
}

// ── Transformation matrix helpers ──────────────────────────────────────────

function makeVector(x, y) { return [x, y, 1]; }

function makeIdentity() {
  return [[1, 0, 0], [0, 1, 0], [0, 0, 1]];
}

function makeTranslation(tx, ty) {
  return [[1, 0, tx], [0, 1, ty], [0, 0, 1]];
}

function makeScale(sx, sy) {
  return [[sx, 0, 0], [0, sy, 0], [0, 0, 1]];
}

function makeRotation(angle) {
  return [
    [Math.cos(angle), -Math.sin(angle), 0],
    [Math.sin(angle),  Math.cos(angle), 0],
    [0, 0, 1],
  ];
}

function makeShear(shx, shy) {
  return [[1, shx, 0], [shy, 1, 0], [0, 0, 1]];
}

function multiplyMatrixVector(matrix, vector) {
  return [
    matrix[0][0] * vector[0] + matrix[0][1] * vector[1] + matrix[0][2] * vector[2],
    matrix[1][0] * vector[0] + matrix[1][1] * vector[1] + matrix[1][2] * vector[2],
    matrix[2][0] * vector[0] + matrix[2][1] * vector[1] + matrix[2][2] * vector[2],
  ];
}

function drawVector(img, vector) {
  img.set(vector[0], vector[1], color(0, 0, 0));
  img.updatePixels();
}

function mouseDragged() {
  const vec = makeVector(mouseX, mouseY);
  drawVector(imgA, vec);

  // Switch between transformations by uncommenting one line:
  // const transformedVec = multiplyMatrixVector(identityMatrix,    vec);
  // const transformedVec = multiplyMatrixVector(translationMatrix, vec);
  // const transformedVec = multiplyMatrixVector(scaleMatrix,       vec);
  // const transformedVec = multiplyMatrixVector(rotationMatrix,    vec);
  const transformedVec = multiplyMatrixVector(shearMatrix, vec);

  drawVector(imgB, transformedVec);
}
