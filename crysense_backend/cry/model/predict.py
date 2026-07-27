import os
import pickle
import numpy as np
import librosa
from tensorflow.keras.models import load_model

from .predict_utils import prepare_input, get_cry_intensity, auto_alert_system, SR
from .suggestions.baby_suggestions import get_baby_suggestions

BASE_DIR = os.path.dirname(os.path.abspath(__file__))

MODEL_PATH = os.path.join(BASE_DIR, "crysense_model.keras")
LABEL_ENCODER_PATH = os.path.join(BASE_DIR, "label_encoder.pkl")

print("Loading Cry Model...")
model = load_model(MODEL_PATH)

with open(LABEL_ENCODER_PATH, "rb") as f:
    label_encoder = pickle.load(f)


# 🔥 FINAL SMART PREDICTION FUNCTION
def predict_from_audio(audio_path: str):

    if not os.path.exists(audio_path):
        return {"error": "Audio file not found"}

    try:
        # 🔹 Load raw audio with fixed SR for consistent validation and features
        y, sr = librosa.load(audio_path, sr=SR)

        duration = len(y) / sr if sr and sr > 0 else 0

        # ===============================
        # 1️⃣ MINIMUM DURATION CHECK
        # ===============================
        if duration < 3:
            return {
                "error": "Audio too short. Please record at least 3 seconds."
            }

        # ===============================
        # 2️⃣ SILENCE CHECK (ENERGY BASED)
        # ===============================
        rms_energy = np.mean(librosa.feature.rms(y=y))

        if rms_energy < 0.005:
            return {
                "error": "No significant sound detected. Please record again."
            }

        # ===============================
        # 3️⃣ PREPARE MODEL INPUT
        # ===============================
        X = prepare_input(audio_path)

        if X is None:
            return {
                "error": "Audio processing failed. Please record again."
            }

        # ===============================
        # 4️⃣ MODEL PREDICTION
        # ===============================
        preds = model.predict(X, verbose=0)

        confidence = float(np.max(preds))
        # Clamp confidence to valid range for consistent API response
        confidence = max(0.0, min(1.0, confidence))
        if np.isnan(confidence):
            confidence = 0.0

        idx = int(np.argmax(preds, axis=1)[0])
        n_classes = len(label_encoder.classes_)
        if idx < 0 or idx >= n_classes:
            idx = 0

        label = label_encoder.inverse_transform([idx])[0]
        # Ensure label is always a string for API consistency
        label = str(label).strip() if label is not None else "uncertain"

        # ===============================
        # 5️⃣ CONFIDENCE FILTER
        # ===============================
        if confidence < 0.75:
            return {
                "emotion": "uncertain",
                "confidence": round(confidence, 2),
                "intensity": "Unknown",
                "alert": "Prediction confidence too low. Please record again clearly.",
                "suggestions": ["Record again in a quiet environment"]
            }

        # ===============================
        # 6️⃣ INTENSITY & ALERT
        # ===============================
        intensity = get_cry_intensity(audio_path)
        if intensity not in ("Low", "Medium", "High"):
            intensity = "Medium"
        alert = auto_alert_system(label, intensity, confidence)

        suggestions = get_baby_suggestions(label)
        if not isinstance(suggestions, list):
            suggestions = ["Keep observing baby calmly.", "Check basic needs."]

        return {
            "emotion": label,
            "confidence": round(confidence, 2),
            "intensity": intensity,
            "alert": alert,
            "suggestions": suggestions,
        }

    except Exception as e:
        return {"error": str(e)}