from fastapi import (
    APIRouter,
    File,
    HTTPException,
    Request,
    UploadFile,
    status,
)
from starlette.concurrency import run_in_threadpool

from app.core.config import ALLOWED_CONTENT_TYPES, MAX_UPLOAD_BYTES
from app.schemas.prediction import PredictionResponse
from app.services.predictor import (
    InvalidImageError,
    ModelNotReadyError,
)

router = APIRouter(prefix="/predict", tags=["Prediction"])


@router.post(
    "",
    response_model=PredictionResponse,
    summary="Detect plant diseases in an uploaded image",
)
async def predict(
    request: Request,
    image: UploadFile = File(
        ...,
        description="Upload a leaf image: JPEG, PNG, or WEBP. Maximum 10 MB.",
    ),
):
    if image.content_type not in ALLOWED_CONTENT_TYPES:
        raise HTTPException(
            status_code=status.HTTP_415_UNSUPPORTED_MEDIA_TYPE,
            detail="Unsupported image type. Upload JPEG, PNG, or WEBP.",
        )

    image_bytes = await image.read(MAX_UPLOAD_BYTES + 1)

    if not image_bytes:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Uploaded image is empty.",
        )

    if len(image_bytes) > MAX_UPLOAD_BYTES:
        raise HTTPException(
            status_code=status.HTTP_413_REQUEST_ENTITY_TOO_LARGE,
            detail="Image exceeds the 10 MB upload limit.",
        )

    predictor = request.app.state.predictor

    try:
        # Run model inference outside the async event loop.
        prediction = await run_in_threadpool(
            predictor.predict,
            image_bytes,
        )

    except ModelNotReadyError as exc:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=str(exc),
        ) from exc

    except InvalidImageError as exc:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail=str(exc),
        ) from exc

    return PredictionResponse(
        success=True,
        model="YOLO",
        task="detect",
        image_size=prediction["image_size"],
        count=prediction["count"],
        detections=prediction["detections"],
        message=(
            "Prediction completed."
            if prediction["count"] > 0
            else "No objects detected in this image."
        ),
    )
