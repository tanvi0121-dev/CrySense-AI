from fastapi import APIRouter, HTTPException
from core.database import db
from datetime import datetime
from .auth_utils import (
    hash_password,
    verify_password,
    create_access_token,
    create_refresh_token
)
from .auth_models import (
    UserCreate,
    UserLogin,
    TokenResponse
)

router = APIRouter(tags=["Auth"])


# ================= REGISTER =================
@router.post("/register")
def register(user: UserCreate):

    email = user.email.lower().strip()

    existing = db.users.find_one({"email": email})
    if existing:
        raise HTTPException(status_code=400, detail="User already exists")

    hashed_password = hash_password(user.password)

    db.users.insert_one({
        "email": email,
        "password": hashed_password,
        "created_at": datetime.utcnow(),
        "is_active": True
    })

    return {"message": "User registered successfully"}


# ================= LOGIN =================
@router.post("/login", response_model=TokenResponse)
def login(user: UserLogin):

    email = user.email.lower().strip()

    db_user = db.users.find_one({"email": email})

    if db_user is None:
        raise HTTPException(status_code=401, detail="Invalid email or password")

    if not verify_password(user.password, db_user["password"]):
        raise HTTPException(status_code=401, detail="Invalid email or password")

    access_token = create_access_token({"sub": email})
    refresh_token = create_refresh_token({"sub": email})

    return {
        "access_token": access_token,
        "refresh_token": refresh_token,
        "token_type": "bearer"
    }