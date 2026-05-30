import torch
import numpy as np
from app.utils.logger import get_logger

logger = get_logger(__name__)


@torch.no_grad()
def run_resnet(image_tensor: torch.Tensor, resnet_model) -> torch.Tensor:
    """
    Extract CNN feature vector from MRI image.
    Returns: (1, 512) feature tensor
    """
    resnet_model.eval()
    features = resnet_model(image_tensor)
    logger.debug(f"CNN features shape: {features.shape}")
    return features


def run_mlp(tabular_tensor: torch.Tensor, mlp_model) -> torch.Tensor:
    """
    Run sklearn MLP and return probability tensor.
    Returns: (1, 4) probability tensor
    """
    if mlp_model is None:
        # Fallback: uniform probs
        return torch.ones(1, 4) / 4

    arr = tabular_tensor.numpy()
    proba = mlp_model.predict_proba(arr).astype(np.float32)  # (1, 4)
    return torch.tensor(proba, dtype=torch.float32)
