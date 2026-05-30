from fastapi import APIRouter
from pydantic import BaseModel
from typing import List, Dict, Any
import pickle
import numpy as np
import base64
import cv2
from app.config import settings

router = APIRouter()

# Global variables for caching
clinical_df = None
shap_data = None
gradcam_data = None


def load_data():
    global clinical_df, shap_data, gradcam_data
    if clinical_df is None:
        import pandas as pd
        clinical_df = pd.read_csv(settings.SHAP_DIR / "clinical_dataset.csv")
    
    if shap_data is None:
        with open(settings.SHAP_DIR / "shap_data.pkl", "rb") as f:
            shap_data = pickle.load(f)

    if gradcam_data is None:
        with open(settings.SHAP_DIR / "gradcam_data.pkl", "rb") as f:
            gradcam_data = pickle.load(f)


def _encode_to_base64(img_np: np.ndarray) -> str:
    """Convert a float32 [0,1] numpy array to base64 jpg string."""
    if img_np.dtype == np.float32:
        img_np = (img_np * 255).astype(np.uint8)
    
    # Ensure it's BGR for cv2
    img_bgr = cv2.cvtColor(img_np, cv2.COLOR_RGB2BGR)
    _, buffer = cv2.imencode('.jpg', img_bgr)
    return base64.b64encode(buffer).decode('utf-8')


def _generate_dummy_note(row: Dict[str, Any]) -> str:
    """Generate a pseudo-realistic clinical note based on row data."""
    diag = row.get("Diagnosis", "").lower()
    mmse = row.get("MMSE", 30)
    cdr = row.get("CDR", 0)
    
    if "non" in diag:
        return "Patient exhibits stable cognitive baseline. No significant atrophy noted in temporal lobes."
    elif "very mild" in diag or cdr == 0.5:
        return f"Episodic memory deficits reported. MMSE ({mmse}) suggests early-stage conversion risk. Recommend follow-up."
    elif "mild" in diag or cdr == 1.0:
        return f"Clear cognitive impairment in orientation and recall. Hippocampal volume loss suspected. CDR is {cdr}."
    else:
        return "Generalized cognitive decline. Interference with activities of daily living (ADL) observed."


@router.get("/samples")
def get_explainer_samples():
    """Return top 16 clinical samples and their corresponding GradCAM visualizations."""
    load_data()
    
    results = []
    # Only return up to the amount of gradcam samples we have
    n_samples = min(len(gradcam_data), 16)
    
    for i in range(n_samples):
        row = clinical_df.iloc[i].to_dict()
        gcam = gradcam_data[i]
        
        # Calculate SHAP subset for this index
        sample_shap = []
        if 'shap_values' in shap_data and i < len(shap_data['shap_values']):
            # shap_values shape: (50, 519, 4) or similar? 
            # In our data it's (50, 519). We can extract the top 5 for the first item
            sv = shap_data['shap_values'][i]
            # SHAP feature names
            f_names = shap_data['feature_names']
            
            # Simple sorting by abs value
            sv_abs = np.abs(sv)
            top_idx = np.argsort(sv_abs)[::-1][:5]
            for idx in top_idx:
                feature = f_names[idx] if idx < len(f_names) else f"feature_{idx}"
                impact = float(sv_abs[idx])
                direction = "positive" if sv[idx] >= 0 else "negative"
                sample_shap.append({
                    "feature": feature,
                    "impact": round(impact, 4),
                    "direction": direction
                })

        item_base64 = _encode_to_base64(gcam['img_np'])
        cam_base64 = _encode_to_base64(gcam['grayscale_cam']) if gcam['grayscale_cam'].ndim == 3 else None
        if cam_base64 is None and gcam['grayscale_cam'].ndim == 2:
            # Color map the grayscale cam
            cam_heatmap = cv2.applyColorMap(np.uint8(255 * gcam['grayscale_cam']), cv2.COLORMAP_JET)
            cam_heatmap = cv2.cvtColor(cam_heatmap, cv2.COLOR_BGR2RGB)
            cam_base64 = _encode_to_base64(cam_heatmap)

        results.append({
            "id": i,
            "patient_info": {
                "ImageName": str(row.get("ImageName", f"mri_{i}.jpg")),
                "Age": row.get("Age"),
                "Gender": row.get("Gender"),
                "Diagnosis": row.get("Diagnosis", "Unknown"),
                "MMSE": row.get("MMSE"),
                "CDR": row.get("CDR"),
                "Education": row.get("EducationYears"),
                "MemoryComplaints": "Yes" if row.get("MemoryComplaints") == 1 else "No",
                "BehaviorProblems": "Yes" if row.get("BehaviorProblems") == 1 else "No",
                "ObservationNotes": _generate_dummy_note(row)
            },
            "prediction": gcam.get("pred", "N/A"),
            "label": gcam.get("label", "N/A"),
            "original_image_b64": item_base64,
            "gradcam_image_b64": cam_base64,
            "top_shap_features": sample_shap
        })

    return {"status": "success", "data": results}
