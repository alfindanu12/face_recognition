import os
import io
import json
import base64
import numpy as np
from typing import Optional
from datetime import datetime

import cv2
import face_recognition
from PIL import Image

from fastapi import FastAPI, File, UploadFile, Form, HTTPException, Depends
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel

from database import get_db, engine, Base
from models import User, FaceEncoding
from sqlalchemy.orm import Session

# ── App setup ────────────────────────────────────────────────────────────────
Base.metadata.create_all(bind=engine)

app = FastAPI(
    title="Face Recognition API",
    description="End-to-end face recognition system using OpenCV + face_recognition",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Helpers ───────────────────────────────────────────────────────────────────

CONFIDENCE_THRESHOLD = 0.55   # lower distance = more similar; 0.6 is face_recognition default


def decode_image(file_bytes: bytes) -> np.ndarray:
    """Decode uploaded image bytes → RGB numpy array."""
    nparr = np.frombuffer(file_bytes, np.uint8)
    img_bgr = cv2.imdecode(nparr, cv2.IMREAD_COLOR)
    if img_bgr is None:
        raise HTTPException(status_code=400, detail="Cannot decode image. Send a valid JPEG/PNG.")
    img_rgb = cv2.cvtColor(img_bgr, cv2.COLOR_BGR2RGB)
    return img_rgb


def extract_encoding(img_rgb: np.ndarray) -> list[float]:
    """Extract the 128-d face encoding from an RGB image.
    Returns the encoding of the *largest* detected face.
    Raises HTTPException if no face found.
    """
    face_locations = face_recognition.face_locations(img_rgb, model="hog")
    if not face_locations:
        raise HTTPException(status_code=422, detail="No face detected in the image.")

    # pick the largest bounding-box face
    def area(loc):
        top, right, bottom, left = loc
        return (bottom - top) * (right - left)

    face_locations = sorted(face_locations, key=area, reverse=True)
    encodings = face_recognition.face_encodings(img_rgb, [face_locations[0]])
    return encodings[0].tolist()


# ── Schemas ───────────────────────────────────────────────────────────────────

class RegisterResponse(BaseModel):
    status: str
    message: str
    user_id: int
    name: str


class RecognizeResponse(BaseModel):
    status: str
    recognized: bool
    user_id: Optional[int] = None
    name: Optional[str] = None
    email: Optional[str] = None
    confidence: Optional[float] = None   # 0.0–1.0 (higher = more confident)
    message: str


# ── Routes ────────────────────────────────────────────────────────────────────

@app.get("/", tags=["Health"])
def root():
    return {"status": "ok", "message": "Face Recognition API is running 🚀"}


@app.get("/health", tags=["Health"])
def health():
    return {"status": "healthy", "timestamp": datetime.utcnow().isoformat()}


@app.get("/users", tags=["Users"])
def list_users(db: Session = Depends(get_db)):
    """List all registered users (without encodings)."""
    users = db.query(User).all()
    return {
        "total": len(users),
        "users": [
            {
                "id": u.id,
                "name": u.name,
                "email": u.email,
                "created_at": u.created_at.isoformat(),
            }
            for u in users
        ],
    }


@app.post("/register", response_model=RegisterResponse, tags=["Face Recognition"])
async def register_face(
    name: str = Form(..., description="Full name of the user"),
    email: str = Form(..., description="Email address of the user"),
    image: UploadFile = File(..., description="Face photo (JPEG or PNG)"),
    db: Session = Depends(get_db),
):
    """
    Register a new user with their face.

    - Accepts a multipart/form-data POST with `name`, `email`, and `image`.
    - Extracts the 128-d face encoding using face_recognition.
    - Stores the user and encoding in MySQL.
    """
    # ── read & validate image ─────────────────────────────────
    raw = await image.read()
    if len(raw) == 0:
        raise HTTPException(status_code=400, detail="Empty image file.")

    img_rgb = decode_image(raw)
    encoding = extract_encoding(img_rgb)   # raises 422 if no face

    # ── persist to DB ─────────────────────────────────────────
    # Check for duplicate email
    existing = db.query(User).filter(User.email == email).first()
    if existing:
        raise HTTPException(
            status_code=409,
            detail=f"Email '{email}' is already registered (user_id={existing.id}).",
        )

    user = User(name=name, email=email)
    db.add(user)
    db.flush()   # get user.id without committing yet

    face_enc = FaceEncoding(
        user_id=user.id,
        encoding=json.dumps(encoding),
    )
    db.add(face_enc)
    db.commit()
    db.refresh(user)

    return RegisterResponse(
        status="success",
        message=f"Face registered successfully for {name}.",
        user_id=user.id,
        name=user.name,
    )


@app.post("/recognize", response_model=RecognizeResponse, tags=["Face Recognition"])
async def recognize_face(
    image: UploadFile = File(..., description="Face photo to identify (JPEG or PNG)"),
    db: Session = Depends(get_db),
):
    """
    Identify a face against all registered users.

    - Returns the best match (lowest L2 distance) if it is within the threshold.
    - `confidence` is mapped from distance → 0.0–1.0 (1.0 = perfect match).
    """
    raw = await image.read()
    if len(raw) == 0:
        raise HTTPException(status_code=400, detail="Empty image file.")

    img_rgb = decode_image(raw)
    query_encoding = np.array(extract_encoding(img_rgb))

    # ── load all face encodings from DB ───────────────────────
    all_encodings = db.query(FaceEncoding).all()
    if not all_encodings:
        return RecognizeResponse(
            status="success",
            recognized=False,
            message="No registered faces found in the database.",
        )

    known_encodings = []
    known_ids = []
    for row in all_encodings:
        enc = np.array(json.loads(row.encoding))
        known_encodings.append(enc)
        known_ids.append(row.user_id)

    # ── compare ───────────────────────────────────────────────
    distances = face_recognition.face_distance(known_encodings, query_encoding)
    best_idx = int(np.argmin(distances))
    best_distance = float(distances[best_idx])

    if best_distance > CONFIDENCE_THRESHOLD:
        return RecognizeResponse(
            status="success",
            recognized=False,
            confidence=round(1.0 - best_distance, 4),
            message="Face not recognized. No match found above the confidence threshold.",
        )

    matched_user_id = known_ids[best_idx]
    user = db.query(User).filter(User.id == matched_user_id).first()
    confidence = round(1.0 - best_distance, 4)

    return RecognizeResponse(
        status="success",
        recognized=True,
        user_id=user.id,
        name=user.name,
        email=user.email,
        confidence=confidence,
        message=f"Face recognized as {user.name} with {confidence*100:.1f}% confidence.",
    )


@app.delete("/users/{user_id}", tags=["Users"])
def delete_user(user_id: int, db: Session = Depends(get_db)):
    """Remove a user and their face encodings from the database."""
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found.")
    db.query(FaceEncoding).filter(FaceEncoding.user_id == user_id).delete()
    db.delete(user)
    db.commit()
    return {"status": "success", "message": f"User {user_id} deleted."}
