from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager
from app.api import api_router
from app.utils import get_logger
from app.core import get_models
logger = get_logger(__name__)


@asynccontextmanager
async def lifespan(app: FastAPI):
    logger.info("🚀 Clara AI Backend starting up...")
    get_models()
    logger.info("✅ All models loaded successfully")
    yield
    logger.info("🛑 Clara AI Backend shutting down...")


app = FastAPI(
    title="Clara AI - Alzheimer Detection API",
    description="Multimodal AI system for Alzheimer's disease detection using MRI + Clinical Data",
    version="1.0.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(api_router, prefix="/api/v1")


@app.get("/")
async def root():
    return {
        "message": "Clara AI - Alzheimer Detection System",
        "version": "1.0.0",
        "status": "running",
    }
