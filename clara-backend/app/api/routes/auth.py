from fastapi import APIRouter, HTTPException, Depends
from pydantic import BaseModel, EmailStr
import sqlite3
import hashlib
from typing import Optional
from app.config import settings

router = APIRouter()

# Simple Database setup
DB_PATH = settings.BASE_DIR / "clara_users.db"

def get_db():
    conn = sqlite3.connect(DB_PATH, check_same_thread=False)
    conn.row_factory = sqlite3.Row
    try:
        yield conn
    finally:
        conn.close()

def init_db():
    conn = sqlite3.connect(DB_PATH, check_same_thread=False)
    cursor = conn.cursor()
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT UNIQUE NOT NULL,
            password_hash TEXT NOT NULL,
            specialization TEXT,
            hospital TEXT
        )
    """)
    conn.commit()
    conn.close()

# Initialize DB on import
init_db()

class UserRegister(BaseModel):
    name: str
    email: EmailStr
    password: str
    specialization: Optional[str] = "Neurology"
    hospital: Optional[str] = "Medical Center"

class UserLogin(BaseModel):
    email: EmailStr
    password: str

@router.post("/register")
async def register(user: UserRegister, db: sqlite3.Connection = Depends(get_db)):
    cursor = db.cursor()
    # Check if user exists
    cursor.execute("SELECT id FROM users WHERE email = ?", (user.email,))
    if cursor.fetchone():
        raise HTTPException(status_code=400, detail="Email already registered")
    
    password_hash = hashlib.sha256(user.password.encode()).hexdigest()
    
    try:
        cursor.execute("""
            INSERT INTO users (name, email, password_hash, specialization, hospital)
            VALUES (?, ?, ?, ?, ?)
        """, (user.name, user.email, password_hash, user.specialization, user.hospital))
        db.commit()
        return {"status": "success", "message": "User registered successfully"}
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=f"Registration failed: {str(e)}")

@router.post("/login")
async def login(user: UserLogin, db: sqlite3.Connection = Depends(get_db)):
    cursor = db.cursor()
    password_hash = hashlib.sha256(user.password.encode()).hexdigest()
    
    cursor.execute("""
        SELECT name, email, specialization, hospital FROM users 
        WHERE email = ? AND password_hash = ?
    """, (user.email, password_hash))
    
    row = cursor.fetchone()
    if not row:
        raise HTTPException(status_code=401, detail="Invalid email or password")
    
    return {
        "status": "success",
        "data": {
            "name": row["name"],
            "email": row["email"],
            "specialization": row["specialization"],
            "hospital": row["hospital"],
            "token": "demo-token-" + row["email"] # Mock token
        }
    }
