from fastapi import APIRouter
from app.core import get_models

router = APIRouter()


@router.get("/")
async def health_check():
    models = get_models()
    return {
        "status": "healthy",
        "models_loaded": {
            "resnet18": models.get("resnet") is not None,
            "mlp": models.get("mlp") is not None,
            "fusion": models.get("fusion") is not None,
            "scaler": models.get("scaler") is not None,
            "feature_columns": models.get("feature_columns") is not None,
        },
    }
