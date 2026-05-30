from .health import router as health_router
from .predict import router as predict_router
from .explain import router as explain_router
from .auth import router as auth_router

__all__ = ["health_router", "predict_router", "explain_router", "auth_router"]
