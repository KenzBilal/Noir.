from fastapi import APIRouter, Depends, Query

from app.db.session import get_db_session
from app.schemas.v1 import SearchResponse, SongDetailOut
from supabase import Client

router = APIRouter()


@router.get("/search", response_model=SearchResponse)
async def search_songs(
    q: str = Query(..., min_length=1, max_length=200),
    language_code: str | None = Query(default=None, min_length=2, max_length=10),
    genre: str | None = Query(default=None, min_length=1, max_length=100),
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=20, ge=1, le=100),
    supabase: Client = Depends(get_db_session),
) -> SearchResponse:
    offset = (page - 1) * page_size
    query = (
        supabase.table("song_details")
        .select("*", count="exact")
        .ilike("title", f"%{q.strip()}%")
    )

    if language_code:
        query = query.eq("language_code", language_code.strip().lower())

    if genre:
        query = query.contains("genre_names", [genre.strip()])

    response = query.range(offset, offset + page_size - 1).execute()
    songs = response.data or []
    total = int(response.count or 0)

    return SearchResponse(
        query=q,
        page=page,
        page_size=page_size,
        total=total,
        items=[SongDetailOut.model_validate(song) for song in songs],
    )
