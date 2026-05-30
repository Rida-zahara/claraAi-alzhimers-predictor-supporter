import torch
import torch.nn as nn
import torchvision.models as models
import joblib
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent.parent
MODEL_DIR = BASE_DIR / "models"

cnn_model = None
fusion_model = None
mlp_model = None
scaler = None
feature_columns = None


# ==============================
# Correct FusionModel (MATCHES YOUR CHECKPOINT)
# ==============================
class FusionModel(nn.Module):
    def __init__(self):
        super(FusionModel, self).__init__()
        
        # Image Branch (ResNet18 wrapped in Sequential to match image_encoder.0, .1, etc)
        base_resnet = models.resnet18(weights=None)
        layers = list(base_resnet.children())
        layers[-1] = nn.Identity() # Remove fc
        self.image_encoder = nn.Sequential(*layers)
        
        # Clinical Branch (MLP)
        self.clinical_encoder = nn.Sequential(
            nn.Linear(7, 64),
            nn.ReLU(),
            nn.Dropout(0.2),
            nn.Linear(64, 128),
            nn.ReLU()
        )
        
        # Fusion Classifier
        self.classifier = nn.Sequential(
            nn.Linear(512 + 128, 256),
            nn.ReLU(),
            nn.Dropout(0.3),
            nn.Linear(256, 4)
        )

    def forward(self, img_tensor, tab_tensor):
        img_features = self.image_encoder(img_tensor)
        tab_features = self.clinical_encoder(tab_tensor)
        combined = torch.cat((img_features, tab_features), dim=1)
        return self.classifier(combined)


# ==============================
# Load All Models
# ==============================
def get_models():
    global cnn_model, fusion_model, mlp_model, scaler, feature_columns

    if all([cnn_model, fusion_model, mlp_model, scaler, feature_columns]):
        return {
            "resnet": cnn_model,
            "fusion": fusion_model,
            "mlp": mlp_model,
            "scaler": scaler,
            "feature_columns": feature_columns
        }

    print("🔄 Loading CLARA AI Models...")

    # ------------------------------
    # CNN (ResNet18)
    # ------------------------------
    cnn_model = models.resnet18(weights=None)
    num_ftrs = cnn_model.fc.in_features
    # Matching best_resnet18.pth structure: Sequential with indices 1 and 4 as Linear
    cnn_model.fc = nn.Sequential(
        nn.Dropout(0.2),
        nn.Linear(num_ftrs, 256),
        nn.ReLU(),
        nn.Dropout(0.2),
        nn.Linear(256, 4)
    )

    cnn_model.load_state_dict(
        torch.load(MODEL_DIR / "best_resnet18.pth", map_location="cpu")
    )
    cnn_model.eval()

    # ------------------------------
    # Fusion Model
    # ------------------------------
    fusion_model = FusionModel()
    fusion_model.load_state_dict(
        torch.load(MODEL_DIR / "fusion_model (3).pth", map_location="cpu")
    )
    fusion_model.eval()

    # ------------------------------
    # MLP Model (joblib)
    # ------------------------------
    mlp_model = joblib.load(MODEL_DIR / "mlp_improved_model.pkl")
    
    # ------------------------------
    # Scaler and Feature Columns
    # ------------------------------
    scaler = joblib.load(MODEL_DIR / "mlp_improved_scaler.pkl")
    feature_columns = joblib.load(MODEL_DIR / "feature_columns.pkl")
    
    print("✅ All CLARA AI models loaded successfully!")

    return {
        "resnet": cnn_model,
        "fusion": fusion_model,
        "mlp": mlp_model,
        "scaler": scaler,
        "feature_columns": feature_columns
    }