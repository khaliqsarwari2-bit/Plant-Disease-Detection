from io import BytesIO
from pathlib import Path

import numpy as np
from PIL import Image, ImageOps, UnidentifiedImageError
from ultralytics import YOLO

from app.core.config import (
    MODEL_PATH,
    YOLO_CONFIDENCE,
    YOLO_DEVICE,
    YOLO_IMAGE_SIZE,
)


class InvalidImageError(Exception):
    """Raised when the uploaded image cannot be decoded."""


class ModelNotReadyError(Exception):
    """Raised when the YOLO model is not loaded."""


class PlantDiseasePredictor:
    def __init__(self):
        self.model = None
        self.model_path = Path(MODEL_PATH)
        self.device = YOLO_DEVICE
        self.task = "detect"
        self.is_ready = False

    def load(self):
        if not self.model_path.is_file():
            raise FileNotFoundError(
                f"YOLO model file not found: {self.model_path}"
            )

        self.model = YOLO(str(self.model_path))
        self.task = getattr(self.model, "task", "detect")

        if self.task != "detect":
            raise RuntimeError(
                f"Expected a YOLO detection model, but got task: {self.task}"
            )

        self.is_ready = True
        print(f"YOLO model loaded: {self.model_path}")
        print(f"Number of classes: {len(self.model.names)}")
        print(f"Device: {self.device}")

    def predict(self, image_bytes: bytes):
        if not self.is_ready or self.model is None:
            raise ModelNotReadyError("YOLO model is not loaded.")

        try:
            image = Image.open(BytesIO(image_bytes))
            image = ImageOps.exif_transpose(image)
            image = image.convert("RGB")
            width, height = image.size
            image_array = np.asarray(image)

        except (UnidentifiedImageError, OSError, ValueError) as exc:
            raise InvalidImageError(
                "The uploaded file is not a valid image."
            ) from exc

        results = self.model.predict(
            source=image_array,
            imgsz=YOLO_IMAGE_SIZE,
            conf=YOLO_CONFIDENCE,
            device=self.device,
            verbose=False,
        )

        result = results[0]
        detections = []

        if result.boxes is not None:
            for box in result.boxes:
                class_id = int(box.cls[0].item())
                confidence = float(box.conf[0].item())

                x1, y1, x2, y2 = box.xyxy[0].tolist()

                # Keep coordinates within the original image boundaries.
                x1 = max(0.0, min(float(width), float(x1)))
                y1 = max(0.0, min(float(height), float(y1)))
                x2 = max(0.0, min(float(width), float(x2)))
                y2 = max(0.0, min(float(height), float(y2)))

                class_name = self.model.names[class_id]

                detections.append({
                    "class_id": class_id,
                    "class_name": str(class_name),
                    "confidence": round(confidence, 4),
                    "bounding_box": {
                        "x1": round(x1, 2),
                        "y1": round(y1, 2),
                        "x2": round(x2, 2),
                        "y2": round(y2, 2),
                    },
                })

        return {
            "image_size": {
                "width": width,
                "height": height,
            },
            "detections": detections,
            "count": len(detections),
        }
