from pathlib import Path
import os

PROJECT_ROOT = Path(__file__).resolve().parents[2]
DATA_DIR = PROJECT_ROOT / "data"
WEIGHTS_DIR = PROJECT_ROOT / "weights"

# Use the trained YOLO model by default.
MODEL_PATH = Path(
    os.getenv("PLANT_MODEL_PATH", str(WEIGHTS_DIR / "best.pt"))
).expanduser()

MAX_UPLOAD_BYTES = int(
    os.getenv("MAX_UPLOAD_BYTES", str(10 * 1024 * 1024))
)

ALLOWED_CONTENT_TYPES = {
    "image/jpeg",
    "image/png",
    "image/webp",
}

CORS_ORIGINS = [
    origin.strip()
    for origin in os.getenv(
        "CORS_ORIGINS",
        "http://localhost:3000,http://localhost:41111,http://localhost:38471,http://localhost:41951",
    ).split(",")
    if origin.strip()
]

# YOLO inference settings
YOLO_CONFIDENCE = float(os.getenv("YOLO_CONFIDENCE", "0.25"))
YOLO_IMAGE_SIZE = int(os.getenv("YOLO_IMAGE_SIZE", "640"))
YOLO_DEVICE = os.getenv("YOLO_DEVICE", "cpu")
