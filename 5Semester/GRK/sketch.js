function setup() {
  createCanvas(512, 512);
  background(255);
}

var x0 = -1;
var y0 = -1;
var x1 = -1;
var y1 = -1;

function mousePressed() {
  x0 = mouseX;
  y0 = mouseY;
}

function mouseDragged() {
  x1 = mouseX;
  y1 = mouseY;
  background(255);
  noStroke();
  fill('red');
  ellipse(x0 - 3, y0 - 3, 6);
  fill('green');
  ellipse(x1 - 3, y1 - 3, 6);
}

function mouseReleased() {
  background(255);
  loadPixels();
  draw_gradient();
  updatePixels();
}

function set_pixel(x, y, red, green, blue) {
  if (x >= 0 && x < width && y >= 0 && y < height) {
    var idx = (y * width + x) * 4;
    pixels[idx] = red;
    pixels[idx + 1] = green;
    pixels[idx + 2] = blue;
    pixels[idx + 3] = 255;
  }
}

function draw_gradient() {
  var dx = x1 - x0;
  var dy = y1 - y0;

  for (var x = 0; x < width; x++) {
    for (var y = 0; y < height; y++) {
      var Dx_y = dy * (x - x0) - dx * (y - y0);

      var green = Math.max(0, 255 - Math.abs(Dx_y) * 0.05);
      var red = Math.max(0, 255 - Math.abs(Dx_y) * 0.05);
      var colorRed = Dx_y < 0 ? red : 0;
      var colorGreen = Dx_y > 0 ? green : 0;

      set_pixel(x, y, colorRed, colorGreen, 0);
    }
  }
}
