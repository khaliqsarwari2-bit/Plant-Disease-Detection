from fastapi import APIRouter, Request

from app.schemas.prediction import HealthResponse

router = APIRouter(tags=["System"])


@router.get(
    "/health",
    response_model=HealthResponse,
    summary="Check API and YOLO model status",
)
def health(request: Request):
    predictor = request.app.state.predictor

    return HealthResponse(
        status="ok" if predictor.is_ready else "degraded",
        model_loaded=predictor.is_ready,
        device=predictor.device,
        model_file=predictor.model_path.name,
        task=predictor.task,
    )
