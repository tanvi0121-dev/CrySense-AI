import os
import sys
from collections import Counter
import csv
from datetime import datetime

import cv2
import numpy as np
import pickle
from tensorflow.keras.models import load_model

from ..suggestions.baby_suggestions import get_baby_suggestions


# ===============================
# MODEL LOADING (SAFE ABSOLUTE PATH)
# ===============================

BASE_DIR = os.path.dirname(os.path.abspath(__file__))

BABY_MODEL_PATH = os.path.join(BASE_DIR, "baby_classifier.keras")
EMOTION_MODEL_PATH = os.path.join(BASE_DIR, "baby_emotion_model.keras")
EMOTION_LABELS_PATH = os.path.join(BASE_DIR, "emotion_labels.pkl")


# Load once (IMPORTANT for FastAPI performance)
baby_model = None
emotion_model = None
emotion_labels = None


def load_models():
    global baby_model, emotion_model, emotion_labels

    if baby_model is not None:
        return baby_model, emotion_model, emotion_labels

    if not os.path.exists(BABY_MODEL_PATH):
        raise FileNotFoundError(f"Baby classifier not found at {BABY_MODEL_PATH}")
    if not os.path.exists(EMOTION_MODEL_PATH):
        raise FileNotFoundError(f"Emotion model not found at {EMOTION_MODEL_PATH}")
    if not os.path.exists(EMOTION_LABELS_PATH):
        raise FileNotFoundError(f"Emotion labels not found at {EMOTION_LABELS_PATH}")

    baby_model = load_model(BABY_MODEL_PATH, compile=False, safe_mode=False)
    emotion_model = load_model(EMOTION_MODEL_PATH, compile=False, safe_mode=False)

    with open(EMOTION_LABELS_PATH, "rb") as f:
        label_dict = pickle.load(f)

    emotion_labels = list(label_dict.keys())

    return baby_model, emotion_model, emotion_labels


# ===============================
# SUGGESTIONS
# ===============================

def get_visual_suggestions(emotion, confidence):
    if emotion is None or not isinstance(emotion, str):
        emotion = "neutral"
    e = emotion.lower().strip()

    known_audio_emotions = {
        "discomfort", "hunger", "laugh",
        "pain", "scared", "tired",
    }

    if e in known_audio_emotions:
        base_suggestions = get_baby_suggestions(e)
    else:
        mapping = {
            "happy": [
                "Baby looks happy 😊",
                "Keep interacting gently and enjoy this moment.",
                "This is a good time for bonding and play.",
            ],
            "sad": [
                "Baby looks sad or close to crying.",
                "Check feeding, diaper, temperature and comfort.",
                "Hold baby close and speak softly.",
            ],
            "angry": [
                "Baby may feel frustrated or overstimulated.",
                "Try changing environment or activity.",
            ],
            "fear": [
                "Baby may be scared or startled.",
                "Reduce sudden noise or bright light.",
            ],
            "disgust": [
                "Baby reacting to unpleasant taste or smell.",
                "Check surroundings and feeding.",
            ],
            "neutral": [
                "Baby looks calm and neutral.",
                "Good time for gentle interaction.",
            ],
            "surprise": [
                "Baby looks surprised.",
                "Check for sudden movements or sound.",
            ],
        }

        base_suggestions = mapping.get(e, [
            "Observe baby calmly.",
            "Check basic needs.",
        ])

    if not isinstance(base_suggestions, list):
        base_suggestions = ["Observe baby calmly.", "Check basic needs."]

    if confidence < 0.5:
        return [
            "AI confidence is low. Please double-check baby condition.",
            *base_suggestions,
        ]

    return base_suggestions


# ===============================
# VIDEO ANALYSIS CONSTANTS
# ===============================
MIN_FRAME_CONFIDENCE = 0.35   # Ignore per-frame predictions below this (noise)
MIN_VALID_FRAMES = 5          # Need at least this many frames for reliable result
LOW_CONFIDENCE_THRESHOLD = 0.5  # Below this, report as low-confidence result


# ===============================
# MAIN VIDEO ANALYSIS
# ===============================

def analyze_video(video_path, sample_every=2):

    if not os.path.exists(video_path):
        raise FileNotFoundError(f"Video not found: {video_path}")

    baby_model, emotion_model, emotion_labels = load_models()
    n_emotions = len(emotion_labels)
    if n_emotions == 0:
        raise ValueError("Emotion labels are empty.")

    face_cascade = cv2.CascadeClassifier(
        cv2.data.haarcascades + "haarcascade_frontalface_default.xml"
    )

    cap = cv2.VideoCapture(video_path)

    if not cap.isOpened():
        raise RuntimeError("Could not open video file.")

    fps = cap.get(cv2.CAP_PROP_FPS) or 1.0
    frame_idx = 0
    emotion_events = []

    while True:
        ret, frame = cap.read()
        if not ret:
            break

        frame_idx += 1

        if sample_every > 1 and (frame_idx % sample_every != 0):
            continue

        gray = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
        gray = cv2.equalizeHist(gray)

        faces = face_cascade.detectMultiScale(
            gray,
            scaleFactor=1.2,
            minNeighbors=4,
            minSize=(40, 40),
        )

        if len(faces) == 0:
            continue

        faces = sorted(faces, key=lambda b: b[2] * b[3], reverse=True)
        (x, y, w, h) = faces[0]
        if w < 10 or h < 10:
            continue

        # Baby classifier
        face_color = frame[y : y + h, x : x + w]
        if face_color.size == 0:
            continue
        face_color = cv2.resize(face_color, (64, 64))
        face_color = face_color.astype("float32") / 255.0
        face_color = np.expand_dims(face_color, axis=0)

        baby_pred = float(baby_model.predict(face_color, verbose=0)[0][0])
        if baby_pred < 0.5:
            continue

        # Emotion classifier
        face_gray = gray[y : y + h, x : x + w]
        face_gray = cv2.resize(face_gray, (48, 48))
        face_gray = face_gray.astype("float32") / 255.0
        face_gray = np.expand_dims(face_gray, axis=-1)
        face_gray = np.expand_dims(face_gray, axis=0)

        emotion_preds = emotion_model.predict(face_gray, verbose=0)
        confidence = float(np.max(emotion_preds))
        if np.isnan(confidence):
            confidence = 0.0
        confidence = max(0.0, min(1.0, confidence))

        # Only count frames where model is reasonably confident
        if confidence < MIN_FRAME_CONFIDENCE:
            continue

        idx = int(np.argmax(emotion_preds))
        if idx < 0 or idx >= n_emotions:
            idx = 0
        emotion = emotion_labels[idx]
        emotion = str(emotion).strip() if emotion is not None else "neutral"

        time_sec = frame_idx / fps
        emotion_events.append((time_sec, emotion, confidence))

    cap.release()

    if not emotion_events:
        return {
            "baby_detected": False,
            "summary": "No baby face detected in the video.",
            "suggestions": [
                "Ensure baby's face is clearly visible and well lit.",
                "Record in a quiet environment with front camera.",
                "Keep the camera steady for a few seconds.",
            ],
        }

    if len(emotion_events) < MIN_VALID_FRAMES:
        return {
            "baby_detected": True,
            "summary": "Not enough clear frames to analyze. Please record a longer video with baby's face clearly visible.",
            "suggestions": [
                "Record at least 3–5 seconds with baby facing the camera.",
                "Use good lighting and keep the camera steady.",
            ],
        }

    emotions = [e for (_, e, _) in emotion_events]
    confidences = [c for (_, _, c) in emotion_events]

    counts = Counter(emotions)
    total_events = len(emotion_events)

    dominant_emotion, dominant_count = counts.most_common(1)[0]
    dominant_fraction = dominant_count / total_events
    avg_conf = sum(confidences) / len(confidences)
    avg_conf = max(0.0, min(1.0, avg_conf))

    suggestions = get_visual_suggestions(dominant_emotion, avg_conf)
    if not isinstance(suggestions, list):
        suggestions = ["Observe baby calmly.", "Check basic needs."]

    if avg_conf < LOW_CONFIDENCE_THRESHOLD:
        summary = (
            f"Baby may have shown '{dominant_emotion}' (low confidence {avg_conf:.2f}). "
            "For a more accurate result, record again with better lighting and a clear view of baby's face."
        )
    else:
        summary = (
            f"Baby mostly showed '{dominant_emotion}' emotion "
            f"({dominant_fraction * 100:.1f}% of frames, "
            f"confidence {avg_conf:.2f})."
        )

    return {
        "baby_detected": True,
        "dominant_emotion": dominant_emotion,
        "dominant_confidence": round(avg_conf, 2),
        "summary": summary,
        "suggestions": suggestions,
    }


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python analyze_video.py <video_path>")
        sys.exit(1)

    report = analyze_video(sys.argv[1])
    print(report)