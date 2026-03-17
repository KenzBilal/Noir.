# Noir. — Backend & Supabase Context

## Supabase Credentials
```
URL:      https://peziqkpifsthdvxuswbo.supabase.co
Anon Key: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBlemlxa3BpZnN0aGR2eHVzd2JvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzM2MjgxOTUsImV4cCI6MjA4OTIwNDE5NX0.-bSmV2uS2g4Z9scvMnDjPpvPKSV8SFqRDQpzn_Y_v90
Region:   ap-south-1
DB:       PostgreSQL 17.6
```

⚠️ NEVER use service_role key in Flutter. Only anon key.

---

## Database Schema

### Core Tables
```sql
songs          -- id, title, slug, artist_id, album_id, language_id,
               -- youtube_video_id, playback_sources(JSONB), duration_seconds,
               -- thumbnail_url, play_count, confidence_score(0-100),
               -- embed_failure_rate, source, isrc, embedding(vector 768),
               -- search_vector(tsvector)

artists        -- id, name, slug, country, profile_image_url, bio, verified,
               -- external_ids(JSONB)

albums         -- id, artist_id, title, slug, release_year, cover_image_url

languages      -- id(smallserial), code(char 10), name

genres         -- id(smallserial), name, slug

song_genres    -- song_id, genre_id (many-to-many)
```

### User Tables
```sql
user_profiles  -- id(→auth.users), username, display_name, avatar_url,
               -- preferred_language_id, region_code, onboarding_complete

playlists      -- id, user_id, name, description, is_public, cover_image_url

playlist_songs -- playlist_id, song_id, position, added_at

play_history   -- id, user_id, song_id, played_at, play_source, completed

liked_songs    -- user_id, song_id, liked_at
```

### System Tables
```sql
ingestion_events    -- id, event_type, source, raw_payload(JSONB), status,
                    -- song_id, error_message, retry_count

demand_fetch_queue  -- id, query, query_hash, status, requested_by,
                    -- result_song_id

curation_reports    -- id, song_id, reporter_user_id, reason_code, comment,
                    -- status, priority, resolved_by, resolution_note

playback_failures   -- id, song_id, source_type, error_code, user_region

search_logs         -- id, query_hash, language_filter, genre_filter,
                    -- result_count, cache_hit, response_ms
```

### Key View
```sql
song_details   -- Pre-joined: all song fields + artist_name, artist_slug,
               -- artist_image, album_title, album_cover, language_code,
               -- language_name, genre_names(text[])
```

### Stored Functions
```sql
search_similar_songs(query_embedding vector, language_filter, result_limit)
  → Returns songs ordered by cosine similarity

increment_play_count(song_id uuid)
  → Atomically increments play_count

update_embed_failure_rate(song_id uuid)
  → Recalculates embed_failure_rate from recent failures
```

---

## Flutter Supabase Patterns

### Initialize (main.dart)
```dart
await Supabase.initialize(
  url: 'https://peziqkpifsthdvxuswbo.supabase.co',
  anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
);
final supabase = Supabase.instance.client;
```

### Query Patterns
```dart
// All songs (home feed)
await supabase
  .from('song_details')
  .select('*')
  .order('play_count', ascending: false)
  .limit(20);

// Search by title
await supabase
  .from('song_details')
  .select('*')
  .ilike('title', '%$query%')
  .limit(20);

// Filter by language
  .eq('language_code', 'hi')

// Filter by genre (array contains)
  .contains('genre_names', ['Bollywood'])

// Get single song
await supabase
  .from('song_details')
  .select('*')
  .eq('id', songId)
  .single();

// Get artist
await supabase
  .from('artists')
  .select('*')
  .eq('id', artistId)
  .single();

// Artist songs
await supabase
  .from('song_details')
  .select('*')
  .eq('artist_id', artistId)
  .order('play_count', ascending: false);

// Trending
await supabase
  .from('song_details')
  .select('*')
  .order('play_count', ascending: false)
  .limit(10);

// All genres
await supabase.from('genres').select('*');

// All languages
await supabase.from('languages').select('*');

// Like a song (authenticated)
await supabase.from('liked_songs').insert({
  'user_id': supabase.auth.currentUser!.id,
  'song_id': songId,
});

// Log search
await supabase.from('search_logs').insert({
  'query_hash': sha256Hash,
  'result_count': count,
  'cache_hit': false,
  'response_ms': elapsed,
});
```

---

## playback_sources JSON Structure
```json
[
  {
    "type": "youtube",
    "id": "IJq0aryzmTU",
    "url": null,
    "region_blocked": false,
    "last_verified": "2026-03-16T00:00:00Z"
  },
  {
    "type": "soundcloud",
    "id": "sc_track_id",
    "url": "https://soundcloud.com/...",
    "region_blocked": false,
    "last_verified": null
  }
]
```

### Playback Priority
1. `youtube` → YouTube IFrame
2. `soundcloud` → SoundCloud oEmbed
3. `apple_preview` → 30s Apple Music preview
4. `deezer_preview` → 30s Deezer preview
5. Deep link to YouTube app (last resort)

---

## FastAPI Backend

### Base URL (local dev)
```
http://127.0.0.1:8000
```

### Endpoints
```
GET /health
GET /v1/search?q={query}&lang={code}&genre={name}&page={n}&page_size={n}
GET /v1/songs/{id}
GET /v1/artists/{id}
GET /v1/trending?lang={code}&limit={n}
GET /v1/autocomplete?q={prefix}
GET /v1/languages
GET /v1/genres
POST /v1/report
PATCH /v1/songs/{id}/playback-failure
```

### Run backend
```bash
cd ~/Documents/Projects/Noir/backend
source ../venv/bin/activate
PYTHONPATH=. uvicorn app.main:app --reload
```

---

## Row Level Security
All public catalog tables (songs, artists, albums, languages, genres, song_genres, song_details view) → public SELECT allowed via RLS policy.

User tables (user_profiles, playlists, play_history, liked_songs, curation_reports) → authenticated users can only read/write their own rows via `(SELECT auth.uid()) = user_id` pattern.

System tables (ingestion_events, demand_fetch_queue, search_logs, playback_failures) → service role only.
