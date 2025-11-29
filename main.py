from datetime import datetime
from typing import Optional, List
from fastapi import FastAPI, Depends, HTTPException, UploadFile, File, Form
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from sqlalchemy import (
    create_engine, Column, Integer, String,
    TIMESTAMP, ForeignKey, DECIMAL
)
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker, relationship, Session
from pydantic import BaseModel, ConfigDict
import hashlib
import requests
import shutil
import os

# ------------------------------------------------------------------------------
# CONFIGURACIÓN GENERAL
# ------------------------------------------------------------------------------

DATABASE_URL = "mysql+pymysql://root:Lunablanca14@localhost/db_gmartin_dapps"

engine = create_engine(DATABASE_URL, pool_pre_ping=True)
SessionLocal = sessionmaker(bind=engine)
Base = declarative_base()

app = FastAPI()

# CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Carpeta de uploads
app.mount("/uploads", StaticFiles(directory="uploads"), name="uploads")


# ------------------------------------------------------------------------------
# MODELOS SQLALCHEMY
# ------------------------------------------------------------------------------

# USUARIOS
class User(Base):
    __tablename__ = "P9_users"
    user_id = Column(Integer, primary_key=True, index=True)
    username = Column(String(50), unique=True, nullable=False)
    password_hash = Column(String(255), nullable=False)
    full_name = Column(String(100))
    created_at = Column(TIMESTAMP, default=datetime.utcnow)


# ASISTENCIA GPS
class Attendance(Base):
    __tablename__ = "P9_attendance"
    attendance_id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("P9_users.user_id"))
    latitude = Column(DECIMAL(10, 8), nullable=False)
    longitude = Column(DECIMAL(11, 8), nullable=False)
    address = Column(String(255))
    registered_at = Column(TIMESTAMP, default=datetime.utcnow)
    user = relationship("User")


# FOTOS
class Foto(Base):
    __tablename__ = "p10_fotos"
    id = Column(Integer, primary_key=True, index=True)
    descripcion = Column(String(255), nullable=False)
    ruta_foto = Column(String(255), nullable=False)
    fecha = Column(TIMESTAMP, default=datetime.utcnow)


Base.metadata.create_all(bind=engine)


# ------------------------------------------------------------------------------
# MODELOS Pydantic
# ------------------------------------------------------------------------------

class RegisterModel(BaseModel):
    username: str
    password: str
    full_name: str


class LoginModel(BaseModel):
    username: str
    password: str


class AttendanceModel(BaseModel):
    user_id: int
    latitude: float
    longitude: float


class FotoSchema(BaseModel):
    id: int
    descripcion: str
    ruta_foto: str
    fecha: Optional[datetime]

    model_config = ConfigDict(from_attributes=True)


# ------------------------------------------------------------------------------
# DEPENDENCIA DB
# ------------------------------------------------------------------------------

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


# ------------------------------------------------------------------------------
# FUNCIONES AUXILIARES
# ------------------------------------------------------------------------------

def md5_hash(password: str) -> str:
    return hashlib.md5(password.encode()).hexdigest()


# ------------------------------------------------------------------------------
# ENDPOINTS - USUARIOS
# ------------------------------------------------------------------------------

@app.post("/register/")
def register(data: RegisterModel, db: Session = Depends(get_db)):
    hashed_pw = md5_hash(data.password)
    user = User(
        username=data.username,
        password_hash=hashed_pw,
        full_name=data.full_name
    )
    db.add(user)
    db.commit()
    db.refresh(user)
    return {
        "status": "ok",
        "message": "Usuario registrado exitosamente",
        "user_id": user.user_id
    }


@app.post("/login/")
def login(data: LoginModel, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.username == data.username).first()
    if not user or user.password_hash != md5_hash(data.password):
        raise HTTPException(status_code=400, detail="Credenciales inválidas")

    return {
        "status": "ok",
        "message": "Login exitoso",
        "user_id": user.user_id
    }


# ------------------------------------------------------------------------------
# ENDPOINTS - ASISTENCIA GPS
# ------------------------------------------------------------------------------

@app.post("/attendance/")
def attendance(data: AttendanceModel, db: Session = Depends(get_db)):
    try:
        url = f"https://nominatim.openstreetmap.org/reverse?format=json&lat={data.latitude}&lon={data.longitude}"
        headers = {"User-Agent": "FastAPIApp/1.0"}
        response = requests.get(url, headers=headers)

        if response.status_code == 200:
            address = response.json().get("display_name", "Dirección no disponible")
        else:
            address = "Error al obtener dirección"

        record = Attendance(
            user_id=data.user_id,
            latitude=data.latitude,
            longitude=data.longitude,
            address=address,
        )

        db.add(record)
        db.commit()
        db.refresh(record)

        return {
            "msg": "Registro guardado",
            "attendance_id": record.attendance_id,
            "address": address,
        }

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@app.get("/attendance/{user_id}")
def attendance_history(user_id: int, db: Session = Depends(get_db)):
    registros = db.query(Attendance).filter(Attendance.user_id == user_id).all()
    return registros


# ------------------------------------------------------------------------------
# ENDPOINTS - FOTOS
# ------------------------------------------------------------------------------

@app.post("/fotos/")
async def subir_foto(descripcion: str = Form(...), file: UploadFile = File(...)):
    db = SessionLocal()
    try:
        os.makedirs("uploads", exist_ok=True)
        ruta = f"uploads/{file.filename}"

        with open(ruta, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)

        nueva_foto = Foto(descripcion=descripcion, ruta_foto=ruta)
        db.add(nueva_foto)
        db.commit()
        db.refresh(nueva_foto)

        return {
            "mensaje": "Foto subida correctamente",
            "foto": FotoSchema.model_validate(nueva_foto)
        }

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

    finally:
        db.close()


@app.get("/fotos/", response_model=List[FotoSchema])
def listar_fotos():
    db = SessionLocal()
    try:
        fotos = db.query(Foto).all()
        return [FotoSchema.model_validate(f) for f in fotos]
    finally:
        db.close()
