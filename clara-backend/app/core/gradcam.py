import numpy as np
import torch
import torch.nn.functional as F
import cv2
from PIL import Image

def generate_gradcam(model, image_tensor, target_layer):
    """
    Generate Grad-CAM heatmap for the given image tensor.
    """
    model.eval()
    
    # Hook for gradients
    gradients = []
    def save_gradient(grad):
        gradients.append(grad)

    # Hook for activations
    activations = []
    def save_activation(module, input, output):
        activations.append(output)

    # Register hooks
    handle_grad = target_layer.register_full_backward_hook(lambda m, i, o: save_gradient(o[0]))
    handle_act = target_layer.register_forward_hook(save_activation)

    # Forward pass
    logits = model(image_tensor)
    pred_class = logits.argmax(dim=1).item()
    
    # Backward pass
    model.zero_grad()
    score = logits[0, pred_class]
    score.backward()

    # Get hooked values
    grad = gradients[0].cpu().data.numpy()
    act = activations[0].cpu().data.numpy()[0]

    # Clean up hooks
    handle_grad.remove()
    handle_act.remove()

    # Pool the gradients across the channels
    weights = np.mean(grad, axis=(2, 3))[0]
    
    # Create heatmap
    cam = np.zeros(act.shape[1:], dtype=np.float32)
    for i, w in enumerate(weights):
        cam += w * act[i, :, :]

    cam = np.maximum(cam, 0)
    cam = cv2.resize(cam, (224, 224))
    cam = cam - np.min(cam)
    cam = cam / np.max(cam)
    
    return cam

def apply_heatmap_on_image(image_path, heatmap):
    """
    Overlay heatmap on original image.
    """
    img = cv2.imread(image_path)
    img = cv2.resize(img, (224, 224))
    
    heatmap_img = cv2.applyColorMap(np.uint8(255 * heatmap), cv2.COLORMAP_JET)
    heatmap_img = cv2.cvtColor(heatmap_img, cv2.COLOR_BGR2RGB)
    
    # Overlay
    superimposed_img = heatmap_img * 0.4 + img * 0.6
    superimposed_img = np.uint8(superimposed_img)
    
    return superimposed_img
