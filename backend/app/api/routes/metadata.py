from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.db.models.genre import Genre
from app.db.models.language import Language
from app.db.session import get_db_session
from app.schemas.music import GenreResponse, LanguageResponse

router = APIRouter()


@router.get("/languages", response_model=list[LanguageResponse])
async def list_languages(db: AsyncSession = Depends(get_db_session)) -> list[LanguageResponse]:
    result = await db.execute(select(Language).order_by(Language.name.asc()))
    rows = result.scalars().all()
    return [LanguageResponse(id=row.id, code=row.code, name=row.name) for row in rows]


@router.get("/genres", response_model=list[GenreResponse])
async def list_genres(db: AsyncSession = Depends(get_db_session)) -> list[GenreResponse]:
    result = await db.execute(select(Genre).order_by(Genre.name.asc()))
    rows = result.scalars().all()
    return [GenreResponse(id=row.id, name=row.name) for row in rows]
