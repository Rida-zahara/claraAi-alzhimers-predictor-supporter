from pydantic_settings import BaseSettings
from pathlib import Path


class Settings(BaseSettings):
    APP_NAME: str = "Clara AI"
    DEBUG: bool = False
    API_PREFIX: str = "/api/v1"

    # Paths
    BASE_DIR: Path = Path(__file__).resolve().parent.parent
    MODELS_DIR: Path = BASE_DIR / "models"
    UPLOADS_DIR: Path = BASE_DIR / "uploads"
    SHAP_DIR: Path = BASE_DIR / "shap"

    # Model filenames
    RESNET_MODEL: str = "best_resnet18.pth"
    FUSION_MODEL: str = "fusion_model (3).pth"
    MLP_MODEL: str = "mlp_improved_model.pkl"
    MLP_SCALER: str = "mlp_improved_scaler.pkl"
    FEATURE_COLUMNS: str = "feature_columns.pkl"

    # Image settings
    IMAGE_SIZE: int = 224
    IMAGE_MEAN: list = [0.485, 0.456, 0.406]
    IMAGE_STD: list = [0.229, 0.224, 0.225]

    # Alzheimer classes
    CLASSES: list = [
        "Non Demented",
        "Very Mild Demented",
        "Mild Demented",
        "Moderate Demented",
    ]

    FUSION_CLASSES: list = [
        "Non Demented",
        "Demented",
    ]

    class Config:
        env_file = ".env"
        case_sensitive = True


settings = Settings()
