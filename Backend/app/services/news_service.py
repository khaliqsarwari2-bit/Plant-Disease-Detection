import httpx

from fastapi import HTTPException

from app.core.config import (
    GNEWS_API_KEY,
    GNEWS_BASE_URL,
    GNEWS_MAX_ARTICLES,
)


async def fetch_agriculture_news(query: str = "agriculture OR farming"):
    if not GNEWS_API_KEY:
        raise HTTPException(
            status_code=503,
            detail="News service is not configured.",
        )

    params = {
        "q": query,
        "lang": "en",
        "max": GNEWS_MAX_ARTICLES,
        "sortby": "publishedAt",
        "apikey": GNEWS_API_KEY,
    }

    try:
        async with httpx.AsyncClient(timeout=20) as client:
            response = await client.get(
                f"{GNEWS_BASE_URL}/search",
                params=params,
            )
            response.raise_for_status()

        data = response.json()

        articles = []

        for item in data.get("articles", []):
            source = item.get("source") or {}

            articles.append({
                "title": item.get("title"),
                "description": item.get("description"),
                "content": item.get("content"),
                "image": item.get("image"),
                "url": item.get("url"),
                "publishedAt": item.get("publishedAt"),
                "source": source.get("name"),
            })

        return {
            "totalArticles": data.get("totalArticles", 0),
            "articles": articles,
        }

    except httpx.TimeoutException:
        raise HTTPException(
            status_code=504,
            detail="News provider timed out.",
        )

    except httpx.HTTPStatusError:
        raise HTTPException(
            status_code=502,
            detail="News provider returned an error.",
        )

    except httpx.RequestError:
        raise HTTPException(
            status_code=502,
            detail="Could not connect to news provider.",
        )
