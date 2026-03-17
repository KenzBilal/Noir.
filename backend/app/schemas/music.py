import uuid
from datetime import datetime

from pydantic import BaseModel, Field


class SongListItem(BaseModel):
    id: uuid.UUID
    title: str
    artist_name: str
    language_code: str
    youtube_video_id: str
    thumbnail_url: str | None = None
    duration_seconds: int | None = None
    play_count: int = 0


class SongDetail(BaseModel):
    id: uuid.UUID
    title: str
    artist_id: uuid.UUID
    artist_name: str
    album_id: uuid.UUID | None = None
    album_title: str | None = None
    language_id: int
    language_code: str
    language_name: str
    youtube_video_id: str
    duration_seconds: int | None = None
    thumbnail_url: str | None = None
    play_count: int = 0
    source: str
    confidence_score: int | None = None
    genres: list[str] = Field(default_factory=list)
    created_at: datetime
    updated_at: datetime


class PlaybackResponse(BaseModel):
    song_id: uuid.UUID
    youtube_video_id: str
    embed_url: str


class ArtistTrack(BaseModel):
    id: uuid.UUID
    title: str
    youtube_video_id: str
    play_count: int


class ArtistDetail(BaseModel):
    id: uuid.UUID
    name: str
    country: str | None = None
    profile_image_url: str | None = None
    top_tracks: list[ArtistTrack] = Field(default_factory=list)


class LanguageResponse(BaseModel):
    id: int
    code: str
    name: str


class GenreResponse(BaseModel):
    id: int
    name: str


class SearchResponse(BaseModel):
    query: str
    count: int
    items: list[SongListItem]


class AutocompleteResponse(BaseModel):
    prefix: str
    suggestions: list[str]
