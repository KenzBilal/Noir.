import uuid
from datetime import datetime
from typing import TYPE_CHECKING

from sqlalchemy import ForeignKey
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy.sql import func

from app.db.base import Base

if TYPE_CHECKING:
    from app.models.song import Song
    from app.models.user_profile import UserProfile


class LikedSong(Base):
    __tablename__ = "liked_songs"

    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("user_profiles.id", ondelete="CASCADE"),
        primary_key=True,
    )
    song_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("songs.id", ondelete="CASCADE"),
        primary_key=True,
    )
    liked_at: Mapped[datetime] = mapped_column(nullable=False, server_default=func.now())

    user: Mapped["UserProfile"] = relationship(back_populates="likes")
    song: Mapped["Song"] = relationship()
