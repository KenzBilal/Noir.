# Noir (Phase 1 Backend Foundation)

This repository now contains a working Phase 1 backend baseline derived from `Noir_TechSpec_v1.1.docx`.

## Implemented

- FastAPI service with versioned API prefix (`/v1`)
- SQLAlchemy async models for core music schema:
  - `artists`, `albums`, `languages`, `songs`, `genres`, `song_genres`
- Alembic migration (`20260316_01`) for initial schema + indexes
- Redis cache hooks for:
  - `/search`
  - `/trending`
  - `/autocomplete`
- MVP read endpoints from the spec:
  - `GET /v1/health`
  - `GET /v1/search`
  - `GET /v1/songs/{id}`
  - `GET /v1/songs/{id}/playback`
  - `GET /v1/trending`
  - `GET /v1/autocomplete`
  - `GET /v1/artists/{id}`
  - `GET /v1/languages`
  - `GET /v1/genres`
- Celery app scaffold for crawler workers
- Docker Compose stack for local development:
  - Postgres 15
  - Redis 7
  - Elasticsearch 8
  - FastAPI API container
- Seed script for initial languages, genres, and sample songs

## Run Locally

1. Start stack:

```bash
make up
```

2. View API docs:

- `http://localhost:8000/docs`

3. Seed baseline metadata:

```bash
make seed
```

4. Run tests:

```bash
make test
```

## Project Layout

- `backend/app/main.py`: FastAPI app setup
- `backend/app/api/routes/`: Endpoint handlers
- `backend/app/db/models/`: SQLAlchemy models
- `backend/alembic/`: Migration config and versions
- `backend/scripts/seed_data.py`: Seed script
- `docker-compose.yml`: Local multi-service stack

## Notes

- External API integrations (YouTube, Spotify, MusicBrainz, LastFM) are not yet wired.
- Write/auth/reporting endpoints (`POST /report`, JWT flows, user accounts, playlists) are intentionally deferred to later phases in the roadmap.
- Elasticsearch indexing pipeline and crawler scheduling are scaffolded but not yet implemented.

## Supabase Configuration (Noir)

- Region: `ap-south-1` (Mumbai)
- PostgreSQL: `17.6`
- Project URL: `https://peziqkpifsthdvxuswbo.supabase.co`

Configured environment keys in both `.env` (project root) and `backend/.env`:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `SUPABASE_PUBLISHABLE_KEY`
- `SUPABASE_SERVICE_ROLE_KEY`
- `SUPABASE_REGION`
- `SUPABASE_DB_PASSWORD`
- `DATABASE_URL`
- `SYNC_DATABASE_URL`

Important:

- Set `SUPABASE_DB_PASSWORD` to your actual DB password from Supabase.
- Keep `SUPABASE_SERVICE_ROLE_KEY` server-side only. Never ship it to Flutter/mobile clients.
- The repository ignores `backend/.env`, so local secrets are not committed.
