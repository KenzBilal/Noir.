"""Initial Noir core schema.

Revision ID: 20260316_01
Revises:
Create Date: 2026-03-16 00:00:00
"""

from typing import Sequence

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

# revision identifiers, used by Alembic.
revision: str = "20260316_01"
down_revision: str | None = None
branch_labels: Sequence[str] | None = None
depends_on: Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "artists",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True, nullable=False),
        sa.Column("name", sa.String(length=255), nullable=False),
        sa.Column("country", sa.String(length=100), nullable=True),
        sa.Column("profile_image_url", sa.Text(), nullable=True),
        sa.Column("created_at", sa.TIMESTAMP(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.Column("updated_at", sa.TIMESTAMP(timezone=True), server_default=sa.text("now()"), nullable=False),
    )

    op.create_table(
        "languages",
        sa.Column("id", sa.SmallInteger(), primary_key=True, autoincrement=True, nullable=False),
        sa.Column("code", sa.String(length=10), nullable=False),
        sa.Column("name", sa.String(length=100), nullable=False),
        sa.UniqueConstraint("code", name="uq_languages_code"),
    )

    op.create_table(
        "genres",
        sa.Column("id", sa.SmallInteger(), primary_key=True, autoincrement=True, nullable=False),
        sa.Column("name", sa.String(length=100), nullable=False),
        sa.UniqueConstraint("name", name="uq_genres_name"),
    )

    op.create_table(
        "albums",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True, nullable=False),
        sa.Column("artist_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("title", sa.String(length=255), nullable=False),
        sa.Column("release_year", sa.SmallInteger(), nullable=True),
        sa.Column("cover_image_url", sa.Text(), nullable=True),
        sa.Column("created_at", sa.TIMESTAMP(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.ForeignKeyConstraint(["artist_id"], ["artists.id"], ondelete="CASCADE"),
    )

    op.create_table(
        "songs",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True, nullable=False),
        sa.Column("title", sa.String(length=255), nullable=False),
        sa.Column("artist_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("album_id", postgresql.UUID(as_uuid=True), nullable=True),
        sa.Column("language_id", sa.SmallInteger(), nullable=False),
        sa.Column("youtube_video_id", sa.String(length=20), nullable=False),
        sa.Column("duration_seconds", sa.Integer(), nullable=True),
        sa.Column("thumbnail_url", sa.Text(), nullable=True),
        sa.Column("play_count", sa.BigInteger(), server_default="0", nullable=False),
        sa.Column("source", sa.String(length=50), nullable=False),
        sa.Column("confidence_score", sa.SmallInteger(), nullable=True),
        sa.Column("created_at", sa.TIMESTAMP(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.Column("updated_at", sa.TIMESTAMP(timezone=True), server_default=sa.text("now()"), nullable=False),
        sa.CheckConstraint(
            "confidence_score IS NULL OR (confidence_score >= 0 AND confidence_score <= 100)",
            name="ck_songs_confidence_score_range",
        ),
        sa.ForeignKeyConstraint(["artist_id"], ["artists.id"], ondelete="CASCADE"),
        sa.ForeignKeyConstraint(["album_id"], ["albums.id"], ondelete="SET NULL"),
        sa.ForeignKeyConstraint(["language_id"], ["languages.id"], ondelete="RESTRICT"),
        sa.UniqueConstraint("youtube_video_id", name="uq_songs_youtube_video_id"),
    )

    op.create_table(
        "song_genres",
        sa.Column("song_id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("genre_id", sa.SmallInteger(), nullable=False),
        sa.ForeignKeyConstraint(["song_id"], ["songs.id"], ondelete="CASCADE"),
        sa.ForeignKeyConstraint(["genre_id"], ["genres.id"], ondelete="CASCADE"),
        sa.PrimaryKeyConstraint("song_id", "genre_id", name="pk_song_genres"),
    )

    op.create_index("ix_artists_name", "artists", ["name"], unique=False)
    op.create_index("ix_albums_artist_id", "albums", ["artist_id"], unique=False)
    op.create_index("ix_songs_title", "songs", ["title"], unique=False)
    op.create_index("ix_songs_artist_id", "songs", ["artist_id"], unique=False)
    op.create_index("ix_songs_album_id", "songs", ["album_id"], unique=False)
    op.create_index("ix_songs_language_id", "songs", ["language_id"], unique=False)
    op.execute("CREATE INDEX ix_songs_play_count_desc ON songs (play_count DESC)")


def downgrade() -> None:
    op.drop_index("ix_songs_play_count_desc", table_name="songs")
    op.drop_index("ix_songs_language_id", table_name="songs")
    op.drop_index("ix_songs_album_id", table_name="songs")
    op.drop_index("ix_songs_artist_id", table_name="songs")
    op.drop_index("ix_songs_title", table_name="songs")
    op.drop_index("ix_albums_artist_id", table_name="albums")
    op.drop_index("ix_artists_name", table_name="artists")

    op.drop_table("song_genres")
    op.drop_table("songs")
    op.drop_table("albums")
    op.drop_table("genres")
    op.drop_table("languages")
    op.drop_table("artists")
