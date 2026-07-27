# crysense_backend/baby/baby_routes.py

from fastapi import APIRouter, Depends, HTTPException
from core.database import client
from auth.auth_utils import verify_token
from baby.baby_model import BabyCreate
from datetime import datetime, time
from bson import ObjectId

router = APIRouter(prefix="/baby", tags=["Baby"])

# 🔹 CREATE BABY
@router.post("/create")
def create_baby(data: BabyCreate, email: str = Depends(verify_token)):

    baby_doc = {
        "user_email": email,
        "name": data.name,
        "dob": datetime.combine(data.dob, time.min),
        "gender": data.gender,
        "weight": data.weight
    }

    result = client.crysense.babies.insert_one(baby_doc)

    return {
        "message": "Baby profile created",
        "baby_id": str(result.inserted_id)
    }


# 🔹 LIST BABIES
@router.get("/list")
def list_babies(user_email: str = Depends(verify_token)):
    babies = list(client.crysense.babies.find({"user_email": user_email}))

    for baby in babies:
        baby["_id"] = str(baby["_id"])
        baby["dob"] = baby["dob"].strftime("%Y-%m-%d")

    return babies


# 🔹 GET SINGLE BABY
@router.get("/{baby_id}")
def get_baby(baby_id: str, user_email: str = Depends(verify_token)):

    baby = client.crysense.babies.find_one({
        "_id": ObjectId(baby_id),
        "user_email": user_email
    })

    if not baby:
        raise HTTPException(status_code=404, detail="Baby not found")

    baby["_id"] = str(baby["_id"])
    baby["dob"] = baby["dob"].strftime("%Y-%m-%d")

    return baby


# 🔹 UPDATE BABY
@router.put("/{baby_id}")
def update_baby(baby_id: str, baby: BabyCreate, user_email: str = Depends(verify_token)):

    baby_dict = baby.dict()
    baby_dict["dob"] = datetime.combine(baby.dob, time.min)

    result = client.crysense.babies.update_one(
        {"_id": ObjectId(baby_id), "user_email": user_email},
        {"$set": baby_dict},
    )

    if result.matched_count == 0:
        raise HTTPException(status_code=404, detail="Baby not found")

    return {"message": "Baby profile updated"}


# 🔹 DELETE BABY
@router.delete("/{baby_id}")
def delete_baby(baby_id: str, user_email: str = Depends(verify_token)):

    result = client.crysense.babies.delete_one({
        "_id": ObjectId(baby_id),
        "user_email": user_email
    })

    if result.deleted_count == 0:
        raise HTTPException(status_code=404, detail="Baby not found")

    return {"message": "Baby deleted"}