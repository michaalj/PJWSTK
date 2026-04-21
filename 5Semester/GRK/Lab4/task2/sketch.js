// Defines and logs all basic 2D homogeneous transformation matrices.
// Open the browser console (F12) to see the output, or read the page below.

function makeVector(x, y) {
  return [x, y, 1];
}

function makeIdentity() {
  return [
    [1, 0, 0],
    [0, 1, 0],
    [0, 0, 1],
  ];
}

function makeTranslation(tx, ty) {
  return [
    [1, 0, tx],
    [0, 1, ty],
    [0, 0, 1],
  ];
}

function makeScale(sx, sy) {
  return [
    [sx, 0,  0],
    [0,  sy, 0],
    [0,  0,  1],
  ];
}

function makeRotation(angle) {
  return [
    [Math.cos(angle), -Math.sin(angle), 0],
    [Math.sin(angle),  Math.cos(angle), 0],
    [0,                0,               1],
  ];
}

function makeShear(shx, shy) {
  return [
    [1,   shx, 0],
    [shy, 1,   0],
    [0,   0,   1],
  ];
}

function matrixToString(name, m) {
  const fmt = n => n.toFixed(4).padStart(10);
  return `${name}:\n` + m.map(row => row.map(fmt).join('')).join('\n');
}

function setup() {
  createCanvas(512, 512);
  background(30);
  noLoop();

  const vec = makeVector(7, 8);
  const identity    = makeIdentity();
  const translation = makeTranslation(70, 80);
  const scale       = makeScale(7, 8);
  const rotation    = makeRotation(70 * Math.PI / 180);
  const shear       = makeShear(7, 1.5);

  // Console output
  console.log('Vector:', vec);
  console.log(matrixToString('Identity', identity));
  console.log(matrixToString('Translation(70,80)', translation));
  console.log(matrixToString('Scale(7,8)', scale));
  console.log(matrixToString('Rotation(70°)', rotation));
  console.log(matrixToString('Shear(7,1.5)', shear));

  // On-canvas display
  fill(200);
  textSize(13);
  textFont('monospace');
  const lines = [
    'Vector(7, 8):    [7, 8, 1]',
    '',
    matrixToString('Identity', identity),
    '',
    matrixToString('Translation(70,80)', translation),
    '',
    matrixToString('Scale(7,8)', scale),
    '',
    matrixToString('Rotation(70°)', rotation),
    '',
    matrixToString('Shear(7,1.5)', shear),
  ];
  lines.flatMap(l => l.split('\n')).forEach((line, i) => text(line, 10, 20 + i * 16));
}
