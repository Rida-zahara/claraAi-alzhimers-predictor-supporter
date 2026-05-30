import requests
import json
import os

url = "http://127.0.0.1:8000/api/v1/predict/"

# Create a dummy image
from PIL import Image
import io
img = Image.new('RGB', (224, 224), color = 'red')
img_byte_arr = io.BytesIO()
img.save(img_byte_arr, format='PNG')
img_byte_arr = img_byte_arr.getvalue()

clinical_data = {
    "Age": 75,
    "Gender": "Male",
    "EducationYears": 12,
    "MMSE": 24,
    "CDR": 0.5,
    "MemoryComplaints": 1,
    "BehaviorProblems": 0
}

files = {
    'mri_image': ('test.png', img_byte_arr, 'image/png')
}
data = {
    'clinical_data': json.dumps(clinical_data)
}

try:
    response = requests.post(url, files=files, data=data)
    print(f"Status: {response.status_code}")
    print(f"Response: {response.text}")
except Exception as e:
    print(f"Error: {e}")
