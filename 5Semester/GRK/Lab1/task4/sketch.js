function setup() {
  createCanvas(800, 600);
  noLoop();
}

function draw() {
  // Sky
  const skyHeightEnd = height / 2 + 175;
  for (let y = 0; y < skyHeightEnd; y++) {
    for (let x = 0; x < width; x++) {
      set(x, y, color(173, 216, 230));
    }
  }

  // Grass
  const grassHeightStart = height / 2 + 175;
  for (let y = grassHeightStart; y < height; y++) {
    for (let x = 0; x < width; x++) {
      set(x, y, color(34, 139, 34));
    }
  }

  // Flowers (randomly scattered on the grass)
  for (let i = 0; i < 1000; i++) {
    const fx = floor(random(0, width));
    const fy = floor(random(grassHeightStart, height));
    set(fx, fy, color(random(255), random(255), random(255)));
  }

  // House facade
  const houseBaseY = grassHeightStart - 200;
  for (let y = houseBaseY; y < grassHeightStart; y++) {
    for (let x = 225; x < 575; x++) {
      set(x, y, color(139, 69, 19));
    }
  }

  // Triangular roof
  const roofBaseY = houseBaseY;
  const roofHeight = 250;
  const roofBaseStartX = 150;
  const roofBaseEndX = 650;
  for (let y = 0; y < roofHeight; y++) {
    for (let x = roofBaseStartX + y; x <= roofBaseEndX - y; x++) {
      set(x, roofBaseY - y, color(255, 99, 71));
    }
  }

  updatePixels();
}
