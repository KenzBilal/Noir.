import uuid
from datetime import datetime
from typing import Any

from sqlalchemy import BigInteger, Float, String, Text
from sqlalchemy.dialects.postgresql import ARRAY, JSONB, UUID
from sqlalchemy.orm import Mapped, mapped_column

from app.db.base import Base


class SongDetail(Base):
    __tablename__ = "song_details"
    __table_args__ = {"info": {"is_view": True}}

    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True)
    title: Mapped[str] = mapped_column(String(255), nullable=False)
    artist_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), nullable=False)
    artist_name: Mapped[str] = mapped_column(String(255), nullable=False)
    album_id: Mapped[uuid.UUID | None] = mapped_column(UUID(as_uuid=True), nullable=True)
    album_title: Mapped[str | None] = mapped_column(String(255), nullable=True)
    language_id: Mapped[int | None] = mapped_column(nullable=True)
    language_code: Mapped[str | None] = mapped_column(String(10), nullable=True)
    language_name: Mapped[str | None] = mapped_column(String(100), nullable=True)
    youtube_video_id: Mapped[str | None] = mapped_column(String(20), nullable=True)
    duration_seconds: Mapped[int | None] = mapped_column(nullable=True)
    thumbnail_url: Mapped[str | None] = mapped_column(Text, nullable=True)
    play_count: Mapped[int | None] = mapped_column(BigInteger, nullable=True)
    source: Mapped[str | None] = mapped_column(String(50), nullable=True)
    confidence_score: Mapped[float | None] = mapped_column(Float, nullable=True)
    embed_failure_rate: Mapped[float | None] = mapped_column(Float, nullable=True)
    playback_sources: Mapped[list[dict[str, Any]] | None] = mapped_column(JSONB, nullable=True)
    genre_names: Mapped[list[str] | None] = mapped_column(ARRAY(String()), nullable=True)
    created_at: Mapped[datetime | None] = mapped_column(nullable=True)
    updated_at: Mapped[datetime | None] = mapped_column(nullable=True)
