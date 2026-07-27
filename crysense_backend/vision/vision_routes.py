from fastapi import APIRouter, UploadFile, File, HTTPException
import shutil
import os
import uuid
from datetime import datetime
from .face_emotion_model.analyze_video import analyze_video

router = APIRouter()

UPLOAD_DIR = "temp_videos"
os.makedirs(UPLOAD_DIR, exist_ok=True)


@router.post("/analyze-video")
async def analyze_video_api(file: UploadFile = File(...)):

    unique_name = f"{uuid.uuid4()}.mp4"
    file_path = os.path.join(UPLOAD_DIR, unique_name)

    try:
        with open(file_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)

        if os.path.getsize(file_path) == 0:
            raise HTTPException(status_code=400, detail="Video file is empty. Please upload a valid video.")

        report = analyze_video(file_path)

        # ---------------- TIME BASED VARIATION ----------------
        hour = datetime.now().hour

        if hour < 12:
            extra = "Good morning bonding time ☀"
        elif hour < 18:
            extra = "Afternoon bonding time 🌤"
        else:
            extra = "Evening cuddle moment 🌙"

        # Add to suggestions list safely
        if isinstance(report, dict) and "suggestions" in report:
            if isinstance(report["suggestions"], list):
                report["suggestions"].append(extra)

        return report

    except HTTPException:
        raise
    except FileNotFoundError as e:
        raise HTTPException(status_code=400, detail="Video file could not be processed.")
    except ValueError as e:
        raise HTTPException(status_code=500, detail="Video model configuration error.")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Video analysis failed: {str(e)}")
    finally:
        if os.path.exists(file_path):
            os.remove(file_path)