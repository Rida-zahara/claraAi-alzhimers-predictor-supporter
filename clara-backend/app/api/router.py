from fastapi import APIRouter
from app.api.routes import health_router, predict_router, explain_router, auth_router

api_router = APIRouter()
api_router.include_router(health_router, prefix="/health", tags=["Health"])
api_router.include_router(predict_router, prefix="/predict", tags=["Prediction"])
api_router.include_router(explain_router, prefix="/explain", tags=["Explainability"])
api_router.include_router(auth_router, prefix="/auth", tags=["Authentication"])
