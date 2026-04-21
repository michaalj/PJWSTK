let img, imgS, imgV;

function preload() {
  img = loadImage('https://raw.githubusercontent.com/scikit-image/scikit-image/master/skimage/data/astronaut.png');
}

function setup() {
  createCanvas(512, 512);

  imgS = createImage(256, 256);
  imgV = createImage(256, 256);

  img.resize(256, 256);
  img.loadPixels();
  imgS.loadPixels();
  imgV.loadPixels();

  for (let i = 0; i < img.pixels.length; i += 4) {
    const r = img.pixels[i]     / 255;
    const g = img.pixels[i + 1] / 255;
    const b = img.pixels[i + 2] / 255;

    const cmax = Math.max(r, g, b);
    const cmin = Math.min(r, g, b);
    const c    = cmax - cmin;

    const v = cmax;
    const s = cmax === 0 ? 0 : c / cmax;

    const x = (i / 4) % 256;
    const y = Math.floor((i / 4) / 256);

    imgS.set(x, y, color(255 * s));
    imgV.set(x, y, color(255 * v));
  }

  imgS.updatePixels();
  imgV.updatePixels();

  // Top-right: Saturation | Bottom-left: Value | Bottom-right: original
  image(imgS, 256,   0);
  image(imgV,   0, 256);
  image(img,  256, 256);
}
