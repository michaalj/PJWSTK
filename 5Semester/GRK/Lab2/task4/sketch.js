let img, imgH, imgS, imgV;

function preload() {
  img = loadImage('https://raw.githubusercontent.com/scikit-image/scikit-image/master/skimage/data/astronaut.png');
}

function setup() {
  createCanvas(512, 512);

  imgH = createImage(256, 256);
  imgS = createImage(256, 256);
  imgV = createImage(256, 256);

  img.resize(256, 256);
  img.loadPixels();
  imgH.loadPixels();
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

    let h = 0;
    if (c !== 0) {
      if (v === r)      h = ((g - b) / c) % 6;
      else if (v === g) h = ((b - r) / c) + 2;
      else              h = ((r - g) / c) + 4;
      h /= 6;
      if (h < 0) h += 1;
    }

    const x = (i / 4) % 256;
    const y = Math.floor((i / 4) / 256);

    imgH.set(x, y, color(255 * h));
    imgS.set(x, y, color(255 * s));
    imgV.set(x, y, color(255 * v));
  }

  imgH.updatePixels();
  imgS.updatePixels();
  imgV.updatePixels();

  // 2×2 grid: H | S / V | original
  image(imgH,   0,   0);
  image(imgS, 256,   0);
  image(imgV,   0, 256);
  image(img,  256, 256);
}
