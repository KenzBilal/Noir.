import hashlib
import json
from typing import Any

from redis.asyncio import Redis


def build_search_cache_key(query: str, lang: str | None, genre: int | None, limit: int) -> str:
    payload = f"{query.strip().lower()}|{lang or ''}|{genre or ''}|{limit}"
    return f"search:{hashlib.sha256(payload.encode('utf-8')).hexdigest()}"


def build_trending_cache_key(lang: str | None, limit: int) -> str:
    return f"trending:{(lang or 'all').lower()}:{limit}"


def build_autocomplete_cache_key(prefix: str) -> str:
    return f"autocomplete:{prefix.strip().lower()}"


async def get_cached_json(redis: Redis | None, key: str) -> Any | None:
    if redis is None:
        return None
    cached = await redis.get(key)
    if not cached:
        return None
    return json.loads(cached)


async def set_cached_json(redis: Redis | None, key: str, value: Any, ttl: int) -> None:
    if redis is None:
        return
    await redis.set(key, json.dumps(value, default=str), ex=ttl)
