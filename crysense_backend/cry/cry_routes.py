from fastapi import APIRouter, Depends, HTTPException, UploadFile, File, Form
from datetime import datetime
from core.database import client
from auth.auth_utils import verify_token
from cry.cry_models import CryCreate
from collections import Counter
import os
import shutil
import uuid

from cry.model.predict import predict_from_audio

router = APIRouter(prefix="/cry", tags=["Cry"])

UPLOAD_DIR = "temp_audio"
os.makedirs(UPLOAD_DIR, exist_ok=True)


# ================= CREATE CRY =================
@router.post("/create")
def create_cry(data: CryCreate, email: str = Depends(verify_token)):

    cry_doc = {
        "user_email": email,
        "baby_id": data.baby_id,
        "cry_type": data.cry_type,
        "timestamp": datetime.utcnow()
    }

    client.crysense.cries.insert_one(cry_doc)

    return {"message": "Cry recorded successfully"}


# ================= ANALYZE AUDIO =================
@router.post("/analyze-audio")
async def analyze_audio(
    baby_id: str = Form(...),
    file: UploadFile = File(...),
    email: str = Depends(verify_token)
):
    try:
        # 🔹 Unique filename
        unique_filename = f"{uuid.uuid4()}.wav"
        file_path = os.path.join(UPLOAD_DIR, unique_filename)

        # 🔹 Save uploaded file
        with open(file_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)

        # 🔹 Run prediction
        result = predict_from_audio(file_path)

        # 🔹 Delete temp file
        if os.path.exists(file_path):
            os.remove(file_path)

        # 🔥 FIX 1: If model returned None (short/silent audio)
        if result is None:
            raise HTTPException(
                status_code=400,
                detail="Audio too short or no sound detected. Please record at least 3 seconds."
            )

        # 🔥 FIX 2: If model returned error dictionary
        if isinstance(result, dict) and "error" in result:
            raise HTTPException(status_code=400, detail=result["error"])

        # 🔹 Save cry record
        cry_doc = {
            "user_email": email,
            "baby_id": baby_id,
            "cry_type": result.get("emotion"),
            "confidence": result.get("confidence"),
            "intensity": result.get("intensity"),
            "alert": result.get("alert"),
            "timestamp": datetime.utcnow()
        }

        client.crysense.cries.insert_one(cry_doc)

        return result

    except HTTPException:
        # 🔹 Let custom HTTP errors pass through
        raise

    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# ================= GET TODAY SUMMARY =================
@router.get("/today/{baby_id}")
def get_today_summary(baby_id: str, email: str = Depends(verify_token)):

    today_start = datetime.utcnow().replace(
        hour=0, minute=0, second=0, microsecond=0
    )

    cries = list(client.crysense.cries.find({
        "user_email": email,
        "baby_id": baby_id,
        "timestamp": {"$gte": today_start}
    }))

    if not cries:
        return {
            "total_cries": 0,
            "most_common": None,
            "last_time": None
        }

    total = len(cries)

    cry_types = [c.get("cry_type", "unknown") for c in cries]
    most_common = Counter(cry_types).most_common(1)[0][0]

    last_time = max(cries, key=lambda x: x["timestamp"])["timestamp"]

    return {
        "total_cries": total,
        "most_common": most_common,
        "last_time": last_time.isoformat()
    }