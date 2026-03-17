# Noir. — Flutter Patterns & Snippets

## Standard Screen Template
```dart
class ExampleScreen extends StatefulWidget {
  const ExampleScreen({super.key});
  @override State<ExampleScreen> createState() => _ExampleScreenState();
}

class _ExampleScreenState extends State<ExampleScreen> {
  List<Song> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await supabase.from('song_details').select('*').limit(20);
      if (mounted) setState(() { _items = res.map(Song.fromJson).toList(); _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const _LoadingState();
    if (_error != null) return _ErrorState(error: _error!);
    if (_items.isEmpty) return const _EmptyState();
    return _Content(items: _items);
  }
}
```

---

## Swipe-to-Go-Back Pattern
```dart
// Wrap every non-home screen's Scaffold in this
GestureDetector(
  onHorizontalDragEnd: (details) {
    if (details.primaryVelocity != null && details.primaryVelocity! > 300) {
      Navigator.of(context).pop();
    }
  },
  child: Scaffold(...)
)
```

---

## Song Tile with Dismissible Swipe
```dart
Dismissible(
  key: Key(song.id),
  direction: DismissDirection.horizontal,
  confirmDismiss: (direction) async {
    final queue = context.read<QueueProvider>();
    if (direction == DismissDirection.startToEnd) {
      queue.addToQueue(song);
      ScaffoldMessenger.of(context).showSnackBar(
        _noirSnackBar('Added to queue'),
      );
    } else {
      queue.playNext(song);
      ScaffoldMessenger.of(context).showSnackBar(
        _noirSnackBar('Plays next'),
      );
    }
    return false; // Don't remove the item
  },
  background: _SwipeBackground(icon: Icons.queue_music, alignment: Alignment.centerLeft),
  secondaryBackground: _SwipeBackground(icon: Icons.skip_next, alignment: Alignment.centerRight),
  child: SongTile(song: song),
)

SnackBar _noirSnackBar(String msg) => SnackBar(
  content: Text(msg, style: GoogleFonts.dmMono(fontSize: 11, color: AppTheme.white)),
  backgroundColor: AppTheme.g80,
  duration: const Duration(seconds: 2),
  behavior: SnackBarBehavior.floating,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
);
```

---

## CachedNetworkImage with Placeholder
```dart
CachedNetworkImage(
  imageUrl: song.thumbnailUrl ?? '',
  width: 64,
  height: 64,
  fit: BoxFit.cover,
  placeholder: (context, url) => Container(
    color: AppTheme.g90,
    child: const Icon(Icons.music_note, color: AppTheme.g60, size: 20),
  ),
  errorWidget: (context, url, error) => Container(
    color: AppTheme.g90,
    child: const Icon(Icons.music_note, color: AppTheme.g60, size: 20),
  ),
)
```

---

## Equalizer Animation Widget
```dart
class EqualizerBars extends StatefulWidget {
  final Color color;
  const EqualizerBars({super.key, this.color = AppTheme.white});
  @override State<EqualizerBars> createState() => _EqualizerBarsState();
}

class _EqualizerBarsState extends State<EqualizerBars>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    final delays = [0, 150, 300];
    final heights = [6.0, 12.0, 8.0];
    _controllers = List.generate(3, (i) => AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true));
    _animations = List.generate(3, (i) => Tween<double>(begin: 0.4, end: 1.0)
      .animate(CurvedAnimation(parent: _controllers[i], curve: Curves.easeInOut)));
    for (int i = 0; i < 3; i++) {
      Future.delayed(Duration(milliseconds: [0, 150, 300][i]), () {
        if (mounted) _controllers[i].repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(3, (i) => Padding(
        padding: const EdgeInsets.only(right: 2),
        child: AnimatedBuilder(
          animation: _animations[i],
          builder: (_, __) => Container(
            width: 3,
            height: [6.0, 12.0, 8.0][i] * _animations[i].value,
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ),
      )),
    );
  }
}
```

---

## Section Header Widget
```dart
Widget _sectionHeader(String title, {VoidCallback? onSeeAll}) => Padding(
  padding: const EdgeInsets.only(bottom: 22),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      Text(title, style: GoogleFonts.bebasNeue(
        fontSize: 26, letterSpacing: 3, color: AppTheme.white,
      )),
      const Spacer(),
      if (onSeeAll != null)
        GestureDetector(
          onTap: onSeeAll,
          child: Text('See all →', style: GoogleFonts.dmMono(
            fontSize: 9, letterSpacing: 3, color: AppTheme.g40,
          )),
        ),
    ],
  ),
);
```

---

## NOIR SnackBar
```dart
ScaffoldMessenger.of(context).showSnackBar(SnackBar(
  content: Text(
    message,
    style: GoogleFonts.dmMono(fontSize: 11, color: AppTheme.white),
  ),
  backgroundColor: AppTheme.g80,
  behavior: SnackBarBehavior.floating,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
  margin: const EdgeInsets.all(16),
  duration: const Duration(seconds: 2),
));
```

---

## 300ms Debounced Search
```dart
Timer? _debounce;

void _onSearchChanged(String query) {
  _debounce?.cancel();
  _debounce = Timer(const Duration(milliseconds: 300), () {
    _performSearch(query);
  });
}

@override
void dispose() {
  _debounce?.cancel();
  super.dispose();
}
```

---

## GoRouter Navigation
```dart
// Go to screen
context.go('/search');
context.go('/now-playing/${song.id}');
context.go('/artist/${artist.id}');

// Push (adds to stack, back button works)
context.push('/now-playing/${song.id}');

// Pop
context.pop();
```

---

## QueueProvider Usage
```dart
// In build method
final queue = context.watch<QueueProvider>();

// Play a song with context (sets queue to full list)
context.read<QueueProvider>().playSong(song, context: allSongs);

// Then navigate
context.push('/now-playing/${song.id}');

// Check if song is currently playing (for red dot)
final isPlaying = queue.currentSong?.id == song.id && queue.isPlaying;
```

---

## CustomPainter Grid Background
```dart
class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.012)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 48) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 48) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
```

---

## Grain Overlay Widget
```dart
class GrainOverlay extends StatelessWidget {
  const GrainOverlay({super.key});
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: 0.4,
        child: Image.network(
          'data:image/svg+xml,...', // SVG fractal noise
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        ),
      ),
    );
  }
}
```

---

## Song Model
```dart
class Song {
  final String id;
  final String title;
  final String artistId;
  final String artistName;
  final String? albumId;
  final String? albumTitle;
  final String? languageCode;
  final String? languageName;
  final String? youtubeVideoId;
  final String? thumbnailUrl;
  final int? durationSeconds;
  final int playCount;
  final double confidenceScore;
  final List<String> genreNames;
  final List<Map<String, dynamic>> playbackSources;

  const Song({required this.id, required this.title, required this.artistId,
    required this.artistName, this.albumId, this.albumTitle,
    this.languageCode, this.languageName, this.youtubeVideoId,
    this.thumbnailUrl, this.durationSeconds, this.playCount = 0,
    this.confidenceScore = 50, this.genreNames = const [], 
    this.playbackSources = const []});

  factory Song.fromJson(Map<String, dynamic> json) => Song(
    id: json['id'],
    title: json['title'],
    artistId: json['artist_id'],
    artistName: json['artist_name'] ?? '',
    albumId: json['album_id'],
    albumTitle: json['album_title'],
    languageCode: json['language_code']?.toString().trim(),
    languageName: json['language_name'],
    youtubeVideoId: json['youtube_video_id'],
    thumbnailUrl: json['thumbnail_url'],
    durationSeconds: json['duration_seconds'],
    playCount: json['play_count'] ?? 0,
    confidenceScore: (json['confidence_score'] ?? 50).toDouble(),
    genreNames: List<String>.from(json['genre_names'] ?? []),
    playbackSources: List<Map<String, dynamic>>.from(json['playback_sources'] ?? []),
  );
}
```
