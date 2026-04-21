import os
import cv2
import numpy as np
from tensorflow.keras.models import Sequential
from tensorflow.keras.layers import Conv2D, MaxPooling2D, Flatten, Dense
from tensorflow.keras.optimizers import Adam
from tensorflow.keras.utils import to_categorical
from sklearn.model_selection import train_test_split

dataset_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../data/frames")
classes = ["fede", "mbappe", "vini", "belli_j", "inne"]
IMG_SIZE = (64, 64)

X_data = []
y_labels = []

for idx, cls in enumerate(classes):
    cls_path = os.path.join(dataset_dir, cls)
    if os.path.isdir(cls_path):
        for filename in os.listdir(cls_path):
            img_path = os.path.join(cls_path, filename)
            img = cv2.imread(img_path)
            if img is None:
                continue
            img = cv2.resize(img, IMG_SIZE)
            img = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
            X_data.append(img)
            y_labels.append(idx)

X_data = np.array(X_data, dtype="float32")
y_labels = to_categorical(np.array(y_labels), num_classes=len(classes))
X_data /= 255.0

X_train, X_val, y_train, y_val = train_test_split(
    X_data, y_labels, test_size=0.2, random_state=42, stratify=y_labels)

print("Training images:", X_train.shape[0])
print("Validation images:", X_val.shape[0])

model = Sequential([
    Conv2D(32, (3, 3), activation='relu', input_shape=(IMG_SIZE[0], IMG_SIZE[1], 3)),
    MaxPooling2D(pool_size=(2, 2)),
    Conv2D(64, (3, 3), activation='relu'),
    MaxPooling2D(pool_size=(2, 2)),
    Conv2D(128, (3, 3), activation='relu'),
    MaxPooling2D(pool_size=(2, 2)),
    Flatten(),
    Dense(128, activation='relu'),
    Dense(len(classes), activation='softmax')
])

model.compile(optimizer=Adam(learning_rate=0.001), loss='categorical_crossentropy', metrics=['accuracy'])

model.fit(X_train, y_train, epochs=15, batch_size=32, validation_data=(X_val, y_val))

face_cascade = cv2.CascadeClassifier(cv2.data.haarcascades + "haarcascade_frontalface_default.xml")


def recognize_faces(frame):
    gray = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
    faces = face_cascade.detectMultiScale(gray, scaleFactor=1.3, minNeighbors=5)

    for (x, y, w, h) in faces:
        face_roi = frame[y:y + h, x:x + w]
        face_resized = cv2.resize(face_roi, IMG_SIZE)
        face_array = cv2.cvtColor(face_resized, cv2.COLOR_BGR2RGB)
        face_array = face_array.astype("float32") / 255.0
        face_array = np.expand_dims(face_array, axis=0)

        pred_prob = model.predict(face_array)
        pred_class = np.argmax(pred_prob, axis=1)[0]
        label = classes[pred_class]
        color = (0, 255, 0) if label != "inne" else (0, 0, 255)

        cv2.rectangle(frame, (x, y), (x + w, y + h), color, 2)
        cv2.putText(frame, label, (x, y - 10), cv2.FONT_HERSHEY_SIMPLEX, 0.8, color, 2, cv2.LINE_AA)
    return frame


cap = cv2.VideoCapture(0)
if not cap.isOpened():
    print("Cannot open camera.")
    exit()

while True:
    ret, frame = cap.read()
    if not ret:
        break

    frame = recognize_faces(frame)
    cv2.imshow("Preview", frame)

    key = cv2.waitKey(1) & 0xFF
    if key == ord('q'):
        break
    elif key == ord('s'):
        cv2.imwrite("screenshot.jpg", frame)

cap.release()
cv2.destroyAllWindows()

video_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../data/videos")
video_files = [f for f in os.listdir(video_dir) if f.endswith('.mp4') or f.endswith('.avi')]

for video_file in video_files:
    video_path = os.path.join(video_dir, video_file)
    cap = cv2.VideoCapture(video_path)

    while cap.isOpened():
        ret, frame = cap.read()
        if not ret:
            break

        frame = recognize_faces(frame)
        cv2.imshow(f"Playing {video_file}", frame)

        if cv2.waitKey(30) & 0xFF == ord('q'):
            break

    cap.release()
    cv2.destroyAllWindows()
