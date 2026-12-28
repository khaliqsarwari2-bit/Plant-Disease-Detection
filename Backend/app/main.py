from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.routes import health, prediction
from app.core.config import CORS_ORIGINS
from app.services.predictor import PlantDiseasePredictor
from app.api.routes import news

@asynccontextmanager
async def lifespan(app: FastAPI):
    predictor = PlantDiseasePredictor()
    predictor.load()
    app.state.predictor = predictor

    yield


app = FastAPI(
    title="Plant Disease Detection API",
    description=(
        "YOLO-based plant disease detection API. "
        "Upload a leaf image and receive detected classes, "
        "confidence scores, and bounding boxes."
    ),
    version="2.0.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)

app.include_router(health.router, prefix="/api/v1")
app.include_router(prediction.router, prefix="/api/v1")
app.include_router(news.router, prefix="/api/v1")

@app.get("/", tags=["System"])
def root():
    return {
        "name": "Plant Disease Detection API",
        "version": "2.0.0",
        "model": "YOLO",
        "docs": "/docs",
        "health": "/api/v1/health",
        "prediction": "/api/v1/predict",
    }
