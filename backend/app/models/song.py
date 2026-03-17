import uuid
from datetime import datetime
from typing import TYPE_CHECKING, Any

from sqlalchemy import BigInteger, CheckConstraint, Float, ForeignKey, Integer, String, Text
from sqlalchemy.dialects.postgresql import JSONB, TSVECTOR, UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy.sql import func

from app.db.base import Base
from app.models._types import Vector

if TYPE_CHECKING:
    from app.models.album import Album
    from app.models.artist import Artist
    from app.models.genre import Genre
    from app.models.language import Language


class Song(Base):
    __tablename__ = "songs"
    __table_args__ = (
        CheckConstraint(
            "confidence_score IS NULL OR (confidence_score >= 0 AND confidence_score <= 100)",
            name="songs_confidence_score_range",
        ),
    )

    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    title: Mapped[str] = mapped_column(String(255), nullable=False, index=True)
    artist_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("artists.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    album_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("albums.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
    language_id: Mapped[int] = mapped_column(
        Integer,
        ForeignKey("languages.id", ondelete="RESTRICT"),
        nullable=False,
        index=True,
    )
    youtube_video_id: Mapped[str | None] = mapped_column(String(20), nullable=True, unique=True)
    duration_seconds: Mapped[int | None] = mapped_column(Integer, nullable=True)
    thumbnail_url: Mapped[str | None] = mapped_column(Text, nullable=True)
    play_count: Mapped[int] = mapped_column(BigInteger, nullable=False, server_default="0")
    source: Mapped[str] = mapped_column(String(50), nullable=False, server_default="ingestion")
    playback_sources: Mapped[list[dict[str, Any]]] = mapped_column(
        JSONB,
        nullable=False,
        server_default="[]",
    )
    embedding: Mapped[Any | None] = mapped_column(Vector(768), nullable=True)
    confidence_score: Mapped[float | None] = mapped_column(Float, nullable=True)
    embed_failure_rate: Mapped[float] = mapped_column(Float, nullable=False, server_default="0")
    search_vector: Mapped[str | None] = mapped_column(TSVECTOR, nullable=True)
    created_at: Mapped[datetime] = mapped_column(nullable=False, server_default=func.now())
    updated_at: Mapped[datetime] = mapped_column(nullable=False, server_default=func.now(), onupdate=func.now())

    artist: Mapped["Artist"] = relationship(back_populates="songs")
    album: Mapped["Album | None"] = relationship(back_populates="songs")
    language: Mapped["Language"] = relationship(back_populates="songs")
    genres: Mapped[list["Genre"]] = relationship(secondary="song_genres", back_populates="songs")
