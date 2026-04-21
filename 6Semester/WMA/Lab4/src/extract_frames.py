import cv2
import os
import glob

video_folder = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../data/videos")
output_folder = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../data/frames")

os.makedirs(output_folder, exist_ok=True)

video_files = glob.glob(os.path.join(video_folder, "*.mov"))

for video_path in video_files:
    video_name = os.path.basename(video_path)
    person_name = os.path.splitext(video_name)[0]
    person_folder = os.path.join(output_folder, person_name)
    os.makedirs(person_folder, exist_ok=True)

    cap = cv2.VideoCapture(video_path)
    frame_count = 0

    while True:
        ret, frame = cap.read()
        if not ret:
            break

        frame_filename = f"frame_{frame_count:04d}.jpeg"
        frame_path = os.path.join(person_folder, frame_filename)

        cv2.imwrite(frame_path, frame)
        frame_count += 1

    cap.release()
    print(f"Saved {frame_count} frames from {video_name} to {person_folder}")
