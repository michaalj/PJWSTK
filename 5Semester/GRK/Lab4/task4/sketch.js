// Demonstrates that transformation order matters.
// Image A: Translation * Rotation * Scale applied to each dragged point.
// Image B: Scale * Translation * Rotation applied to the same point.
// Hold SPACE to toggle between images.

let imgA, imgB;

const translationMatrix = makeTranslation(50, 50);
const scaleMatrix       = makeScale(1.5, 1.5);
const rotationMatrix    = makeRotation(Math.PI / 6);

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
    text('Image A — T * R * S (release SPACE)', 10, 20);
  } else {
    image(imgB, 0, 0);
    fill(0); noStroke();
    text('Image B — S * T * R (hold SPACE)', 10, 20);
  }
}

// ── Matrix helpers ──────────────────────────────────────────────────────────

function makeVector(x, y) { return [x, y, 1]; }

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

function multiplyMatrices(A, B) {
  const result = [[0, 0, 0], [0, 0, 0], [0, 0, 0]];
  for (let i = 0; i < 3; i++) {
    for (let j = 0; j < 3; j++) {
      for (let k = 0; k < 3; k++) {
        result[i][j] += A[i][k] * B[k][j];
      }
    }
  }
  return result;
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
  const v = makeVector(mouseX, mouseY);

  // Order A: Translation → Rotation → Scale  (T * R * S)
  const matrixA = multiplyMatrices(multiplyMatrices(translationMatrix, rotationMatrix), scaleMatrix);
  const vecA    = multiplyMatrixVector(matrixA, v);
  drawVector(imgA, v);    // original point on Image A
  drawVector(imgA, vecA); // transformed point also on Image A

  // Order B: Scale → Translation → Rotation  (S * T * R)
  const matrixB = multiplyMatrices(multiplyMatrices(scaleMatrix, translationMatrix), rotationMatrix);
  const vecB    = multiplyMatrixVector(matrixB, v);
  drawVector(imgB, vecB);
}
