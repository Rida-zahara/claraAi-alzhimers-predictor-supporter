import numpy as np
import torch
from PIL import Image
from torchvision import transforms
from app.config import settings
from app.utils.logger import get_logger

logger = get_logger(__name__)

_image_transform = transforms.Compose([
    transforms.Resize((settings.IMAGE_SIZE, settings.IMAGE_SIZE)),
    transforms.ToTensor(),
    transforms.Normalize(mean=settings.IMAGE_MEAN, std=settings.IMAGE_STD),
])


def preprocess_image(image_path: str) -> torch.Tensor:
    """
    Load and preprocess MRI image for ResNet18.
    Returns: (1, 3, 224, 224) tensor
    """
    image = Image.open(image_path).convert("RGB")
    tensor = _image_transform(image)
    return tensor.unsqueeze(0)  # Add batch dim


def preprocess_tabular(
    clinical_data: dict, scaler, feature_columns: list
) -> torch.Tensor:
    """
    Arrange clinical data by feature_columns order, scale, convert to tensor.
    Returns: (1, n_features) tensor
    """
    # Build feature array in correct order
    row = []
    for col in feature_columns:
        val = clinical_data.get(col, 0.0)
        row.append(float(val) if val is not None else 0.0)

    arr = np.array(row, dtype=np.float32).reshape(1, -1)

    if scaler is not None:
        arr = scaler.transform(arr).astype(np.float32)

    return torch.tensor(arr, dtype=torch.float32)
