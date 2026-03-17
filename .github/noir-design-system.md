# NOIR Design System — Rules & Tokens

> This file is the single source of truth for all design decisions in Noir.
> Every widget, screen, and component MUST follow these rules exactly.
> No exceptions without updating this file first.

---

## 1. Color System

```dart
// ─── BACKGROUNDS ───────────────────────────────
black   = #0A0A0A   // Page background, always
g90     = #1A1A1A   // Card background, list item bg on hover
g80     = #2A2A2A   // Borders, player bg (#181818), elevated surfaces
g60     = #4A4A4A   // Secondary borders, muted elements

// ─── TEXT ──────────────────────────────────────
white   = #F5F5F0   // Primary text, active icons, titles
g40     = #7A7A7A   // Secondary text, labels, meta, inactive icons
g20     = #C0C0C0   // Muted text, disabled states

// ─── ACCENT ────────────────────────────────────
accent  = #FF0000   // ONLY for: currently playing dot, active equalizer bars
                    // DO NOT use for buttons, borders, or highlights
```

### Forbidden Colors
❌ `Colors.black` → use `AppTheme.black`
❌ `Colors.white` → use `AppTheme.white`
❌ `Colors.grey`  → use `AppTheme.g40` or `AppTheme.g60`
❌ Any hex string in widget files → always `AppTheme.*`

---

## 2. Typography System

### Font Roles — STRICT, NEVER SWAP
| Role | Font | Use For |
|------|------|---------|
| Display | Bebas Neue | Section headers, screen titles, large numbers |
| Label | DM Mono | Badges, nav items, buttons, meta, counts, timestamps |
| Italic | Playfair Display | Italic subtitles only, search result italic label |
| Body | DM Mono | Track names, artist names, descriptions |

### Type Scale
```
bebasNeue   96px  → Hero title (clamp with vw)
bebasNeue   26px  → Section headers
bebasNeue   22px  → Trending numbers
bebasNeue   18px  → Browse category labels
bebasNeue   40px  → Ghost numbers (opacity 0.06)

dmMono      12px  → Primary body (track names, nav labels)
dmMono      11px  → Secondary (durations, counts)
dmMono      10px  → Meta, filter tabs, badges
dmMono       9px  → Eyebrows, tiny labels, section "See all"

playfairDisplay  22px italic  → Top result name
playfairDisplay  18px italic  → Featured card titles
playfairDisplay  16px italic  → Search query label in results bar
```

---

## 3. Shape & Border Rules

```
All cards:       borderRadius: 0  (sharp corners, NO rounding)
All chips:       borderRadius: 2  (tiny radius only)
All inputs:      borderRadius: 2
All buttons:     borderRadius: 0

Default border:  Border.all(color: g80, width: 1)
Hover border:    Border.all(color: g60, width: 1)
Focus border:    Border.all(color: white, width: 1)
Active border:   Border.all(color: white, width: 1)

NO shadows anywhere
NO elevation anywhere
NO gradients in UI (only in CustomPainter background patterns)
```

---

## 4. Spacing Grid

```
Page padding horizontal:   24px
Page padding vertical:     36px (section)
Card internal padding:     14px horizontal, 10px vertical
Card gap:                  12px
Section gap:               2px (between list items)
Icon size standard:        18px (nav), 13px (inline), 20px (action)
Avatar/art square:         96x96 (artist), 64x64 (song tile), 42x42 (mini player), 100x100 (top result)
Play button:               56x56 (hero), 46x46 (top result), 36x36 (album overlay), 34x34 (mini player)
```

---

## 5. Component Specs

### Song Tile
```
Height: 72px
Thumbnail: 64x64, borderRadius 0, BoxFit.cover
  └─ Placeholder: g90 bg + music_note icon g60 size 20
  └─ Playing dot: red 6px circle, bottom-right corner of thumbnail
Title: dmMono 12px white, 1 line truncated
Artist: dmMono 10px g40, 1 line truncated  
Album: dmMono 10px g60, 1 line truncated (if not null)
Lang badge: top-right, dmMono 9px, 28x18px, border 1px g60
Card border: 1px g90, bg black
Swipe right → addToQueue (SnackBar: "Added to queue")
Swipe left  → playNext (SnackBar: "Plays next")
```

### Language Chip
```
Height: 30px
H-padding: 14px
Font: dmMono 11px uppercase
Selected:   bg white, text black, border white
Unselected: bg transparent, text g40, border g80 (→ g40 on hover)
Gap between chips: 8px
```

### Section Header
```
Row: space-between, aligned baseline
Left:  bebasNeue 26px white letterSpacing 3px
Right: dmMono 9px g40 "See all →" (tappable)
Margin bottom: 22px
```

### Bottom Nav
```
Height: 60px + safe area
Background: #181818
Top border: 1px g80
Items: 5 (Home, Search, Library, Liked, Profile)
Font: dmMono 8px uppercase letterSpacing 1.5px
Active: white icon + white text + 2px white top border indicator
Inactive: g40 icon + g40 text
```

### Mini Player (above bottom nav)
```
Height: 64px
Background: #1E1E1E
Top border: 1px g80
Progress: 2px white line at very top, tracks playback %
Art: 42x42 square, no border radius
Title: dmMono 12px white truncated
Artist: dmMono 10px g40
Controls: prev | play/pause (34x34 border 1.5px white) | next
Entire bar tappable → opens NowPlayingScreen
```

### Equalizer Animation (playing indicator)
```
3 bars, width 3px each, gap 2px
Color: white (in track list), red (in mini player)
Heights: 6px, 12px, 8px
Animation: scaleY 0.4 → 1.0, ease-in-out, infinite alternate
Delays: 0ms, 150ms, 300ms
```

---

## 6. Animation Rules

```
Page transitions:      fade + translateY 16px → 0, 300ms
State switches:        AnimatedSwitcher, fadeUp 400ms
Row hover:             150ms color transition
Card hover:            200ms border color + scale 1.02
Play button fill:      scaleX 0→1 left-to-right, 200ms
Filter chip toggle:    150ms background + color
Row slide-out:         translateX + opacity → 0, 250ms
Hint tag fill:         150ms background
```

---

## 7. CustomPainter Patterns (Background Textures)

Use these exact patterns for album art placeholders and category cards:

```dart
// Pattern 1 - Diagonal lines 45deg
// Pattern 2 - Radial gradient
// Pattern 3 - Horizontal lines
// Pattern 4 - Conic gradient
// Pattern 5 - Repeating radial
// Pattern 6 - Diagonal lines 135deg
// All at opacity: 0.03-0.08 white on dark bg
```

---

## 8. Grain Overlay

```dart
// Applied globally via Stack in main.dart
// IgnorePointer so it doesn't block touches
// Opacity: 0.4
// SVG fractal noise filter
// z-index: above everything else
```

---

## 9. Grid Breakpoints

```
Mobile  < 640px:  2 columns (album grid, browse grid)
Tablet  900px:    3 columns
Desktop > 900px:  4-5 columns
```
