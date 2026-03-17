# Noir Copilot Context

I am building **Noir**, a global music discovery app.

## Supabase

- Project URL: `https://peziqkpifsthdvxuswbo.supabase.co`
- Region: `ap-south-1` (Mumbai)
- PostgreSQL: `17.6`

## Backend Stack

- FastAPI
- SQLAlchemy async
- PostgreSQL (Supabase)

## Database Objects

Core tables:

- songs
- artists
- albums
- languages
- genres
- song_genres
- user_profiles
- playlists
- playlist_songs
- play_history
- liked_songs
- ingestion_events
- demand_fetch_queue
- curation_reports
- playback_failures
- search_logs

View:

- song_details

Extensions enabled:

- uuid-ossp
- vector (pgvector)
- pg_trgm

Helper functions:

- search_similar_songs()
- increment_play_count()
- update_embed_failure_rate()

Security:

- Full RLS policies enabled on user-owned tables.
- Keep `service_role` keys server-side only; never expose in client apps.
