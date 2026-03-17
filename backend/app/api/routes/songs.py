import uuid

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.db.models.song import Song
from app.db.session import get_db_session
from app.schemas.music import PlaybackResponse, SongDetail

router = APIRouter()


@router.get("/songs/{song_id}", response_model=SongDetail)
async def get_song(song_id: uuid.UUID, db: AsyncSession = Depends(get_db_session)) -> SongDetail:
    stmt = (
        select(Song)
        .where(Song.id == song_id)
        .options(
            selectinload(Song.artist),
            selectinload(Song.album),
            selectinload(Song.language),
            selectinload(Song.genres),
        )
    )
    result = await db.execute(stmt)
    song = result.scalar_one_or_none()
    if song is None:
        raise HTTPException(status_code=404, detail="Song not found")

    return SongDetail(
        id=song.id,
        title=song.title,
        artist_id=song.artist.id,
        artist_name=song.artist.name,
        album_id=song.album.id if song.album else None,
        album_title=song.album.title if song.album else None,
        language_id=song.language.id,
        language_code=song.language.code,
        language_name=song.language.name,
        youtube_video_id=song.youtube_video_id,
        duration_seconds=song.duration_seconds,
        thumbnail_url=song.thumbnail_url,
        play_count=song.play_count,
        source=song.source,
        confidence_score=song.confidence_score,
        genres=[genre.name for genre in song.genres],
        created_at=song.created_at,
        updated_at=song.updated_at,
    )


@router.get("/songs/{song_id}/playback", response_model=PlaybackResponse)
async def get_playback(song_id: uuid.UUID, db: AsyncSession = Depends(get_db_session)) -> PlaybackResponse:
    stmt = select(Song.id, Song.youtube_video_id).where(Song.id == song_id)
    result = await db.execute(stmt)
    row = result.first()
    if row is None:
        raise HTTPException(status_code=404, detail="Song not found")

    return PlaybackResponse(
        song_id=row.id,
        youtube_video_id=row.youtube_video_id,
        embed_url=f"https://www.youtube.com/embed/{row.youtube_video_id}",
    )
