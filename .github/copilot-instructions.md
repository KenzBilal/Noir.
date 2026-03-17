# Noir. — GitHub Copilot Instructions


## Copilot Behavior Rules (ALWAYS FOLLOW)

- **One file at a time** — only create or edit the single file mentioned in the prompt
- **Stop after completing the requested file** — do not continue to other files
- **Do not run flutter analyze** — never loop on analyzer warnings
- **Do not modify pubspec.yaml** unless explicitly asked
- **Do not modify AndroidManifest.xml** unless explicitly asked
- **Do not create test files** unless explicitly asked
- **Do not add comments** explaining what the code does — keep code clean
- **If a task is large**, split it into steps and ask before continuing
- **Never regenerate working code** — only edit what is specifically requested
- **Always use existing AppTheme tokens** — never introduce new colors
- **Always use existing GoogleFonts calls** — never add new font imports

## Project Overview
Noir. is a global music discovery and streaming app built with Flutter (mobile) and FastAPI (backend), connected to Supabase (PostgreSQL + pgvector). The app uses YouTube IFrame API for playback. The design language is strictly NOIR monochromatic.

---

## Stack

| Layer | Technology |
|---|---|
| Mobile | Flutter 3.x (Dart) |
| Backend | FastAPI (Python 3.11+) |
| Database | Supabase (PostgreSQL 17 + pgvector) |
| Cache | Upstash Redis |
| Auth | Supabase Auth |
| Playback | YouTube IFrame API |
| State | Provider + ChangeNotifier |
| Navigation | GoRouter |
| Fonts | Bebas Neue, DM Mono, Playfair Display (Google Fonts) |

---

## Supabase Project
- **Project:** Noir. (formerly Fusic)
- **URL:** `https://peziqkpifsthdvxuswbo.supabase.co`
- **Region:** ap-south-1 (Mumbai)
- **Anon Key:** `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBlemlxa3BpZnN0aGR2eHVzd2JvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzM2MjgxOTUsImV4cCI6MjA4OTIwNDE5NX0.-bSmV2uS2g4Z9scvMnDjPpvPKSV8SFqRDQpzn_Y_v90`

## Database Tables
songs, artists, albums, languages, genres, song_genres, user_profiles, playlists, playlist_songs, play_history, liked_songs, ingestion_events, demand_fetch_queue, curation_reports, playback_failures, search_logs

## Key View
`song_details` — pre-joined view with artist, album, language, genre_names array

---

## Design System (NOIR — NON-NEGOTIABLE)

### Color Tokens
```dart
// ALWAYS use AppTheme.* tokens — NEVER hardcode colors
static const Color black   = Color(0xFF0A0A0A); // background
static const Color white   = Color(0xFFF5F5F0); // text, icons
static const Color g90     = Color(0xFF1A1A1A); // card bg
static const Color g80     = Color(0xFF2A2A2A); // borders, elevated
static const Color g60     = Color(0xFF4A4A4A); // secondary borders
static const Color g40     = Color(0xFF7A7A7A); // secondary text
static const Color g20     = Color(0xFFC0C0C0); // muted text
static const Color accent  = Color(0xFFFF0000); // ONLY for playing state
```

### Typography — STRICT HIERARCHY
```dart
// Display / Section titles → Bebas Neue
GoogleFonts.bebasNeue(fontSize: 26, letterSpacing: 3, color: AppTheme.white)

// Labels / Badges / Meta / Nav / Buttons → DM Mono
GoogleFonts.dmMono(fontSize: 10, letterSpacing: 2, color: AppTheme.g40)

// Italic subtitles / Italic names only → Playfair Display
GoogleFonts.playfairDisplay(fontStyle: FontStyle.italic, fontSize: 18)

// Body text → DM Mono
GoogleFonts.dmMono(fontSize: 12, letterSpacing: 0.5, color: AppTheme.white)
```

### Borders & Shapes
- `BorderRadius.circular(0)` or max `BorderRadius.circular(2)` — NO pill shapes, NO rounded cards
- All borders: `Border.all(color: AppTheme.g80, width: 1)`
- Focused borders: `Border.all(color: AppTheme.white, width: 1)`

### Spacing
- Page horizontal padding: `24px`
- Card gap: `12px`
- Section padding: `36px vertical, 40px horizontal` (mobile: `24px vertical, 16px horizontal`)

---

## Flutter Rules

### ALWAYS
- Use `AppTheme.*` tokens — never `Colors.black`, `Colors.white`, or hex strings directly
- Use `GoogleFonts.bebasNeue()`, `GoogleFonts.dmMono()`, `GoogleFonts.playfairDisplay()`
- Use `Theme.of(context).textTheme` and `Theme.of(context).colorScheme` in widgets
- Use `context.read<QueueProvider>()` for playback actions
- Use `context.watch<QueueProvider>()` for reactive playback state
- Use `CachedNetworkImage` for all network images with grey placeholder
- Use `supabase.from('song_details').select('*')` for song queries
- Add `const` constructors everywhere possible
- Handle loading, error, and empty states in every screen
- Use `AnimatedSwitcher` for state transitions
- Add swipe-right-to-go-back gesture on every non-home screen

### NEVER
- Never use `Colors.black`, `Colors.white`, `Colors.grey` directly
- Never use `BorderRadius.circular(8)` or higher on cards
- Never use gradients (except in CustomPainter background patterns)
- Never use shadows or elevation on cards
- Never call `Navigator.push` directly — always use GoRouter
- Never make direct PostgreSQL connections — always use `supabase-py` or `supabase_flutter`
- Never expose service_role key in Flutter code — only anon key
- Never use `setState` in screens that have Provider — use ChangeNotifier
- Never use synchronous code for Supabase queries

---

## Folder Structure
```
mobile/lib/
├── main.dart              # App entry, Provider, GoRouter
├── theme/
│   └── app_theme.dart     # ALL color tokens and ThemeData
├── models/
│   ├── song.dart
│   ├── artist.dart
│   └── album.dart
├── providers/
│   └── queue_provider.dart  # Playback queue, current song, play/pause
├── services/
│   └── api_service.dart     # All Supabase queries
├── screens/
│   ├── home_screen.dart
│   ├── search_screen.dart
│   ├── now_playing_screen.dart
│   ├── artist_screen.dart
│   ├── library_screen.dart
│   └── profile_screen.dart
└── widgets/
    ├── song_tile.dart
    ├── language_chip.dart
    ├── app_bottom_nav.dart
    ├── grain_overlay.dart
    └── equalizer_bars.dart

backend/app/
├── main.py
├── core/config.py
├── api/v1/
│   ├── search.py
│   ├── songs.py
│   └── artists.py
└── db/session.py
```

---

## QueueProvider API
```dart
// Always use these methods — never manage queue manually
queueProvider.playSong(song, context: songList) // Play song, set queue
queueProvider.addToQueue(song)                   // Add to end
queueProvider.playNext(song)                     // Insert after current
queueProvider.skipNext()                         // Next song
queueProvider.skipPrevious()                     // Previous song
queueProvider.togglePlayPause()                  // Play/pause
queueProvider.currentSong                        // Currently playing Song?
queueProvider.isPlaying                          // bool
queueProvider.upNext                             // List<Song> next 3
```

---

## GoRouter Routes
```dart
'/'                    // HomeScreen
'/search'              // SearchScreen
'/now-playing/:id'     // NowPlayingScreen
'/artist/:id'          // ArtistScreen
'/library'             // LibraryScreen
'/profile'             // ProfileScreen
```

---

## Supabase Query Patterns
```dart
// Search songs
final res = await supabase
  .from('song_details')
  .select('*')
  .ilike('title', '%$query%')
  .limit(20);

// Filter by language
  .eq('language_code', langCode)

// Filter by genre (array contains)
  .contains('genre_names', [genre])

// Trending
  .order('play_count', ascending: false)
  .limit(10)

// Single song
  .eq('id', id)
  .single()

// Artist songs
  .eq('artist_id', artistId)
```

---

## Component Patterns

### Song Tile (always use this structure)
```
[64x64 thumbnail] [Title - dmMono white] [Lang badge]
                  [Artist - dmMono g40 ]
                  [Album  - dmMono g60 ] (optional)
Swipe right → addToQueue | Swipe left → playNext
Red dot on thumbnail bottom-right when playing
```

### Section Header
```
[SECTION TITLE - bebasNeue 26px] [See all → - dmMono 9px g40]
```

### Filter Chip
```
Unselected: border 1px g80, bg transparent, text g40, dmMono 10px
Selected:   border white, bg white, text black
```

---

## Git Commit Convention
```
feat: add search screen NOIR design
fix: resolve YouTube player embed error on Android 16
style: update song tile to exact NOIR spec
refactor: migrate search to supabase_flutter client
```
