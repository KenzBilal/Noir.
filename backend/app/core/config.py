from functools import lru_cache
import json

from pydantic import field_validator, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", case_sensitive=False)

    app_name: str = "Noir API"
    app_env: str = "development"
    api_v1_prefix: str = "/v1"

    database_url: str = "postgresql+asyncpg://noir:noir@localhost:5432/noir"
    sync_database_url: str = "postgresql+psycopg://noir:noir@localhost:5432/noir"
    supabase_url: str | None = None
    supabase_anon_key: str | None = None
    supabase_publishable_key: str | None = None
    supabase_service_role_key: str | None = None
    supabase_region: str | None = None
    supabase_db_password: str | None = None

    redis_url: str = "redis://localhost:6379/0"
    elasticsearch_url: str = "http://localhost:9200"

    cors_origins: list[str] = []

    jwt_secret: str = "change-me"
    jwt_algorithm: str = "HS256"
    jwt_access_token_minutes: int = 15
    jwt_refresh_token_days: int = 7

    cache_ttl_search_seconds: int = 900
    cache_ttl_trending_seconds: int = 86400
    cache_ttl_autocomplete_seconds: int = 300

    @field_validator("cors_origins", mode="before")
    @classmethod
    def parse_cors_origins(cls, value: object) -> list[str]:
        if value is None:
            return []
        if isinstance(value, str):
            try:
                parsed = json.loads(value)
            except json.JSONDecodeError:
                parsed = None
            if isinstance(parsed, list):
                return [str(item).strip() for item in parsed if str(item).strip()]
            return [item.strip() for item in value.split(",") if item.strip()]
        if isinstance(value, list):
            return [str(item).strip() for item in value if str(item).strip()]
        return []

    @model_validator(mode="after")
    def resolve_database_urls(self) -> "Settings":
        password = self.supabase_db_password
        if not password:
            return self

        updates: dict[str, str] = {}
        for key in ("database_url", "sync_database_url"):
            value = getattr(self, key)
            if "[YOUR-PASSWORD]" in value:
                value = value.replace("[YOUR-PASSWORD]", password)
            if "${SUPABASE_DB_PASSWORD}" in value:
                value = value.replace("${SUPABASE_DB_PASSWORD}", password)
            updates[key] = value

        return self.model_copy(update=updates)


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    return Settings()


settings = get_settings()
