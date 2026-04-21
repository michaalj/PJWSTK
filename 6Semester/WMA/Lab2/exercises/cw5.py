import cv2
import numpy as np
import os

# pip install opencv-python


def upload(i):
    global files, image
    image = cv2.imread(r'{}\{}'.format(path_files, files[i - ord('0')]))
    normalize_size()


# key -
def resize():
    global image
    h, w = image.shape[:2]
    h = h + int(h * (-0.1))
    w = w + int(w * (-0.1))
    image = cv2.resize(image, (w, h), interpolation=cv2.INTER_LINEAR)
    cv2.imshow('image', image)


def normalize_size():
    global image
    h, w = image.shape[:2]
    if h > w:
        if h > 800:
            s = (1 - (800 / h)) * (-1)
            w = w + int(w * (s))
            h = h + int(h * (s))
            image = cv2.resize(image, (w, h), interpolation=cv2.INTER_LINEAR)
    else:
        if w > 800:
            s = (1 - (800 / w)) * (-1)
            w = w + int(w * (s))
            h = h + int(h * (s))
            image = cv2.resize(image, (w, h), interpolation=cv2.INTER_LINEAR)
    cv2.imshow('image', image)


# key e
def hsv_range():
    low_color = cv2.getTrackbarPos('low', 'image')
    high_color = cv2.getTrackbarPos('high', 'image')
    # Convert to HSV colorspace
    hsv_frame = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)
    # Threshold the HSV image to isolate selected color
    lower = np.array([low_color, 100, 100])
    upper = np.array([high_color, 255, 255])
    mask = cv2.inRange(hsv_frame, lower, upper)
    cv2.imshow('image', mask)


# key r
def hsv_bitwise():
    low_color = cv2.getTrackbarPos('low', 'image')
    high_color = cv2.getTrackbarPos('high', 'image')
    hsv_frame = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)
    lower = np.array([low_color, 100, 100])
    upper = np.array([high_color, 255, 255])
    mask = cv2.inRange(hsv_frame, lower, upper)
    # Bitwise-AND mask and original image
    res = cv2.bitwise_and(image, image, mask=mask)
    cv2.imshow('image', res)


# key t
def hsv_median():
    low_color = cv2.getTrackbarPos('low', 'image')
    high_color = cv2.getTrackbarPos('high', 'image')
    ksize = cv2.getTrackbarPos('ksize', 'image')
    hsv_frame = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)
    lower = np.array([low_color, 100, 100])
    upper = np.array([high_color, 255, 255])
    mask = cv2.inRange(hsv_frame, lower, upper)
    res = cv2.bitwise_and(image, image, mask=mask)
    res = cv2.medianBlur(res, ksize=ksize)
    cv2.imshow('image', res)


# key f
def morphology():
    low_color = cv2.getTrackbarPos('low', 'image')
    high_color = cv2.getTrackbarPos('high', 'image')
    ksize = cv2.getTrackbarPos('ksize', 'image')
    hsv_frame = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)
    lower = np.array([low_color, 100, 100])
    upper = np.array([high_color, 255, 255])
    mask = cv2.inRange(hsv_frame, lower, upper)
    kernel = np.ones((ksize, ksize), np.uint8)
    mask_without_noise = cv2.morphologyEx(mask, cv2.MORPH_OPEN, kernel)
    cv2.imshow('image', mask_without_noise)


# key g
def morphology2():
    low_color = cv2.getTrackbarPos('low', 'image')
    high_color = cv2.getTrackbarPos('high', 'image')
    ksize = cv2.getTrackbarPos('ksize', 'image')
    hsv_frame = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)
    lower = np.array([low_color, 100, 100])
    upper = np.array([high_color, 255, 255])
    mask = cv2.inRange(hsv_frame, lower, upper)
    kernel = np.ones((ksize, ksize), np.uint8)
    mask_closed = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, kernel)
    cv2.imshow('image', mask_closed)


# key h
def marker():
    low_color = cv2.getTrackbarPos('low', 'image')
    high_color = cv2.getTrackbarPos('high', 'image')

    hsv_frame = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)
    lower = np.array([low_color, 100, 100])
    upper = np.array([high_color, 255, 255])

    mask = cv2.inRange(hsv_frame, lower, upper)
    contours, hierarchy = cv2.findContours(mask, 1, 2)
    print(contours)
    M = cv2.moments(contours[0])
    cx = int(M['m10'] / M['m00'])
    cy = int(M['m01'] / M['m00'])
    image_marker = image.copy()
    cv2.drawMarker(image_marker, (int(cx), int(cy)), color=(
        0, 255, 0), markerType=cv2.MARKER_CROSS, thickness=2)
    cv2.imshow('image', image_marker)


# key p
def connect_mask():
    # Get trackbar values for lower/upper color range and kernel size
    low_color = cv2.getTrackbarPos('low', 'image')
    high_color = cv2.getTrackbarPos('high', 'image')
    ksize = cv2.getTrackbarPos('ksize', 'image')

    # Convert image to HSV colorspace
    hsv_frame = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)

    # Create mask for first color range
    lower = np.array([low_color, 100, 100])
    upper = np.array([high_color, 255, 255])
    mask = cv2.inRange(hsv_frame, lower, upper)

    # Apply first mask and display result
    res = cv2.bitwise_and(image, image, mask=mask)
    cv2.imshow('mask 1', res)

    # Create mask for second color range
    lower = np.array([0, 100, 100])
    upper = np.array([ksize, 255, 255])
    mask2 = cv2.inRange(hsv_frame, lower, upper)

    # Apply second mask and display result
    res = cv2.bitwise_and(image, image, mask=mask2)
    cv2.imshow('mask 2', res)

    # Combine both masks with bitwise OR
    b_mask = cv2.bitwise_or(mask, mask2)

    # Apply combined mask and display result
    res = cv2.bitwise_and(image, image, mask=b_mask)
    cv2.imshow('image', res)


# key j
def find_circle():
    # Get trackbar values for color range and kernel size
    low_color = cv2.getTrackbarPos('low', 'image')
    high_color = cv2.getTrackbarPos('high', 'image')
    ksize = cv2.getTrackbarPos('ksize', 'image')

    # Create a copy to avoid modifying the original
    c_img = image.copy()

    # Convert image to grayscale
    gimg = cv2.cvtColor(c_img, cv2.COLOR_RGB2GRAY)

    # Apply blur to grayscale image
    bimg = cv2.blur(gimg, (ksize, ksize))

    # Detect circles using Hough transform
    circles = cv2.HoughCircles(bimg, cv2.HOUGH_GRADIENT, high_color, low_color)
    print(circles)  # Print raw detected circles

    # Round circle coordinates to integers
    circles = np.uint16(np.around(circles))
    print(circles)  # Print rounded coordinates

    # Draw each detected circle on the image
    for i in circles[0, :]:
        # Draw circle (center: (i[0], i[1]), radius: i[2])
        cv2.circle(c_img, (i[0], i[1]), i[2], (0, 255, 0), 2)

    # Display image with drawn circles
    cv2.imshow('image', c_img)


# key k
def line():
    global image
    # Get lower/upper threshold values from trackbars
    low_color = cv2.getTrackbarPos('low', 'image')
    high_color = cv2.getTrackbarPos('high', 'image')

    # Convert to grayscale
    gray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)

    # Detect edges using Canny algorithm
    edges = cv2.Canny(gray, low_color, high_color, apertureSize=3)

    # Detect lines using Hough transform
    lines = cv2.HoughLinesP(edges, 1, np.pi / 180, 90,
                            minLineLength=100, maxLineGap=5)

    # Draw detected lines on a copy of the image
    image_l = image.copy()

    # Draw each detected line
    for ln in lines:
        x1, y1, x2, y2 = ln[0]
        cv2.line(image_l, (x1, y1), (x2, y2), (0, 255, 0), 2)

    # Display image with drawn lines
    cv2.imshow("image", image_l)


# key o
def rotate():
    global image
    # Get rotation angle from 'low' trackbar
    rot = cv2.getTrackbarPos('low', 'image')

    # Get image dimensions
    height, width = image.shape[:2]

    # Calculate image center
    center_x, center_y = (width / 2, height / 2)

    # Create rotation transformation matrix
    M = cv2.getRotationMatrix2D((center_x, center_y), rot, 1.0)

    # Apply rotation transformation
    rotated_image = cv2.warpAffine(image, M, (width, height))

    # Display rotated image
    cv2.imshow('image', rotated_image)


def change_h(x):
    global fun
    if fun is not None:
        fun()


image = None
fun = None
files = None
path_files = r'C:\Users\trape\GitHub\WMA_PL_dzienne_macmac\cw5\pliki'


def main():
    global image, fun, files
    files = os.listdir(path_files)
    upload(ord('0'))
    nimg = image.copy()
    cv2.createTrackbar('low', 'image', 0, 255, change_h)
    cv2.createTrackbar('high', 'image', 0, 255, change_h)
    cv2.createTrackbar('ksize', 'image', 5, 50, change_h)

    while True:
        key = cv2.waitKey()
        # ----------- image selection ----------------
        if key >= ord('0') and key <= ord('9'):
            upload(key)
            nimg = image.copy()
        # ---------------- resize ---------------
        elif key == ord('-'):
            resize()
            nimg = image.copy()
            cv2.imshow('image', image)
        elif key == ord('='):
            cv2.imshow('image', image)
            nimg = image.copy()
        # ---------------- colors ------------------------
        elif key == ord('q'):
            cv2.imshow('image', cv2.cvtColor(image, cv2.COLOR_RGB2GRAY))
        elif key == ord('w'):
            nimg = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)
            cv2.imshow('image', nimg)
        elif key == ord('e'):
            hsv_range()
            fun = hsv_range
        elif key == ord('r'):
            hsv_bitwise()
            fun = hsv_bitwise
        elif key == ord('t'):
            hsv_median()
            fun = hsv_median
        elif key == ord('z'):
            # h = hue channel
            cv2.imshow('image', nimg[:, :, 0])
        elif key == ord('x'):
            # s = saturation channel
            cv2.imshow('image', nimg[:, :, 1])
        elif key == ord('c'):
            # v = value channel
            cv2.imshow('image', nimg[:, :, 2])
        # ---------------- filters ----------------
        elif key == ord('a'):
            cv2.imshow('image', cv2.Canny(image, 55.0, 30.0))
        elif key == ord('s'):
            cv2.imshow('image', cv2.blur(image, (7, 7)))
        elif key == ord('d'):
            b = cv2.blur(image, (7, 7))
            cv2.imshow('image', cv2.Canny(b, 55.0, 30.0))
        elif key == ord('f'):
            morphology()
            fun = morphology
        elif key == ord('g'):
            morphology2()
            fun = morphology2
        elif key == ord('h'):
            marker()
            fun = marker
        elif key == ord('p'):
            connect_mask()
            fun = connect_mask
        elif key == ord('o'):
            rotate()
            fun = rotate
        # -------------------- shapes ----------------
        elif key == ord('j'):
            find_circle()
            fun = find_circle
        elif key == ord('k'):
            line()
            fun = line
        elif key == 27:
            cv2.destroyAllWindows()
            break


if __name__ == '__main__':
    main()
