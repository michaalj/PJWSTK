let img;

function preload() {
  img = loadImage('https://raw.githubusercontent.com/scikit-image/scikit-image/master/skimage/data/astronaut.png');
}

function setup() {
  createCanvas(256, 256);

  img.resize(256, 256);
  img.filter(GRAY);
  img.loadPixels();

  // Count how many pixels fall in each brightness bucket (0–255)
  const histogram = new Array(256).fill(0);
  for (let i = 0; i < img.pixels.length; i += 4) {
    histogram[img.pixels[i]]++;
  }

  background(255);

  // Find the tallest bar so we can scale all bars to fit the canvas height
  let maxCount = 0;
  for (let i = 0; i < histogram.length; i++) {
    if (histogram[i] > maxCount) maxCount = histogram[i];
  }

  stroke(0);
  for (let x = 0; x < 256; x++) {
    const barHeight = (histogram[x] / maxCount) * height;
    line(x, height, x, height - barHeight);
  }
}
