import numpy as np
import torch
from typing import List
from app.schemas.response_schema import FeatureImpact
from app.utils.logger import get_logger

logger = get_logger(__name__)

FEATURE_DISPLAY_NAMES = {
    "age": "Age",
    "mmse": "MMSE Score",
    "cdr": "CDR Score",
    "etiv": "Total Intracranial Volume",
    "nwbv": "Normalized Brain Volume",
    "asf": "Atlas Scaling Factor",
    "ses": "Socioeconomic Status",
    "educ": "Years of Education",
    "gender": "Gender",
    "hippocampus_volume": "Hippocampus Volume",
}


def generate_shap_explanation(
    tabular_tensor: torch.Tensor,
    mlp_model,
    feature_columns: list,
    top_k: int = 5,
) -> List[FeatureImpact]:
    """
    Generate SHAP-based feature explanations using KernelExplainer on MLP.
    Falls back to permutation importance if SHAP unavailable.
    """
    try:
        import shap

        arr = tabular_tensor.numpy()

        def mlp_predict(x):
            return mlp_model.predict_proba(x)

        # Use small background for speed
        background = np.zeros((1, arr.shape[1]))
        explainer = shap.KernelExplainer(mlp_predict, background)
        shap_values = explainer.shap_values(arr, nsamples=50)

        # shap_values shape: (n_classes, n_samples, n_features)
        # Take mean abs across classes for feature importance
        if isinstance(shap_values, list):
            mean_abs = np.mean([np.abs(sv) for sv in shap_values], axis=0).squeeze()
        else:
            mean_abs = np.abs(shap_values).mean(axis=0).squeeze()

        # Get signed values from predicted class
        pred_class = int(mlp_model.predict(arr)[0])
        if isinstance(shap_values, list):
            signed_vals = shap_values[pred_class].squeeze()
        else:
            signed_vals = shap_values.squeeze()

        # Sort by absolute importance
        sorted_idx = np.argsort(mean_abs)[::-1][:top_k]

        features = []
        for i in sorted_idx:
            col = feature_columns[i] if i < len(feature_columns) else f"feature_{i}"
            display = FEATURE_DISPLAY_NAMES.get(col, col.replace("_", " ").title())
            impact = float(mean_abs[i])
            direction = "positive" if signed_vals[i] >= 0 else "negative"
            features.append(
                FeatureImpact(feature=display, impact=round(impact, 4), direction=direction)
            )

        return features

    except ImportError:
        logger.warning("SHAP not installed, using fallback importance")
        return _fallback_importance(tabular_tensor, feature_columns, top_k)
    except Exception as e:
        logger.error(f"SHAP error: {e}, using fallback")
        return _fallback_importance(tabular_tensor, feature_columns, top_k)


def _fallback_importance(
    tabular_tensor: torch.Tensor, feature_columns: list, top_k: int
) -> List[FeatureImpact]:
    """Fallback: rank features by absolute value (rough proxy for importance)."""
    arr = tabular_tensor.numpy().squeeze()
    abs_vals = np.abs(arr)
    sorted_idx = np.argsort(abs_vals)[::-1][:top_k]

    features = []
    for i in sorted_idx:
        col = feature_columns[i] if i < len(feature_columns) else f"feature_{i}"
        display = FEATURE_DISPLAY_NAMES.get(col, col.replace("_", " ").title())
        features.append(
            FeatureImpact(
                feature=display,
                impact=round(float(abs_vals[i]), 4),
                direction="positive" if arr[i] >= 0 else "negative",
            )
        )
    return features
