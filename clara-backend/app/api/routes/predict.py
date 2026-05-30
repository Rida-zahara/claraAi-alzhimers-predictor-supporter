from fastapi import APIRouter, UploadFile, File, Form, Depends, HTTPException
import json
import torch
import numpy as np
import cv2
from io import BytesIO
from PIL import Image

from app.dependencies import get_model_dependencies
from app.core import (
    preprocess_image,
    preprocess_tabular,
    run_resnet,
    run_mlp,
    run_fusion,
    generate_shap_explanation
)
from app.utils.logger import get_logger

logger = get_logger(__name__)
router = APIRouter()


@router.post("/")
async def predict(
    mri_image: UploadFile = File(...),
    clinical_data: str = Form(...),
    models: dict = Depends(get_model_dependencies)
):
    try:
        device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
        
        # 1. Parse clinical data
        try:
            clinical_dict = json.loads(clinical_data)
        except json.JSONDecodeError:
            raise HTTPException(status_code=400, detail="Invalid clinical_data JSON")

        # 2. Extract models and move to device
        resnet_model = models["resnet"].to(device)
        nlp_mlp_model = models["mlp"] # Sklearn, stays on CPU
        fusion_model = models["fusion"].to(device)
        feature_columns = models["feature_columns"]

        # 3. Preprocess Image
        contents = await mri_image.read()
        image = Image.open(BytesIO(contents)).convert("RGB")
        
        # Save to temp for our preprocessing util
        import tempfile
        import os
        with tempfile.NamedTemporaryFile(delete=False, suffix=".png") as tmp:
            image.save(tmp.name)
            tmp_path = tmp.name
        
        try:
            img_tensor = preprocess_image(tmp_path).to(device)
            
            # Extract all fields for reporting/explanation
            age = float(clinical_dict.get("Age") or 0)
            gender_val = clinical_dict.get("Gender", 0)
            gender = 1.0 if (str(gender_val).lower() in ["1", "male", "true"]) else 0.0
            edu = float(clinical_dict.get("EducationYears") or 0)
            mmse = float(clinical_dict.get("MMSE") or 0)
            cdr = float(clinical_dict.get("CDR") or 0)
            mem = float(clinical_dict.get("MemoryComplaints") or 0)
            beh = float(clinical_dict.get("BehavioralProblems") or clinical_dict.get("BehaviorProblems") or 0)
            
            # New fields
            faq = float(clinical_dict.get("FAQ") or 0)
            gds = float(clinical_dict.get("GDS") or 0)
            fam = float(clinical_dict.get("FamilyHistory") or 0)
            sys_bp = float(clinical_dict.get("SystolicBP") or 0)
            dia_bp = float(clinical_dict.get("DiastolicBP") or 0)
            diabetes = float(clinical_dict.get("Diabetes") or 0)
            smoking = float(clinical_dict.get("Smoking") or 0)

            # Core 7 for the Fusion Model (Neural Network branch)
            # Order: Age, Gender, Education, MMSE, CDR, Memory, Behavior
            feat_list = [age, gender, edu, mmse, cdr, mem, beh]
            
            tab_tensor = torch.tensor([feat_list], dtype=torch.float32).to(device)

            # Full features for explanation (if they match the scikit-learn model)
            all_features = {
                "Age": age, "Gender": gender, "Education": edu, "MMSE": mmse, "CDR": cdr,
                "Memory": mem, "Behavior": beh, "FAQ": faq, "GDS": gds, "FamilyHistory": fam,
                "BP_Sys": sys_bp, "BP_Dia": dia_bp, "Diabetes": diabetes, "Smoking": smoking
            }
        finally:
            if os.path.exists(tmp_path):
                os.remove(tmp_path)

        # 4. Run Feature Extraction (ResNet)
        resnet_model.eval()
        # Extract features up to the layer before FC
        feature_extractor = torch.nn.Sequential(*list(resnet_model.children())[:-1])
        feature_extractor.to(device)
        feature_extractor.eval()
        
        with torch.no_grad():
            img_features = feature_extractor(img_tensor)
            img_features = img_features.view(img_features.size(0), -1) # Flatten to (1, 512)
            
        # 5. Run Fusion
        result = run_fusion(img_features, tab_tensor, fusion_model)
        
        # 6. Generate Grad-CAM
        try:
            from app.core.gradcam import generate_gradcam
            import base64
            
            # Hook the last conv layer (layer4 for ResNet18)
            target_layer = resnet_model.layer4[-1]
            cam = generate_gradcam(resnet_model, img_tensor, target_layer)
            
            # Apply heatmap to original image for return
            # We already have tmp_path which was the saved image
            # Wait, tmp_path was deleted in finally. Let's move deletion.
            
            # Recalculate heatmap overlay
            img_np = np.array(image)
            img_np = cv2.resize(img_np, (224, 224))
            
            heatmap_img = cv2.applyColorMap(np.uint8(255 * cam), cv2.COLORMAP_JET)
            heatmap_img = cv2.cvtColor(heatmap_img, cv2.COLOR_BGR2RGB)
            
            superimposed = (heatmap_img * 0.4 + img_np * 0.6).astype(np.uint8)
            
            # Encode to B64
            _, buffer = cv2.imencode('.jpg', cv2.cvtColor(superimposed, cv2.COLOR_RGB2BGR))
            result["gradcam_image_b64"] = base64.b64encode(buffer).decode('utf-8')
            
        except Exception as e:
            logger.warning(f"GradCAM generation failed: {e}")
            result["gradcam_image_b64"] = None

        # 7. Generate clinical assessment based on rules
        try:
            from app.core import classify_cognitive_condition
            cdr_val = float(clinical_dict.get("CDR") or 0)
            mmse_val = float(clinical_dict.get("MMSE") or 0)
            clinical_assessment = classify_cognitive_condition(cdr_val, mmse_val)
            result["clinical_assessment"] = clinical_assessment
        except Exception as e:
            logger.warning(f"Clinical assessment failed: {e}")
            result["clinical_assessment"] = None

        # 8. Generate explanations (Use fallback if MLP dimension doesn't match)
        try:
            # We only run SHAP if the MLP input matches (32 features)
            # Otherwise we use fallback importance
            if len(feat_list) == len(feature_columns):
                top_features = generate_shap_explanation(tab_tensor.cpu(), nlp_mlp_model, feature_columns)
            else:
                from app.core.shap_explainer import _fallback_importance
                display_cols = list(all_features.keys())
                display_vals = torch.tensor([[all_features[k] for k in display_cols]], dtype=torch.float32)
                top_features = _fallback_importance(display_vals, display_cols, 10)
                
            result["top_features"] = [
                {"feature": f.feature, "impact": f.impact, "direction": f.direction}
                for f in top_features
            ]
            
            # Echo input data for report generation
            result["clinical_data_input"] = all_features

        except Exception as e:
            logger.warning(f"Feature explanation failed: {e}")
            result["top_features"] = []
            result["clinical_data_input"] = clinical_dict
            
        return result


    except Exception as e:
        logger.error(f"Prediction error: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=str(e))