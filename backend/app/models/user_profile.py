import uuid
from datetime import datetime
from typing import TYPE_CHECKING

from sqlalchemy import ForeignKey, String, Text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy.sql import func

from app.db.base import Base

if TYPE_CHECKING:
    from app.models.curation_report import CurationReport
    from app.models.liked_song import LikedSong
    from app.models.play_history import PlayHistory
    from app.models.playlist import Playlist


class UserProfile(Base):
    __tablename__ = "user_profiles"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("auth.users.id", ondelete="CASCADE"),
        primary_key=True,
    )
    username: Mapped[str | None] = mapped_column(String(64), nullable=True, unique=True)
    display_name: Mapped[str | None] = mapped_column(String(120), nullable=True)
    avatar_url: Mapped[str | None] = mapped_column(Text, nullable=True)
    preferred_language_code: Mapped[str | None] = mapped_column(String(10), nullable=True)
    created_at: Mapped[datetime] = mapped_column(nullable=False, server_default=func.now())
    updated_at: Mapped[datetime] = mapped_column(nullable=False, server_default=func.now(), onupdate=func.now())

    playlists: Mapped[list["Playlist"]] = relationship(back_populates="user")
    likes: Mapped[list["LikedSong"]] = relationship(back_populates="user")
    play_history: Mapped[list["PlayHistory"]] = relationship(back_populates="user")
    reports: Mapped[list["CurationReport"]] = relationship(
        back_populates="reporter",
        foreign_keys="CurationReport.reporter_user_id",
    )
