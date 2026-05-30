import torch
import torch.nn.functional as F
from app.config import settings
from app.utils.logger import get_logger

logger = get_logger(__name__)

RISK_THRESHOLDS = {
    "Non Demented": "Low",
    "Very Mild Demented": "Moderate",
    "Mild Demented": "High",
    "Moderate Demented": "Critical",
}


@torch.no_grad()
def run_fusion(
    cnn_features: torch.Tensor,
    tabular_features: torch.Tensor,
    fusion_model,
) -> dict:
    """
    Combine precomputed CNN features + Tabular features → final 4-stage Alzheimer prediction.
    """
    fusion_model.eval()
    
    # We pass features directly to the parts of the fusion model that need them
    # Based on the architecture: Image features (512) + Clinical features (MLP(7)->128)
    tab_features = fusion_model.clinical_encoder(tabular_features)
    combined = torch.cat((cnn_features, tab_features), dim=1)
    logits = fusion_model.classifier(combined)
    
    probs = F.softmax(logits, dim=1).squeeze(0)  # (4,)
    pred_idx = int(probs.argmax().item())
    
    prediction = settings.CLASSES[pred_idx]
    probability = float(probs[pred_idx].item())
    risk_level = RISK_THRESHOLDS.get(prediction, "Unknown")
    
    stage_probs = {cls: float(probs[i].item()) for i, cls in enumerate(settings.CLASSES)}

    return {
        "prediction": prediction,
        "probability": round(probability, 4),
        "risk_level": risk_level,
        "ai_confidence": round(probability, 4),
        "stage_probabilities": {k: round(v, 4) for k, v in stage_probs.items()},
    }
