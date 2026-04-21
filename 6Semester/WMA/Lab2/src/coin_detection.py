import cv2
import numpy as np
import os

script_dir = os.path.dirname(os.path.abspath(__file__))
data_dir = os.path.join(script_dir, "../data")

image_files = [os.path.join(data_dir, f"tray{i}.jpg") for i in range(1, 9)]

window_name = "Coin Detection"
cv2.namedWindow(window_name, cv2.WINDOW_NORMAL)

initial_blur = 5
initial_thresh = 50
initial_min_radius = 10
max_blur = 21
max_thresh = 150
max_min_radius = 100

cv2.createTrackbar("Blur", window_name, initial_blur, max_blur, lambda x: None)
cv2.createTrackbar("Threshold", window_name, initial_thresh, max_thresh, lambda x: None)
cv2.createTrackbar("Radius", window_name, initial_min_radius, max_min_radius, lambda x: None)

for filename in image_files:
    img = cv2.imread(filename)
    if img is None:
        print(f"Cannot load {filename}.")
        continue
    output = img.copy()
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)

    while True:
        blur_val = cv2.getTrackbarPos("Blur", window_name)
        thresh_val = cv2.getTrackbarPos("Threshold", window_name)
        min_radius_val = cv2.getTrackbarPos("Radius", window_name)

        if blur_val < 1:
            blur_val = 1
        if blur_val % 2 == 0:
            blur_val += 1

        blurred = cv2.GaussianBlur(gray, (blur_val, blur_val), 0)

        circles = cv2.HoughCircles(blurred, cv2.HOUGH_GRADIENT, dp=1, minDist=50,
                                   param1=100, param2=thresh_val,
                                   minRadius=min_radius_val, maxRadius=0)

        count_5zl = 0
        count_5gr = 0
        area_5zl_total = 0.0
        area_5gr_total = 0.0

        if circles is not None:
            circles = np.uint16(np.around(circles[0, :]))

            all_r_list = [r for x, y, r in circles]
            min_r = min(all_r_list)
            max_r = max(all_r_list)

            radius_threshold = 22 if min_r == max_r else (min_r + max_r) / 2.0

            for (x, y, r) in circles:
                if r > radius_threshold:
                    count_5zl += 1
                    area_5zl_total += np.pi * (r ** 2)
                    cv2.circle(output, (x, y), r, (255, 0, 0), 2)
                    cv2.putText(output, "5 zl", (x - 10, y), cv2.FONT_HERSHEY_SIMPLEX,
                                0.6, (255, 0, 0), 2)
                else:
                    count_5gr += 1
                    area_5gr_total += np.pi * (r ** 2)
                    cv2.circle(output, (x, y), r, (0, 255, 0), 2)
                    cv2.putText(output, "5 gr", (x - 10, y), cv2.FONT_HERSHEY_SIMPLEX,
                                0.6, (0, 255, 0), 2)
        else:
            count_5zl = 0
            count_5gr = 0

        # Task 3: detect orange tray
        hsv = cv2.cvtColor(img, cv2.COLOR_BGR2HSV)
        lower_orange = np.array([5, 150, 150], dtype=np.uint8)
        upper_orange = np.array([20, 255, 255], dtype=np.uint8)
        mask = cv2.inRange(hsv, lower_orange, upper_orange)

        kernel = cv2.getStructuringElement(cv2.MORPH_RECT, (3, 3))
        mask_opened = cv2.morphologyEx(mask, cv2.MORPH_OPEN, kernel, iterations=2)
        mask_closed = cv2.morphologyEx(mask_opened, cv2.MORPH_CLOSE, kernel, iterations=2)

        contours, _ = cv2.findContours(mask_closed, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
        tray_area = 0
        tray_contour = None
        if contours:
            tray_contour = max(contours, key=cv2.contourArea)

            rect = cv2.minAreaRect(tray_contour)
            box = cv2.boxPoints(rect)
            box = box.astype(int)

            cv2.drawContours(output, [box], 0, (0, 0, 255), 2)

            tray_area = cv2.contourArea(box)

        largest_coin_area = 0.0
        if count_5zl > 0:
            largest_coin_radius = max_r
            largest_coin_area = np.pi * (largest_coin_radius ** 2)
        percentage = (largest_coin_area / tray_area * 100) if tray_area > 0 and largest_coin_area > 0 else 0

        # Task 4: calculate monetary value on/off tray
        value_on_tray = 0
        value_off_tray = 0
        if tray_contour is not None:
            for (x, y, r) in (circles if circles is not None else []):
                inside = cv2.pointPolygonTest(tray_contour, (x * 1.0, y * 1.0), False)
                if inside >= 0:
                    if r > radius_threshold:
                        value_on_tray += 500
                    else:
                        value_on_tray += 5
                else:
                    if r > radius_threshold:
                        value_off_tray += 500
                    else:
                        value_off_tray += 5

        cv2.imshow(window_name, output)

        print(f"{filename}: 5zl = {count_5zl} pcs (area {area_5zl_total:.0f} px^2), "
              f"5gr = {count_5gr} pcs (area {area_5gr_total:.0f} px^2).")
        if tray_area > 0:
            print(f"Tray area = {tray_area:.0f} px^2, "
                  f"largest coin proportion = {percentage:.1f}%")
        print(f"Total on tray = {value_on_tray / 100:.2f} zl, outside tray = {value_off_tray / 100:.2f} zl")
        print("-" * 50)

        key = cv2.waitKey(0) & 0xFF
        if key == ord('q') or key == 27:
            cv2.destroyAllWindows()
            raise SystemExit
        else:
            break

cv2.destroyAllWindows()
