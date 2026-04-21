let img, imgR, imgG, imgB, imgSum;

function preload() {
  img = loadImage('https://raw.githubusercontent.com/scikit-image/scikit-image/master/skimage/data/astronaut.png');
}

function setup() {
  createCanvas(512, 512);

  imgR = createImage(256, 256);
  imgG = createImage(256, 256);
  imgB = createImage(256, 256);
  imgSum = createImage(256, 256);

  img.resize(256, 256);

  img.loadPixels();
  imgR.loadPixels();
  imgG.loadPixels();
  imgB.loadPixels();

  for (let x = 0; x < img.width; x++) {
    for (let y = 0; y < img.height; y++) {
      const index = 4 * (y * img.width + x);

      const r = img.pixels[index];
      const g = img.pixels[index + 1];
      const b = img.pixels[index + 2];

      imgR.pixels[index]     = r;
      imgR.pixels[index + 1] = 0;
      imgR.pixels[index + 2] = 0;
      imgR.pixels[index + 3] = 255;

      imgG.pixels[index]     = 0;
      imgG.pixels[index + 1] = g;
      imgG.pixels[index + 2] = 0;
      imgG.pixels[index + 3] = 255;

      imgB.pixels[index]     = 0;
      imgB.pixels[index + 1] = 0;
      imgB.pixels[index + 2] = b;
      imgB.pixels[index + 3] = 255;
    }
  }

  imgR.updatePixels();
  imgG.updatePixels();
  imgB.updatePixels();

  // Reconstruct original by additively blending all three channels
  imgSum.blend(imgR, 0, 0, 256, 256, 0, 0, 256, 256, ADD);
  imgSum.blend(imgG, 0, 0, 256, 256, 0, 0, 256, 256, ADD);
  imgSum.blend(imgB, 0, 0, 256, 256, 0, 0, 256, 256, ADD);

  // Display in a 2×2 grid: R | G / B | sum
  image(imgR,   0,   0);
  image(imgG, 256,   0);
  image(imgB,   0, 256);
  image(imgSum, 256, 256);
}
