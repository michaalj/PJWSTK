let img, imgV;

function preload() {
  img = loadImage('https://raw.githubusercontent.com/scikit-image/scikit-image/master/skimage/data/astronaut.png');
}

function setup() {
  createCanvas(512, 512);

  imgV = createImage(256, 256);

  img.resize(256, 256);
  img.loadPixels();
  imgV.loadPixels();

  for (let i = 0; i < img.pixels.length; i += 4) {
    const r = img.pixels[i]     / 255;
    const g = img.pixels[i + 1] / 255;
    const b = img.pixels[i + 2] / 255;

    // V (Value) in HSV = maximum of R, G, B
    const v = Math.max(r, g, b);

    const x = (i / 4) % 256;
    const y = Math.floor((i / 4) / 256);
    imgV.set(x, y, color(255 * v));
  }

  imgV.updatePixels();

  // Display Value channel (left) and original (right) in the lower half
  image(imgV,   0, 256);
  image(img,  256, 256);
}
