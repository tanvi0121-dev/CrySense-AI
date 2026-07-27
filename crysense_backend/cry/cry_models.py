from pydantic import BaseModel
from typing import Optional
from datetime import datetime


class CryCreate(BaseModel):
    baby_id: str
    cry_type: Optional[str] = "Unknown"


class CrySummary(BaseModel):
    total_cries: int
    most_common: Optional[str]
    last_time: Optional[str]
