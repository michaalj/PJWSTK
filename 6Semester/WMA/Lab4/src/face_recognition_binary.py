import os
import cv2
import numpy as np
from tensorflow.keras.models import Sequential
from tensorflow.keras.layers import Conv2D, MaxPooling2D, Flatten, Dense
from tensorflow.keras.optimizers import Adam
from sklearn.model_selection import train_test_split
import matplotlib.pyplot as plt
import random

dataset_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../data/frames")
target_class = "vini"
IMG_SIZE = (64, 64)

X_data = []
y_labels = []

print(f"Scanning directory: {os.path.abspath(dataset_dir)}")
if not os.path.exists(dataset_dir):
    print(f"ERROR: Directory '{dataset_dir}' does not exist!")
    exit()

for cls in os.listdir(dataset_dir):
    cls_path = os.path.join(dataset_dir, cls)
    if os.path.isdir(cls_path):
        print(f"Processing class: {cls}")
        image_count = 0
        for filename in os.listdir(cls_path):
            img_path = os.path.join(cls_path, filename)
            img = cv2.imread(img_path)
            if img is None:
                print(f"Failed to load image {img_path}")
                continue
            img = cv2.resize(img, IMG_SIZE)
            img = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
            X_data.append(img)
            y_labels.append(1 if cls == target_class else 0)
            image_count += 1
        print(f"Found {image_count} images for class {cls}")

if not X_data:
    print("ERROR: No data loaded. Check the path to 'dataset_dir' and folder contents.")
    exit()

X_data = np.array(X_data, dtype="float32")
y_labels = np.array(y_labels, dtype="int")
X_data /= 255.0

X_train, X_val, y_train, y_val = train_test_split(
    X_data, y_labels, test_size=0.2, random_state=42, stratify=y_labels)

print(f"Total samples: {len(X_data)}")
print(f"Training samples: {len(X_train)}")
print(f"Validation samples: {len(X_val)}")
print(f"X_train shape: {X_train.shape}, y_train shape: {y_train.shape}")
print(f"X_val shape: {X_val.shape}, y_val shape: {y_val.shape}")
print(f"Training labels (sample): {y_train[:10]}")
print(f"Validation labels (sample): {y_val[:10]}")
print(f"Unique labels and counts in y_train: {np.unique(y_train, return_counts=True)}")
print(f"Unique labels and counts in y_val: {np.unique(y_val, return_counts=True)}")


def show_sample_images(X, y, title_prefix=""):
    if len(X) == 0:
        print(f"No data to display for: {title_prefix}")
        return
    plt.figure(figsize=(15, 3))
    num_samples_to_show = min(len(X), 5)
    if num_samples_to_show == 0:
        print(f"No samples to display for {title_prefix}")
        return
    random_indices = random.sample(range(len(X)), num_samples_to_show)
    for i, idx in enumerate(random_indices):
        plt.subplot(1, num_samples_to_show, i + 1)
        plt.imshow(X[idx])
        plt.title(f"{title_prefix}Label: {y[idx]}")
        plt.axis('off')
    try:
        plt.show()
    except Exception as e:
        print(f"Error displaying images: {e}")


print("Displaying sample training images.")
show_sample_images(X_train, y_train, "Train ")
print("Displaying sample validation images.")
show_sample_images(X_val, y_val, "Val ")

model = Sequential([
    Conv2D(32, (3, 3), activation='relu', input_shape=(64, 64, 3)),
    MaxPooling2D(pool_size=(2, 2)),
    Conv2D(64, (3, 3), activation='relu'),
    MaxPooling2D(pool_size=(2, 2)),
    Flatten(),
    Dense(64, activation='relu'),
    Dense(1, activation='sigmoid')
])

model.compile(optimizer=Adam(learning_rate=0.001),
              loss='binary_crossentropy',
              metrics=['accuracy'])

print("Starting model training.")
history = model.fit(X_train, y_train, epochs=5, batch_size=32,
                    validation_data=(X_val, y_val))

face_cascade = cv2.CascadeClassifier(
    cv2.data.haarcascades + "haarcascade_frontalface_default.xml")


def recognize_faces(frame):
    gray = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
    faces = face_cascade.detectMultiScale(gray, scaleFactor=1.3, minNeighbors=5)

    for (x, y, w, h) in faces:
        face_roi = frame[y:y + h, x:x + w]
        face_resized = cv2.resize(face_roi, IMG_SIZE)
        face_array_rgb = cv2.cvtColor(face_resized, cv2.COLOR_BGR2RGB)

        face_array_normalized = face_array_rgb.astype("float32") / 255.0
        face_array_expanded = np.expand_dims(face_array_normalized, axis=0)

        pred_prob = model.predict(face_array_expanded)[0][0]

        print(f"Detected face @ ({x},{y}) - Raw prediction: {pred_prob:.4f}")

        if pred_prob >= 0.5:
            label = target_class
            color = (0, 255, 0)
        else:
            label = "Other person"
            color = (0, 0, 255)

        cv2.rectangle(frame, (x, y), (x + w, y + h), color, 2)
        cv2.putText(frame, f"{label} ({pred_prob:.2f})", (x, y - 10),
                    cv2.FONT_HERSHEY_SIMPLEX, 0.7, color, 2, cv2.LINE_AA)
    return frame


cap = cv2.VideoCapture(0)
if not cap.isOpened():
    print("Cannot open camera.")
    exit()

print("Starting camera preview. Press 'q' to quit, 's' to save screenshot.")
while True:
    ret, frame = cap.read()
    if not ret:
        print("Failed to read frame from camera.")
        break

    processed_frame = recognize_faces(frame.copy())
    cv2.imshow("Preview", processed_frame)

    key = cv2.waitKey(1) & 0xFF
    if key == ord('q'):
        break
    elif key == ord('s'):
        cv2.imwrite("screenshot.jpg", processed_frame)
        print("Screenshot saved as screenshot.jpg")

cap.release()
cv2.destroyAllWindows()
print("Camera preview ended.")

run_video_processing = True

if run_video_processing:
    video_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../data/videos")
    if not os.path.exists(video_dir):
        print(f"Video directory '{video_dir}' does not exist. Skipping video processing.")
    else:
        video_files = [f for f in os.listdir(video_dir) if f.lower().endswith(('.mp4', '.avi', '.mov', '.mkv'))]
        print(f"Video files found for processing: {video_files}")

        for video_file in video_files:
            video_path = os.path.join(video_dir, video_file)
            print(f"Processing video file: {video_path}")
            cap_video = cv2.VideoCapture(video_path)

            if not cap_video.isOpened():
                print(f"Failed to open video file: {video_path}")
                continue

            while cap_video.isOpened():
                ret_video, frame_video = cap_video.read()
                if not ret_video:
                    break

                processed_frame_video = recognize_faces(frame_video.copy())
                cv2.imshow(f"Playing {video_file}", processed_frame_video)

                if cv2.waitKey(30) & 0xFF == ord('q'):
                    break

            cap_video.release()
            cv2.destroyWindow(f"Playing {video_file}")
        print("Video processing complete.")
else:
    print("Skipping video processing.")
