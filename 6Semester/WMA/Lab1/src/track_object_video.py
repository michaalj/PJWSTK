import cv2
import numpy as np

video = cv2.VideoCapture('../assets/IMG_6769.mp4')
if not video.isOpened():
    print("Cannot open video file.")
    exit()

width = int(video.get(cv2.CAP_PROP_FRAME_WIDTH))
height = int(video.get(cv2.CAP_PROP_FRAME_HEIGHT))
fps = int(video.get(cv2.CAP_PROP_FPS))
frames = int(video.get(cv2.CAP_PROP_FRAME_COUNT))

output = cv2.VideoWriter('../output/output_custom.avi', cv2.VideoWriter_fourcc(*'MJPG'), fps, (width, height))

lower_color = np.array([20, 100, 100])
upper_color = np.array([35, 255, 255])

frame_number = 0

while True:
    ret, frame = video.read()
    if not ret:
        break
    frame_number += 1
    print(f"Frame {frame_number}/{frames}")

    hsv = cv2.cvtColor(frame, cv2.COLOR_BGR2HSV)
    mask = cv2.inRange(hsv, lower_color, upper_color)

    kernel = np.ones((5, 5), np.uint8)
    mask_clean = cv2.morphologyEx(mask, cv2.MORPH_OPEN, kernel)
    mask_clean = cv2.morphologyEx(mask_clean, cv2.MORPH_CLOSE, kernel)

    contours, _ = cv2.findContours(mask_clean, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)

    if contours:
        largest = max(contours, key=cv2.contourArea)
        M = cv2.moments(largest)
        if M["m00"] != 0:
            cx = int(M["m10"] / M["m00"])
            cy = int(M["m01"] / M["m00"])
            cv2.drawMarker(frame, (cx, cy), (0, 0, 0), cv2.MARKER_CROSS, thickness=2)
            cv2.putText(frame, "Object", (cx - 30, cy - 10), cv2.FONT_HERSHEY_SIMPLEX, 2, (0, 0, 0), 2)

    output.write(frame)

video.release()
output.release()
print("Video saved as output/output_custom.avi")
