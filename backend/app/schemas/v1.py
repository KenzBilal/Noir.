import uuid
from datetime import datetime
from typing import Any

from pydantic import BaseModel, ConfigDict, Field


class SongDetailOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    title: str
    artist_id: uuid.UUID
    artist_name: str
    album_id: uuid.UUID | None = None
    album_title: str | None = None
    language_id: int | None = None
    language_code: str | None = None
    language_name: str | None = None
    youtube_video_id: str | None = None
    duration_seconds: int | None = None
    thumbnail_url: str | None = None
    play_count: int | None = None
    source: str | None = None
    confidence_score: float | None = None
    embed_failure_rate: float | None = None
    playback_sources: list[dict[str, Any]] | None = None
    genre_names: list[str] | None = None
    created_at: datetime | None = None
    updated_at: datetime | None = None


class SearchResponse(BaseModel):
    query: str
    page: int
    page_size: int
    total: int
    items: list[SongDetailOut] = Field(default_factory=list)


class ArtistWithSongsResponse(BaseModel):
    artist_id: uuid.UUID
    artist_name: str
    country: str | None = None
    profile_image_url: str | None = None
    songs: list[SongDetailOut] = Field(default_factory=list)
