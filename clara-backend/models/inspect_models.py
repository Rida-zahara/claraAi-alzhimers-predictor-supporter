"""
Run this in the folder where your model files are.
Copy-paste ALL output back to Claude.
"""
import numpy as np
import torch

print("=" * 50)

# Try joblib first, then pickle
def load_pkl(path):
    try:
        import joblib
        return joblib.load(path)
    except Exception:
        import pickle
        return pickle.load(open(path, 'rb'))

# MLP
mlp = load_pkl('mlp_improved_model.pkl')
print("MLP TYPE         :", type(mlp))
print("MLP CLASSES      :", list(mlp.classes_))
print("MLP N_FEATURES   :", mlp.n_features_in_)
print("MLP HIDDEN LAYERS:", getattr(mlp, 'hidden_layer_sizes', 'N/A'))
print("MLP COEF SHAPES  :", [c.shape for c in mlp.coefs_])

# Scaler
sc = load_pkl('mlp_improved_scaler.pkl')
print("SCALER TYPE      :", type(sc))
print("SCALER N_FEATURES:", sc.n_features_in_)
if hasattr(sc, 'mean_'):
    print("SCALER MEAN      :", sc.mean_)

# Feature columns
cols = load_pkl('feature_columns.pkl')
print("FEATURE COLUMNS  :", list(cols))
print("N COLUMNS        :", len(cols))

# SHAP
try:
    sv = np.load('shap_values.npy', allow_pickle=True)
    print("\nSHAP VALUES TYPE :", type(sv))
    if hasattr(sv, 'shape'):
        print("SHAP VALUES SHAPE:", sv.shape)
        print("SHAP VALUES DTYPE:", sv.dtype)
    else:
        print("SHAP VALUES LEN  :", len(sv))
        for i, v in enumerate(sv):
            print(f"  [{i}] shape={v.shape} dtype={v.dtype}")
except Exception as e:
    print("SHAP VALUES ERR  :", e)

try:
    st = np.load('shap_test_data.npy', allow_pickle=True)
    print("SHAP TEST SHAPE  :", st.shape)
    print("SHAP TEST DTYPE  :", st.dtype)
    print("SHAP TEST ROW[0] :", st[0])
except Exception as e:
    print("SHAP TEST ERR    :", e)

# PyTorch models
for fname in ['alzheimer_resnet18new.pth', 'fusion_model.pth']:
    print(f"\n--- {fname} ---")
    try:
        ck = torch.load(fname, map_location='cpu', weights_only=False)
        if isinstance(ck, dict):
            keys = list(ck.keys())
            wkeys = [k for k in keys if k.endswith('.weight')]
            print("  FIRST WEIGHT:", wkeys[0],  tuple(ck[wkeys[0]].shape))
            print("  LAST  WEIGHT:", wkeys[-1], tuple(ck[wkeys[-1]].shape))
            print("  ALL WEIGHTS  :")
            for k in wkeys:
                print(f"    {k:45s} {tuple(ck[k].shape)}")
        else:
            print("  NOT A DICT, type:", type(ck))
    except Exception as e:
        print("  ERROR:", e)

print("\n" + "=" * 50)
print("DONE - paste ALL output above to Claude!")