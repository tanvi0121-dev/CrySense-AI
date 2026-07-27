import cv2
import numpy as np
from tensorflow.keras.models import load_model
from collections import deque
import pickle
from suggestions.baby_suggestions import get_baby_suggestions

# ===============================
# LOAD MODELS
# ===============================
baby_model = load_model("face_emotion_model/baby_classifier.keras")
emotion_model = load_model("face_emotion_model/baby_emotion_model.keras")

# Load emotion labels
with open("face_emotion_model/emotion_labels.pkl", "rb") as f:
    label_dict = pickle.load(f)

emotion_labels = list(label_dict.keys())


def get_visual_suggestions(emotion, confidence):
    """
    Map visual emotion + confidence to baby-care suggestions.
    Tries to reuse audio suggestions where labels match; otherwise falls back
    to generic, emotion-aware guidance.
    """
    e = emotion.lower()

    # If emotion matches the audio-based labels, reuse those suggestions
    known_audio_emotions = {
        "discomfort",
        "hunger",
        "laugh",
        "pain",
        "scared",
        "tired",
    }

    if e in known_audio_emotions:
        base_suggestions = get_baby_suggestions(e)
    else:
        # Mapping tailored to your 7 visual classes:
        # angry, disgust, fear, happy, neutral, sad, surprise
        if e == "happy":
            base_suggestions = [
                "Baby looks happy 😊",
                "Keep interacting gently and enjoy this moment.",
                "This is a good time for bonding and play.",
            ]
        elif e == "sad":
            base_suggestions = [
                "Baby looks sad or close to crying.",
                "Check basic needs – feeding, diaper, temperature, and comfort.",
                "Hold the baby close and speak softly to calm them.",
            ]
        elif e == "angry":
            base_suggestions = [
                "Baby may be feeling frustrated or overstimulated.",
                "Try changing position, environment, or activity.",
                "Check for tight clothing, uncomfortable posture, or noise.",
            ]
        elif e == "fear":
            base_suggestions = [
                "Baby may be feeling scared or startled.",
                "Reduce loud noises or sudden movements around the baby.",
                "Hold the baby and provide gentle reassurance.",
            ]
        elif e == "disgust":
            base_suggestions = [
                "Baby may be reacting to an unpleasant taste, smell, or texture.",
                "Check milk/food temperature and surroundings for strong smells.",
                "If feeding, try pausing and offering slowly or changing sides/bottle.",
            ]
        elif e == "neutral":
            base_suggestions = [
                "Baby looks calm and neutral.",
                "Keep the environment comfortable and not too stimulating.",
                "This can be a good time for gentle interaction or rest.",
            ]
        elif e == "surprise":
            base_suggestions = [
                "Baby looks surprised by something.",
                "Look around for sudden lights, sounds, or movements.",
                "If baby stays calm, you can continue gentle interaction.",
            ]
        else:
            base_suggestions = [
                "Keep observing baby calmly.",
                "Check feeding, diaper, temperature, and comfort.",
                "If baby continues to look distressed, consider soothing or seeking advice.",
            ]

    # Confidence-aware wrapper
    if confidence < 0.5:
        return [
            "AI is not very sure about this emotion. Please double-check baby's condition.",
            *base_suggestions,
        ]

    return base_suggestions

# ===============================
# FACE DETECTOR
# ===============================
face_cascade = cv2.CascadeClassifier(
    cv2.data.haarcascades + "haarcascade_frontalface_default.xml"
)

# ===============================
# WEBCAM
# ===============================
cap = cv2.VideoCapture(0, cv2.CAP_DSHOW)

if not cap.isOpened():
    print("❌ Camera not opening")
    exit()

emotion_queue = deque(maxlen=5)
last_display_emotion = None
last_display_suggestions = []

# ===============================
# MAIN LOOP
# ===============================
while True:
    ret, frame = cap.read()
    if not ret:
        break

    gray = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)

    faces = face_cascade.detectMultiScale(
        gray,
        scaleFactor=1.1,
        minNeighbors=5,
        minSize=(80, 80)
    )

    for (x, y, w, h) in faces:

        # ===============================
        # BABY CLASSIFIER (64x64 FIXED)
        # ===============================
        face_color = frame[y:y+h, x:x+w]
        face_color = cv2.resize(face_color, (64, 64))  # 🔥 FIXED
        face_color = face_color.astype("float32") / 255.0
        face_color = np.expand_dims(face_color, axis=0)

        baby_pred = baby_model.predict(face_color, verbose=0)[0][0]

        # 🔥 THRESHOLD (adjust if needed)
        if baby_pred < 0.75:
            cv2.rectangle(frame, (x, y), (x+w, y+h), (0, 0, 255), 2)
            cv2.putText(
                frame,
                "Not a Baby",
                (x, y - 10),
                cv2.FONT_HERSHEY_SIMPLEX,
                0.9,
                (0, 0, 255),
                2
            )
            continue

        # ===============================
        # EMOTION DETECTION (48x48)
        # ===============================
        face_gray = gray[y:y+h, x:x+w]
        face_gray = cv2.resize(face_gray, (48, 48))
        face_gray = face_gray.astype("float32") / 255.0
        face_gray = np.expand_dims(face_gray, axis=-1)
        face_gray = np.expand_dims(face_gray, axis=0)

        emotion_preds = emotion_model.predict(face_gray, verbose=0)
        confidence = float(np.max(emotion_preds))
        emotion = emotion_labels[np.argmax(emotion_preds)]

        # Smooth emotion label over last few frames
        emotion_queue.append(emotion)
        smoothed_emotion = max(set(emotion_queue), key=emotion_queue.count)

        # Only refresh suggestions when the visible emotion changes
        if smoothed_emotion != last_display_emotion:
            last_display_emotion = smoothed_emotion
            last_display_suggestions = get_visual_suggestions(smoothed_emotion, confidence)

            print(f"\n👶 Detected emotion (video): {smoothed_emotion} (conf {confidence:.2f})")
            print("💡 Suggestions:")
            for s in last_display_suggestions:
                print("•", s)

        cv2.rectangle(frame, (x, y), (x+w, y+h), (0, 255, 0), 2)
        cv2.putText(
            frame,
            f"{smoothed_emotion} ({confidence:.2f})",
            (x, y - 10),
            cv2.FONT_HERSHEY_SIMPLEX,
            0.9,
            (0, 255, 0),
            2
        )

    # Overlay the top suggestion text on the frame (if any)
    if last_display_suggestions:
        overlay_text = last_display_suggestions[0]
        cv2.putText(
            frame,
            overlay_text,
            (10, 30),
            cv2.FONT_HERSHEY_SIMPLEX,
            0.7,
            (255, 255, 255),
            2,
            cv2.LINE_AA
        )

    cv2.imshow("CrySense Baby Emotion AI", frame)

    if cv2.waitKey(1) & 0xFF == ord('q'):
        break

cap.release()
cv2.destroyAllWindows()