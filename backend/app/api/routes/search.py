from fastapi import APIRouter, Depends, Query, Request
from redis.asyncio import Redis
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.api.deps import get_redis
from app.core.cache import (
    build_autocomplete_cache_key,
    build_search_cache_key,
    build_trending_cache_key,
    get_cached_json,
    set_cached_json,
)
from app.core.config import settings
from app.db.models.genre import Genre
from app.db.models.language import Language
from app.db.models.song import Song
from app.db.session import get_db_session
from app.schemas.music import AutocompleteResponse, SearchResponse, SongListItem

router = APIRouter()


def _serialize_song_list_item(song: Song) -> SongListItem:
    return SongListItem(
        id=song.id,
        title=song.title,
        artist_name=song.artist.name,
        language_code=song.language.code,
        youtube_video_id=song.youtube_video_id,
        thumbnail_url=song.thumbnail_url,
        duration_seconds=song.duration_seconds,
        play_count=song.play_count,
    )


@router.get("/search", response_model=SearchResponse)
async def search_songs(
    request: Request,
    q: str = Query(..., min_length=1, max_length=200),
    lang: str | None = Query(default=None, min_length=2, max_length=10),
    genre: int | None = Query(default=None, ge=1),
    limit: int = Query(default=20, ge=1, le=50),
    db: AsyncSession = Depends(get_db_session),
    redis: Redis | None = Depends(get_redis),
) -> SearchResponse:
    normalized_query = q.strip()
    normalized_lang = lang.lower().strip() if lang else None

    cache_key = build_search_cache_key(normalized_query, normalized_lang, genre, limit)
    cached_payload = await get_cached_json(redis, cache_key)
    if cached_payload:
        return SearchResponse(**cached_payload)

    stmt = (
        select(Song)
        .join(Song.artist)
        .join(Song.language)
        .options(selectinload(Song.artist), selectinload(Song.language))
        .where(Song.title.ilike(f"%{normalized_query}%"))
    )

    if normalized_lang:
        stmt = stmt.where(Language.code == normalized_lang)

    if genre is not None:
        stmt = stmt.join(Song.genres).where(Genre.id == genre).distinct()

    stmt = stmt.order_by(Song.play_count.desc(), Song.title.asc()).limit(limit)
    result = await db.execute(stmt)
    songs = result.scalars().unique().all()

    items = [_serialize_song_list_item(song) for song in songs]
    payload = {
        "query": normalized_query,
        "count": len(items),
        "items": [item.model_dump() for item in items],
    }

    await set_cached_json(redis, cache_key, payload, settings.cache_ttl_search_seconds)
    return SearchResponse(**payload)


@router.get("/trending", response_model=SearchResponse)
async def get_trending(
    lang: str | None = Query(default=None, min_length=2, max_length=10),
    limit: int = Query(default=20, ge=1, le=50),
    db: AsyncSession = Depends(get_db_session),
    redis: Redis | None = Depends(get_redis),
) -> SearchResponse:
    normalized_lang = lang.lower().strip() if lang else None
    cache_key = build_trending_cache_key(normalized_lang, limit)

    cached_payload = await get_cached_json(redis, cache_key)
    if cached_payload:
        return SearchResponse(**cached_payload)

    stmt = (
        select(Song)
        .join(Song.artist)
        .join(Song.language)
        .options(selectinload(Song.artist), selectinload(Song.language))
    )

    if normalized_lang:
        stmt = stmt.where(Language.code == normalized_lang)

    stmt = stmt.order_by(Song.play_count.desc(), Song.title.asc()).limit(limit)
    result = await db.execute(stmt)
    songs = result.scalars().unique().all()

    items = [_serialize_song_list_item(song) for song in songs]
    payload = {
        "query": "trending",
        "count": len(items),
        "items": [item.model_dump() for item in items],
    }

    await set_cached_json(redis, cache_key, payload, settings.cache_ttl_trending_seconds)
    return SearchResponse(**payload)


@router.get("/autocomplete", response_model=AutocompleteResponse)
async def autocomplete(
    q: str = Query(..., min_length=1, max_length=100),
    db: AsyncSession = Depends(get_db_session),
    redis: Redis | None = Depends(get_redis),
) -> AutocompleteResponse:
    prefix = q.strip()
    cache_key = build_autocomplete_cache_key(prefix)

    cached_payload = await get_cached_json(redis, cache_key)
    if cached_payload:
        return AutocompleteResponse(**cached_payload)

    stmt = (
        select(Song.title)
        .where(Song.title.ilike(f"{prefix}%"))
        .order_by(Song.play_count.desc(), Song.title.asc())
        .limit(50)
    )
    result = await db.execute(stmt)
    candidates = [row[0] for row in result.all()]

    seen: set[str] = set()
    suggestions: list[str] = []
    for title in candidates:
        if title.lower() in seen:
            continue
        seen.add(title.lower())
        suggestions.append(title)
        if len(suggestions) == 10:
            break

    payload = {"prefix": prefix, "suggestions": suggestions}
    await set_cached_json(redis, cache_key, payload, settings.cache_ttl_autocomplete_seconds)
    return AutocompleteResponse(**payload)
