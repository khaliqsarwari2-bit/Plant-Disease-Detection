from fastapi import APIRouter, Query

from app.services.news_service import fetch_agriculture_news

router = APIRouter(
    prefix="/news",
    tags=["Agriculture News"],
)


@router.get("/")
async def get_news(
    q: str = Query(
        default="agriculture OR farming",
        min_length=2,
        max_length=150,
    ),
):
    return await fetch_agriculture_news(q)
