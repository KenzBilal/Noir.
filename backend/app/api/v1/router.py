from fastapi import APIRouter

from app.api.v1.artists import router as artists_router
from app.api.v1.health import router as health_router
from app.api.v1.search import router as search_router
from app.api.v1.songs import router as songs_router

router = APIRouter()
router.include_router(health_router, tags=["health"])
router.include_router(search_router, tags=["search"])
router.include_router(songs_router, tags=["songs"])
router.include_router(artists_router, tags=["artists"])
