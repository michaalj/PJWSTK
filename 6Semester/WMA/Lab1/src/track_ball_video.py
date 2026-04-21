import cv2
import numpy as np

video = cv2.VideoCapture('../assets/movingball.mp4')
if not video.isOpened():
    print("Cannot open video file.")
    exit()

frame_width = int(video.get(cv2.CAP_PROP_FRAME_WIDTH))
frame_height = int(video.get(cv2.CAP_PROP_FRAME_HEIGHT))
fps = int(video.get(cv2.CAP_PROP_FPS))
total_frames = int(video.get(cv2.CAP_PROP_FRAME_COUNT))

output = cv2.VideoWriter(
    '../output/output_movingball.avi', cv2.VideoWriter_fourcc(*'MJPG'), fps, (frame_width, frame_height))

frame_number = 0

while True:
    ret, frame = video.read()
    if not ret:
        break

    frame_number += 1
    print(f'Frame {frame_number} / {total_frames}')

    hsv = cv2.cvtColor(frame, cv2.COLOR_BGR2HSV)

    lower_red1 = np.array([0, 120, 70])
    upper_red1 = np.array([10, 255, 255])
    lower_red2 = np.array([160, 100, 70])
    upper_red2 = np.array([180, 255, 255])

    mask1 = cv2.inRange(hsv, lower_red1, upper_red1)
    mask2 = cv2.inRange(hsv, lower_red2, upper_red2)
    mask = cv2.bitwise_or(mask1, mask2)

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
            cv2.drawMarker(frame, (cx, cy), color=(0, 0, 0), markerType=cv2.MARKER_CROSS, thickness=2)
            cv2.putText(frame, "BALL", (cx - 30, cy - 10), cv2.FONT_HERSHEY_SIMPLEX, 0.7, (0, 0, 0), 2)

    output.write(frame)

video.release()
output.release()
print("Video saved as output/output_movingball.avi")
