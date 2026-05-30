from pydantic import BaseModel
from typing import List, Dict


class FeatureImpact(BaseModel):
    feature: str
    impact: float
    direction: str  # "positive" | "negative"


class ClinicalAssessment(BaseModel):
    stage: str
    stage_key: str = "Unknown"          # e.g. "NonDemented", "VeryMildDemented"
    interpretation: str
    cdr_score: float
    mmse_score: float
    confidence_note: str = ""


class PredictionResponse(BaseModel):
    prediction: str
    probability: float
    risk_level: str  # "Low" | "Moderate" | "High" | "Critical"
    ai_confidence: float
    top_features: List[FeatureImpact]
    stage_probabilities: Dict[str, float]
    clinical_assessment: ClinicalAssessment = None
    gradcam_image_b64: str = None

    class Config:
        json_schema_extra = {
            "example": {
                "prediction": "Mild Demented",
                "probability": 0.87,
                "risk_level": "High",
                "ai_confidence": 0.95,
                "top_features": [
                    {"feature": "MMSE", "impact": 0.45, "direction": "negative"},
                    {"feature": "Age", "impact": 0.32, "direction": "positive"},
                    {
                        "feature": "Hippocampus Volume",
                        "impact": 0.27,
                        "direction": "negative",
                    },
                ],
                "stage_probabilities": {
                    "Non Demented": 0.05,
                    "Very Mild Demented": 0.08,
                    "Mild Demented": 0.87,
                    "Moderate Demented": 0.00,
                },
            }
        }
