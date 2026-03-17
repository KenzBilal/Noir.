import asyncio
from collections.abc import Sequence

from sqlalchemy import select

from app.db.models.artist import Artist
from app.db.models.genre import Genre
from app.db.models.language import Language
from app.db.models.song import Song
from app.db.session import SessionLocal

LANGUAGES: Sequence[tuple[str, str]] = (
    ("en", "English"),
    ("hi", "Hindi"),
    ("pa", "Punjabi"),
    ("es", "Spanish"),
    ("ar", "Arabic"),
    ("ja", "Japanese"),
    ("ko", "Korean"),
    ("ta", "Tamil"),
    ("tr", "Turkish"),
)

GENRES: Sequence[str] = (
    "Pop",
    "Classical",
    "Hip-Hop",
    "Rock",
    "Electronic",
    "Folk",
    "Jazz",
)

SAMPLE_SONGS: Sequence[dict[str, object]] = (
    {
        "title": "Skyline Dreams",
        "artist": "Nova Echo",
        "language_code": "en",
        "youtube_video_id": "dQw4w9WgXcQ",
        "duration_seconds": 212,
        "play_count": 5200,
        "source": "seed",
    },
    {
        "title": "Raat Ki Dhoop",
        "artist": "Aarav Singh",
        "language_code": "hi",
        "youtube_video_id": "5NV6Rdv1a3I",
        "duration_seconds": 198,
        "play_count": 7400,
        "source": "seed",
    },
    {
        "title": "Luna Roja",
        "artist": "Marisol Vega",
        "language_code": "es",
        "youtube_video_id": "3JZ_D3ELwOQ",
        "duration_seconds": 205,
        "play_count": 6300,
        "source": "seed",
    },
)


async def seed_languages() -> None:
    async with SessionLocal() as session:
        for code, name in LANGUAGES:
            exists = await session.execute(select(Language).where(Language.code == code))
            if exists.scalar_one_or_none() is None:
                session.add(Language(code=code, name=name))
        await session.commit()


async def seed_genres() -> None:
    async with SessionLocal() as session:
        for name in GENRES:
            exists = await session.execute(select(Genre).where(Genre.name == name))
            if exists.scalar_one_or_none() is None:
                session.add(Genre(name=name))
        await session.commit()


async def get_or_create_artist(session, name: str) -> Artist:
    result = await session.execute(select(Artist).where(Artist.name == name))
    artist = result.scalar_one_or_none()
    if artist is None:
        artist = Artist(name=name)
        session.add(artist)
        await session.flush()
    return artist


async def seed_songs() -> None:
    async with SessionLocal() as session:
        languages_result = await session.execute(select(Language))
        language_by_code = {language.code: language for language in languages_result.scalars().all()}

        for item in SAMPLE_SONGS:
            existing_song = await session.execute(
                select(Song).where(Song.youtube_video_id == str(item["youtube_video_id"]))
            )
            if existing_song.scalar_one_or_none() is not None:
                continue

            language = language_by_code.get(str(item["language_code"]))
            if language is None:
                continue

            artist = await get_or_create_artist(session, str(item["artist"]))
            session.add(
                Song(
                    title=str(item["title"]),
                    artist_id=artist.id,
                    language_id=language.id,
                    youtube_video_id=str(item["youtube_video_id"]),
                    duration_seconds=int(item["duration_seconds"]),
                    play_count=int(item["play_count"]),
                    source=str(item["source"]),
                )
            )

        await session.commit()


async def main() -> None:
    await seed_languages()
    await seed_genres()
    await seed_songs()
    print("Seed complete")


if __name__ == "__main__":
    asyncio.run(main())
