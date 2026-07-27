from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from core.database import client

from auth.auth_routes import router as auth_router
from baby.baby_routes import router as baby_router
from cry.cry_routes import router as cry_router
from vision.vision_routes import router as vision_router

app = FastAPI(title="CrySense AI Backend")

# ================= CORS =================
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ================= ROUTES =================
# 🔥 IMPORTANT: prefix sirf auth me hai
app.include_router(auth_router, prefix="/auth", tags=["Auth"])

# ❌ baby me prefix yaha mat do (already baby_routes.py me hai)
app.include_router(baby_router)

# Agar cry_routes.py me prefix defined hai toh yaha mat do
app.include_router(cry_router)

# Agar vision_routes.py me prefix defined hai toh yaha mat do
app.include_router(vision_router)

# ================= STARTUP =================
@app.on_event("startup")
def startup():
    try:
        client.admin.command("ping")
        print("✅ MongoDB connected successfully")
    except Exception as e:
        print("❌ MongoDB connection failed:", e)

# ================= SHUTDOWN =================
@app.on_event("shutdown")
def shutdown():
    client.close()
    print("🔴 MongoDB disconnected")