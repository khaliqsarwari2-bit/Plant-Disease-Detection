from pydantic import BaseModel, Field


class HealthResponse(BaseModel):
    status: str
    model_loaded: bool
    device: str
    model_file: str
    task: str


class ImageSize(BaseModel):
    width: int
    height: int


class BoundingBox(BaseModel):
    x1: float
    y1: float
    x2: float
    y2: float


class Detection(BaseModel):
    class_id: int = Field(ge=0)
    class_name: str
    confidence: float = Field(ge=0, le=1)
    bounding_box: BoundingBox


class PredictionResponse(BaseModel):
    success: bool = True
    model: str
    task: str
    image_size: ImageSize
    count: int
    detections: list[Detection]
    message: str
