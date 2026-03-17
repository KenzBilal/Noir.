import uuid

from fastapi import APIRouter, Depends, HTTPException

from app.db.session import get_db_session
from app.schemas.v1 import SongDetailOut
from supabase import Client

router = APIRouter()


@router.get("/songs/{song_id}", response_model=SongDetailOut)
async def get_song_detail(song_id: uuid.UUID, supabase: Client = Depends(get_db_session)) -> SongDetailOut:
    try:
        response = supabase.table("song_details").select("*").eq("id", str(song_id)).single().execute()
    except Exception as exc:
        message = str(exc)
        if "0 rows" in message or "JSON object requested" in message:
            raise HTTPException(status_code=404, detail="Song not found") from exc
        raise HTTPException(status_code=502, detail="Supabase query failed") from exc

    song = response.data

    if song is None:
        raise HTTPException(status_code=404, detail="Song not found")

    return SongDetailOut.model_validate(song)
