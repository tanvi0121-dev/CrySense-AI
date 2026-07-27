import cv2
import numpy as np
from tensorflow.keras.models import load_model
import pickle

# ===============================
# LOAD MODEL (FIXED PATH ✅)
# ===============================
model = load_model("face_emotion_model/baby_emotion_model.keras")

with open("face_emotion_model/emotion_labels.pkl", "rb") as f:
    label_dict = pickle.load(f)
emotion_labels = list(label_dict.keys())

# ===============================
# FACE DETECTOR
# ===============================
face_cascade = cv2.CascadeClassifier(
    cv2.data.haarcascades + "haarcascade_frontalface_default.xml"
)

# ===============================
# LOAD IMAGE
# ===============================
img = cv2.imread("face_emotion_model/test.jpg")

if img is None:
    print("❌ Image not found")
    exit()

gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)

faces = face_cascade.detectMultiScale(
    gray,
    1.1,
    5,
    minSize=(40, 40)
)

# ===============================
# PREDICTION
# ===============================
for (x, y, w, h) in faces:

    face = gray[y:y+h, x:x+w]

    face = cv2.resize(face, (48, 48))
    face = face.astype("float32") / 255.0
    face = np.expand_dims(face, axis=-1)
    face = np.expand_dims(face, axis=0)

    prediction = model.predict(face, verbose=0)
    confidence = np.max(prediction)
    emotion = emotion_labels[np.argmax(prediction)]

    cv2.rectangle(img, (x, y), (x+w, y+h), (0, 255, 0), 2)
    cv2.putText(
        img,
        f"{emotion} ({confidence:.2f})",
        (x, y-10),
        cv2.FONT_HERSHEY_SIMPLEX,
        0.9,
        (0, 255, 0),
        2
    )

cv2.imshow("Baby Emotion Detection", img)
cv2.waitKey(0)
cv2.destroyAllWindows()