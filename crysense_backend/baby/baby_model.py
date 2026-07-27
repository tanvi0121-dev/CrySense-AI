# crysense_backend/baby/baby_model.py
from pydantic import BaseModel
from datetime import date

class BabyCreate(BaseModel):
    name: str
    dob: date
    gender: str
    weight: float
