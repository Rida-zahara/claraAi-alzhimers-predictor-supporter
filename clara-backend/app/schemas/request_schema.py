from pydantic import BaseModel, Field
from typing import Optional


class ClinicalData(BaseModel):
    # Demographics
    Age: float
    Gender: int  # 0 or 1
    Ethnicity: int = 0
    EducationLevel: int = 0
    
    # Lifestyle/Health
    BMI: float = 25.0
    Smoking: int = 0
    AlcoholConsumption: float = 0.0
    PhysicalActivity: float = 5.0
    DietQuality: float = 5.0
    SleepQuality: float = 7.0
    
    # Medical History
    FamilyHistoryAlzheimers: int = 0
    CardiovascularDisease: int = 0
    Diabetes: int = 0
    Depression: int = 0
    HeadInjury: int = 0
    Hypertension: int = 0
    
    # Vitals/Bloodwork
    SystolicBP: int = 120
    DiastolicBP: int = 80
    CholesterolTotal: float = 200.0
    CholesterolLDL: float = 100.0
    CholesterolHDL: float = 50.0
    CholesterolTriglycerides: float = 150.0
    
    # Cognitive/Functional
    MMSE: float
    CDR: float = 0.0
    FunctionalAssessment: float = 10.0
    MemoryComplaints: int = 0
    BehavioralProblems: int = 0
    ADL: float = 10.0
    Confusion: int = 0
    Disorientation: int = 0
    PersonalityChanges: int = 0
    DifficultyCompletingTasks: int = 0
    Forgetfulness: int = 0

    class Config:
        json_schema_extra = {
            "example": {
                "Age": 72.0, "Gender": 0, "Ethnicity": 0, "EducationLevel": 2,
                "BMI": 24.5, "Smoking": 0, "AlcoholConsumption": 2.0,
                "PhysicalActivity": 3.5, "DietQuality": 7.0, "SleepQuality": 6.5,
                "FamilyHistoryAlzheimers": 0, "CardiovascularDisease": 0,
                "Diabetes": 0, "Depression": 0, "HeadInjury": 0, "Hypertension": 0,
                "SystolicBP": 130, "DiastolicBP": 85,
                "CholesterolTotal": 210.0, "CholesterolLDL": 110.0,
                "CholesterolHDL": 45.0, "CholesterolTriglycerides": 160.0,
                "MMSE": 22.0, "CDR": 0.5, "FunctionalAssessment": 8.5, "MemoryComplaints": 1,
                "BehavioralProblems": 0, "ADL": 9.0, "Confusion": 0,
                "Disorientation": 0, "PersonalityChanges": 0,
                "DifficultyCompletingTasks": 1, "Forgetfulness": 1
            }
        }
