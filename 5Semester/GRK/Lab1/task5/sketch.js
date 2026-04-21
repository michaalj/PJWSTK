// Three vertices of the triangle
const x1 = 400, y1 = 50;
const x2 = 100, y2 = 550;
const x3 = 700, y3 = 550;

function setup() {
  createCanvas(800, 600);
  background(0);

  // Start at the first vertex
  let cx = x1;
  let cy = y1;

  // Chaos game: 30 000 iterations — randomly jump halfway toward a random vertex
  for (let i = 0; i < 30000; i++) {
    const rand = floor(random(3));
    if (rand === 0) {
      cx = (cx + x1) / 2;
      cy = (cy + y1) / 2;
    } else if (rand === 1) {
      cx = (cx + x2) / 2;
      cy = (cy + y2) / 2;
    } else {
      cx = (cx + x3) / 2;
      cy = (cy + y3) / 2;
    }
    set(cx, cy, color(255));
  }
  updatePixels();
}
