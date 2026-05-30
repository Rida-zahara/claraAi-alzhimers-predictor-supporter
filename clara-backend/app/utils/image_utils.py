from PIL import Image
import io


def validate_image(file_bytes: bytes) -> bool:
    """Check if bytes represent a valid image."""
    try:
        img = Image.open(io.BytesIO(file_bytes))
        img.verify()
        return True
    except Exception:
        return False


def get_image_info(image_path: str) -> dict:
    """Get basic image metadata."""
    img = Image.open(image_path)
    return {
        "width": img.width,
        "height": img.height,
        "mode": img.mode,
        "format": img.format,
    }
