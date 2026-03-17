import uuid

from fastapi import APIRouter, Depends, HTTPException, Query

from app.db.session import get_db_session
from app.schemas.v1 import ArtistWithSongsResponse, SongDetailOut
from supabase import Client

router = APIRouter()


@router.get("/artists/{artist_id}", response_model=ArtistWithSongsResponse)
async def get_artist_with_songs(
    artist_id: uuid.UUID,
    limit: int = Query(default=50, ge=1, le=200),
    supabase: Client = Depends(get_db_session),
) -> ArtistWithSongsResponse:
    try:
        artist_response = supabase.table("artists").select("*").eq("id", str(artist_id)).single().execute()
    except Exception as exc:
        message = str(exc)
        if "0 rows" in message or "JSON object requested" in message:
            raise HTTPException(status_code=404, detail="Artist not found") from exc
        raise HTTPException(status_code=502, detail="Supabase query failed") from exc

    artist = artist_response.data

    if artist is None:
        raise HTTPException(status_code=404, detail="Artist not found")

    songs_response = (
        supabase.table("song_details")
        .select("*")
        .eq("artist_id", str(artist_id))
        .order("play_count", desc=True)
        .order("title")
        .limit(limit)
        .execute()
    )
    songs = songs_response.data or []

    return ArtistWithSongsResponse(
        artist_id=uuid.UUID(artist["id"]),
        artist_name=artist["name"],
        country=artist.get("country"),
        profile_image_url=artist.get("profile_image_url"),
        songs=[SongDetailOut.model_validate(song) for song in songs],
    )
