import librosa
import numpy as np

MAX_PAD_LEN = 130
DURATION = 3
N_MFCC = 40
# Fixed sample rate for consistent MFCC features (matches common cry datasets)
SR = 22050


def prepare_input(audio_path):
    """Prepare model input with consistent sample rate for accurate predictions."""
    try:
        y, sr = librosa.load(audio_path, sr=SR, duration=DURATION)
    except Exception:
        return None
    if y is None or len(y) == 0:
        return None

    mfcc = librosa.feature.mfcc(
        y=y,
        sr=sr,
        n_mfcc=N_MFCC
    )

    if mfcc.shape[1] < MAX_PAD_LEN:
        pad_width = MAX_PAD_LEN - mfcc.shape[1]
        mfcc = np.pad(mfcc, ((0, 0), (0, pad_width)), mode='constant')
    else:
        mfcc = mfcc[:, :MAX_PAD_LEN]

    mfcc = np.transpose(mfcc, (1, 0))
    X = np.expand_dims(mfcc, axis=0)

    return X


def get_cry_intensity(audio_path):
    try:
        y, sr = librosa.load(audio_path, sr=SR, duration=3)
    except Exception:
        return "Unknown"
    if y is None or len(y) == 0:
        return "Unknown"

    rms = np.mean(librosa.feature.rms(y=y))
    zcr = np.mean(librosa.feature.zero_crossing_rate(y=y))
    # Guard against NaN or invalid values
    if np.isnan(rms):
        rms = 0.0
    if np.isnan(zcr):
        zcr = 0.0

    score = float((rms * 100) + (zcr * 10))

    if score < 3:
        return "Low"
    elif score < 6:
        return "Medium"
    else:
        return "High"


def auto_alert_system(emotion, intensity, confidence):
    if emotion is None or not isinstance(emotion, str):
        emotion = "unknown"
    emotion = emotion.lower().strip()

    # Confidence-aware messaging
    if confidence < 0.5:
        if intensity == "High":
            return (
                "🚨 High cry level detected, but the AI is not very sure about the reason. "
                "Check the baby immediately and verify feeding, diaper, temperature, and comfort."
            )
        return (
            "ℹ Prediction is not very confident. "
            "Please monitor the baby and check basic needs like feeding, diaper, temperature, and comfort."
        )

    if intensity == "High":
        return "🚨 HIGH CRY LEVEL – Check baby immediately!"

    elif intensity == "Medium":
        return f"⚠ Baby may be experiencing {emotion}"

    elif intensity == "Low":
        if emotion == "laugh":
            return "😊 Baby seems happy"
        return "ℹ Monitor baby condition"

    return "ℹ Status unclear"