# Noir. — Copilot Prompt Cheat Sheet

> Use these prompt starters to get fast, accurate results from Copilot.
> Always include the screen/file name and reference this project's stack.

---

## 🔥 Power Prompts

### Build a new screen
```
Build [ScreenName] for Noir. following the NOIR design system in .github/noir-design-system.md.
Stack: Flutter + Supabase. Use AppTheme.* tokens, GoogleFonts.bebasNeue/dmMono/playfairDisplay.
No hardcoded colors. Use QueueProvider for playback. GoRouter for navigation.
[Describe what the screen should do and show]
```

### Fix a design issue
```
Fix [component] in [file] to exactly match NOIR design rules:
- Use AppTheme.* tokens (no Colors.black/white/grey)
- borderRadius max 2
- bebasNeue for titles, dmMono for labels/body
- no shadows, no elevation
[Describe the specific fix needed]
```

### Add Supabase query
```
Add a Supabase query to [file] that [describes what to fetch].
Use supabase_flutter client. Table: [table name]. 
Handle loading, error, and empty states. Use Song.fromJson / Artist.fromJson.
Reference schema in .github/noir-backend-context.md.
```

### Wire to QueueProvider
```
Wire [component/button] in [file] to QueueProvider:
- Tap song → queueProvider.playSong(song, context: songList) then context.push('/now-playing/${song.id}')
- Swipe right → queueProvider.addToQueue(song)
- Swipe left → queueProvider.playNext(song)
Show NOIR snackbar on swipe actions.
```

### Add swipe gesture
```
Add swipe-right-to-go-back gesture to [ScreenName].
Use GestureDetector onHorizontalDragEnd with velocity > 300 → Navigator.of(context).pop().
Wrap the Scaffold body.
```

---

## 📋 Common Tasks

### "Make it look like the HTML design"
```
Translate this HTML/CSS design to Flutter exactly:
[paste HTML section]
Rules: Use AppTheme.* tokens. bebasNeue for Bebas Neue CSS. dmMono for DM Mono CSS.
playfairDisplay for Playfair Display CSS. borderRadius: 0 for sharp corners.
Pixel-perfect match to the HTML.
```

### "Add loading skeleton"
```
Add a shimmer loading skeleton to [ScreenName] that matches the NOIR design.
Use grey boxes (color: AppTheme.g90) with animated shimmer effect.
Show 3-5 skeleton items matching the real item layout.
```

### "Fix analyzer warnings"
```
Fix all flutter analyze warnings in [file].
Common issues to fix:
- unnecessary_underscores → rename variables
- use_build_context_synchronously → store Navigator ref before async gap
- prefer_const_constructors → add const
Do not change any logic or design.
```

### "Add to pubspec.yaml"
```
Add these packages to pubspec.yaml for Noir. Flutter project:
[package names]
Also add any required Android/iOS permissions to AndroidManifest.xml and Info.plist.
```

---

## 🚫 What NOT to ask Copilot

- Don't ask Copilot to pick colors — always specify `AppTheme.*`
- Don't ask for "nice rounded corners" — always say `borderRadius: 0` or `2`
- Don't ask for "a modern UI" — always say "NOIR monochromatic design"
- Don't ask for "shadows" — NOIR has no shadows
- Don't ask for "gradients" — NOIR only allows CustomPainter background patterns

---

## 🎯 Context Injection Template

Paste this at the start of any new Copilot chat session:

```
I'm building Noir. — a global music discovery app.
Stack: Flutter 3.x + Supabase (PostgreSQL 17, pgvector) + FastAPI backend.
Design: NOIR monochromatic (black #0A0A0A, white #F5F5F0, greys only + red accent for playing state).
Fonts: Bebas Neue (titles), DM Mono (labels/body), Playfair Display (italic subtitles only).
All design rules are in .github/noir-design-system.md.
All backend/DB info is in .github/noir-backend-context.md.
Flutter patterns are in .github/noir-flutter-patterns.md.
Main instructions are in .github/copilot-instructions.md.
```

---

## ⚡ Quick Fixes

| Problem | Prompt |
|---------|--------|
| Wrong colors | "Replace all hardcoded Colors.* with AppTheme.* tokens" |
| Wrong font | "Replace all TextStyle fonts with GoogleFonts.dmMono/bebasNeue/playfairDisplay" |
| Rounded corners | "Change all BorderRadius values to BorderRadius.circular(0) or max 2" |
| Missing loading state | "Add loading, error, and empty states to this screen" |
| No swipe back | "Add swipe-right-to-go-back gesture to this screen" |
| Hard to read | "Increase letterSpacing on all DM Mono text to match NOIR spec" |
| Song not playing | "Wire this song tap to QueueProvider.playSong() then navigate to /now-playing/\${song.id}" |
