import uuid

from fastapi.testclient import TestClient

from app.db.session import get_db_session
from app.main import app


class FakeResult:
    def __init__(self, data=None, count=None):
        self.data = data or []
        self.count = count


class FakeQuery:
    def __init__(self, response):
        self._response = response

    def select(self, *_args, **_kwargs):
        return self

    def ilike(self, *_args, **_kwargs):
        return self

    def eq(self, *_args, **_kwargs):
        return self

    def contains(self, *_args, **_kwargs):
        return self

    def range(self, *_args, **_kwargs):
        return self

    def execute(self):
        return self._response


class FakeSupabaseClient:
    def __init__(self, response):
        self._response = response

    def table(self, *_args, **_kwargs):
        return FakeQuery(self._response)


def test_search_returns_paginated_song_details() -> None:
    song_id = uuid.uuid4()
    artist_id = uuid.uuid4()

    fake_song = {
        "id": str(song_id),
        "title": "Skyline Dreams",
        "artist_id": str(artist_id),
        "artist_name": "Nova Echo",
        "album_id": None,
        "album_title": None,
        "language_id": 1,
        "language_code": "en",
        "language_name": "English",
        "youtube_video_id": "dQw4w9WgXcQ",
        "duration_seconds": 212,
        "thumbnail_url": "https://img.youtube.com/vi/dQw4w9WgXcQ/default.jpg",
        "play_count": 5200,
        "source": "seed",
        "confidence_score": 92.5,
        "embed_failure_rate": 0.0,
        "playback_sources": [{"provider": "youtube", "video_id": "dQw4w9WgXcQ"}],
        "genre_names": ["Pop"],
        "created_at": None,
        "updated_at": None,
    }

    fake_supabase = FakeSupabaseClient(FakeResult(data=[fake_song], count=1))

    def override_get_db_session():
        return fake_supabase

    app.dependency_overrides[get_db_session] = override_get_db_session
    try:
        with TestClient(app) as client:
            response = client.get("/v1/search?q=skyline&page=1&page_size=20")
    finally:
        app.dependency_overrides.clear()

    assert response.status_code == 200
    body = response.json()
    assert body["query"] == "skyline"
    assert body["page"] == 1
    assert body["page_size"] == 20
    assert body["total"] == 1
    assert len(body["items"]) == 1
    assert body["items"][0]["id"] == str(song_id)
    assert body["items"][0]["artist_name"] == "Nova Echo"


def test_search_requires_query_param() -> None:
    with TestClient(app) as client:
        response = client.get("/v1/search")

    assert response.status_code == 422
