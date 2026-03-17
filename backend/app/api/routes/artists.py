import uuid

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.db.models.artist import Artist
from app.db.models.song import Song
from app.db.session import get_db_session
from app.schemas.music import ArtistDetail, ArtistTrack

router = APIRouter()


@router.get("/artists/{artist_id}", response_model=ArtistDetail)
async def get_artist(
    artist_id: uuid.UUID,
    top_tracks: int = Query(default=10, ge=1, le=50),
    db: AsyncSession = Depends(get_db_session),
) -> ArtistDetail:
    artist_result = await db.execute(select(Artist).where(Artist.id == artist_id))
    artist = artist_result.scalar_one_or_none()
    if artist is None:
        raise HTTPException(status_code=404, detail="Artist not found")

    tracks_result = await db.execute(
        select(Song)
        .where(Song.artist_id == artist_id)
        .order_by(Song.play_count.desc(), Song.title.asc())
        .limit(top_tracks)
    )
    tracks = tracks_result.scalars().all()

    return ArtistDetail(
        id=artist.id,
        name=artist.name,
        country=artist.country,
        profile_image_url=artist.profile_image_url,
        top_tracks=[
            ArtistTrack(
                id=track.id,
                title=track.title,
                youtube_video_id=track.youtube_video_id,
                play_count=track.play_count,
            )
            for track in tracks
        ],
    )
