# 🧠 ClaraAI — Alzheimer Detection System

<p align="center">
  <img src="clara-frontend/assets/images/logo.png" width="100" />
</p>

<p align="center">
  <b>AI-powered multimodal Alzheimer's detection and staging for clinical professionals</b><br/>
  ResNet18 · MLP · Fusion Model · SHAP Explainability · FastAPI · Flutter
</p>

---

## 📋 Overview

ClaraAI is a production-grade clinical decision support system that combines **multimodal deep learning** and **explainable AI** to assist neurologists in detecting and staging Alzheimer's disease from MRI scans and clinical data.

### Key Features
- 🖼️ **MRI Analysis** — ResNet18 CNN extracts spatial brain features
- 📊 **Clinical Data Fusion** — MLP processes MMSE, CDR, age, brain volumes
- 🔀 **Fusion Model** — Combines both modalities for final staging
- 🔍 **SHAP Explainability** — Transparent feature contribution analysis
- 📄 **PDF Reports** — Professional downloadable clinical reports
- 🔒 **Secure Auth** — Doctor login system
- ⚡ **< 2s Inference** — Real-time results

### Alzheimer's Stages Detected
| Stage | CDR | Risk |
|-------|-----|------|
| Non Demented | 0 | Low |
| Very Mild Demented | 0.5 | Moderate |
| Mild Demented | 1 | High |
| Moderate Demented | 2 | Critical |

---

## 🗂️ Project Structure

```
clara-ai/
├── clara-backend/          ← FastAPI Python backend
│   ├── app/
│   │   ├── main.py         ← App entry point
│   │   ├── config.py       ← Settings
│   │   ├── api/routes/     ← predict.py, health.py
│   │   ├── core/           ← model_loader, preprocessing, inference, fusion, shap
│   │   ├── schemas/        ← request/response Pydantic models
│   │   └── utils/          ← logger, image_utils
│   ├── models/             ← Place .pth and .pkl model files here
│   ├── requirements.txt
│   └── Dockerfile
│
├── clara-frontend/         ← Flutter cross-platform app
│   ├── lib/
│   │   ├── main.dart
│   │   ├── features/
│   │   │   ├── splash/     ← Animated splash screen
│   │   │   ├── auth/       ← Login screen + provider
│   │   │   ├── dashboard/  ← Main dashboard
│   │   │   ├── upload/     ← MRI upload + clinical form
│   │   │   ├── result/     ← Results, SHAP chart
│   │   │   └── reports/    ← PDF generator
│   │   ├── core/           ← theme, services, constants
│   │   └── widgets/        ← Reusable UI components
│   ├── assets/images/      ← logo.png, icon.png
│   └── pubspec.yaml
│
└── docker-compose.yml
```

---

## 🚀 Quick Start

### Backend

```bash
cd clara-backend

# Install dependencies
pip install -r requirements.txt

# Add your model files to models/
# Required: alzheimer_resnet18new.pth, fusion_model.pth
#           mlp_improved_model.pkl, mlp_improved_scaler.pkl
#           feature_columns.pkl

# Run server
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Swagger UI: http://localhost:8000/docs
```

### Frontend

```bash
cd clara-frontend

# Install Flutter dependencies
flutter pub get

# Configure backend URL in:
# lib/core/constants/api_constants.dart
# → Android emulator: 10.0.2.2:8000
# → Physical device: your machine's IP

# Run
flutter run
```

### Docker

```bash
docker-compose up --build
```

---

## 🔑 Demo Login

```
Email:    doctor@clara.ai
Password: clara123
```

---

## 📡 API Reference

### POST `/api/v1/predict/`

| Field | Type | Description |
|-------|------|-------------|
| `mri_image` | File | MRI scan (JPG/PNG) |
| `clinical_data` | JSON string | Clinical features |

**Clinical data fields:**
```json
{
  "age": 72.0,
  "mmse": 22.0,
  "cdr": 0.5,
  "etiv": 1450.0,
  "nwbv": 0.71,
  "asf": 1.1,
  "ses": 2.0,
  "educ": 14.0,
  "gender": 0
}
```

**Response:**
```json
{
  "prediction": "Mild Demented",
  "probability": 0.87,
  "risk_level": "High",
  "ai_confidence": 0.95,
  "top_features": [
    {"feature": "MMSE Score", "impact": 0.45, "direction": "negative"}
  ],
  "stage_probabilities": {
    "Non Demented": 0.05,
    "Very Mild Demented": 0.08,
    "Mild Demented": 0.87,
    "Moderate Demented": 0.00
  }
}
```

---

## 🏗️ Architecture

```
Flutter App
    │
    ▼ POST /api/v1/predict/
FastAPI Backend
    ├── Preprocess Image (224×224, normalize)
    ├── ResNet18 → 512-dim feature vector
    ├── Scale tabular data (StandardScaler)
    ├── MLP → 4-class probability vector
    ├── Fusion Model (CNN + MLP) → Final prediction
    └── SHAP KernelExplainer → Feature contributions
    │
    ▼ JSON Response
Flutter Result Screen
    ├── Prediction + probability
    ├── Risk level indicator
    ├── AI confidence gauge
    ├── Stage probability bars
    ├── SHAP horizontal bar chart
    └── Downloadable PDF report
```

---

## ⚠️ Clinical Disclaimer

ClaraAI is a **clinical decision support tool only**. All AI-generated results must be reviewed and verified by a qualified neurologist or physician before any diagnostic or treatment decisions are made. ClaraAI does not replace professional medical judgment.

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter 3.19, Dart, Provider |
| Backend | FastAPI, Python 3.11 |
| Image AI | PyTorch, ResNet18 |
| Clinical AI | scikit-learn MLP |
| Fusion | PyTorch custom FusionModel |
| Explainability | SHAP KernelExplainer |
| Charts | fl_chart |
| PDF | pdf + printing |
| Deployment | Docker, docker-compose |
