import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:noir/models/album.dart';
import 'package:noir/models/song.dart';
import 'package:noir/providers/player_provider.dart';
import 'package:noir/providers/providers.dart';
import 'package:noir/providers/queue_provider.dart';
import 'package:noir/theme/app_theme.dart';
import 'package:noir/widgets/app_bottom_nav.dart';
import 'package:provider/provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const List<String> _languages = <String>[
    'ALL',
    'EN',
    'HI',
    'ES',
    'KO',
    'AR',
    'JA',
    'TA',
    'TR',
  ];

  static const Map<String, String> _langCodeMap = <String, String>{
    'ALL': '',
    'EN': 'en',
    'HI': 'hi',
    'ES': 'es',
    'KO': 'ko',
    'AR': 'ar',
    'JA': 'ja',
    'TA': 'ta',
    'TR': 'tr',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    final String selectedLanguage = ref.watch(languageFilterProvider) ?? '';
    final AsyncValue<List<Song>> featuredAsync = ref.watch(featuredTracksProvider);
    final AsyncValue<List<Song>> topTracksAsync = ref.watch(topTracksProvider);
    final AsyncValue<List<AlbumSummary>> albumsAsync = ref.watch(newArrivalAlbumsProvider);
    final Set<String> likedIds = ref.watch(likedSongsProvider).toSet();

    return GestureDetector(
      onHorizontalDragEnd: (DragEndDetails details) {
        final double velocity = details.primaryVelocity ?? 0;
        if (velocity > 300 && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.black,
        body: Scrollbar(
          child: ListView(
            children: <Widget>[
              topTracksAsync.when(
                data: (List<Song> allTopTracks) {
                  final List<Song> filteredTopTracks = _filterByLanguage(
                    allTopTracks,
                    selectedLanguage,
                  );
                  final List<Song> topTracks = filteredTopTracks
                      .take(10)
                      .toList(growable: false);

                  return featuredAsync.when(
                    data: (List<Song> featuredTracksRaw) {
                      final List<Song> filteredFeatured = _filterByLanguage(
                        featuredTracksRaw,
                        selectedLanguage,
                      );
                      final List<Song> featuredTracks = filteredFeatured
                              .isNotEmpty
                          ? filteredFeatured.take(2).toList(growable: false)
                          : topTracks.take(2).toList(growable: false);

                      final Song? heroSong = featuredTracks.isNotEmpty
                          ? featuredTracks.first
                          : (topTracks.isNotEmpty ? topTracks.first : null);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _HeroSection(
                            heroSong: heroSong,
                            topTrackCount: topTracks.length,
                            onPlayPressed: () => _playHeroSong(
                              context: context,
                              ref: ref,
                              song: heroSong,
                              contextTracks: topTracks,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _FilterPillsRow(
                            languages: _languages,
                            selectedLanguageCode: selectedLanguage,
                            onLanguageTap: (String code) {
                              ref.read(languageFilterProvider.notifier).state =
                                  code.isEmpty ? null : code;
                            },
                          ),
                          const SizedBox(height: 12),
                          _TickerSection(
                            songTitles: topTracks
                                .map((Song song) => song.title)
                                .take(8)
                                .toList(growable: false),
                          ),
                          const SizedBox(height: 14),
                          _SectionHeader(
                            title: 'FEATURED',
                            actionLabel: 'See all →',
                            onActionTap: () => context.go('/search'),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: AppTheme.pagePadding,
                            child: Row(
                              children: List<Widget>.generate(2, (int index) {
                                final Song? song = index < featuredTracks.length
                                    ? featuredTracks[index]
                                    : null;

                                return Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      right: index == 0 ? 12 : 0,
                                    ),
                                    child: AspectRatio(
                                      aspectRatio: 2,
                                      child: _FeaturedCard(
                                        index: index,
                                        song: song,
                                        onTap: song == null
                                            ? null
                                            : () => _playSong(
                                                  context: context,
                                                  ref: ref,
                                                  song: song,
                                                  contextTracks: topTracks,
                                                ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _SectionHeader(
                            title: 'NEW ARRIVALS',
                            actionLabel: 'See all →',
                            onActionTap: () => context.go('/library'),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: AppTheme.pagePadding,
                            child: albumsAsync.when(
                              data: (List<AlbumSummary> albums) {
                                return _AlbumsGrid(
                                  albums: albums,
                                  onAlbumTap: (AlbumSummary album) {
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Playing from ${album.title}',
                                          ),
                                        ),
                                      );
                                  },
                                );
                              },
                              loading: () => const SizedBox(
                                height: 120,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppTheme.white,
                                  ),
                                ),
                              ),
                              error: (Object error, StackTrace stackTrace) {
                                return SizedBox(
                                  height: 80,
                                  child: Center(
                                    child: Text(
                                      'ALBUMS UNAVAILABLE',
                                      style: textTheme.labelLarge?.copyWith(
                                        color: AppTheme.g40,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 16),
                          _SectionHeader(
                            title: 'TOP TRACKS',
                            actionLabel: 'See all →',
                            onActionTap: () => context.go('/search'),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: AppTheme.pagePadding,
                            child: Column(
                              children: topTracks.isEmpty
                                  ? <Widget>[
                                      const SizedBox(height: 12),
                                      Text(
                                        'NO TRACKS AVAILABLE',
                                        style: textTheme.labelLarge?.copyWith(
                                          color: AppTheme.g40,
                                        ),
                                      ),
                                    ]
                                  : List<Widget>.generate(topTracks.length, (
                                      int index,
                                    ) {
                                      final Song song = topTracks[index];
                                      final QueueProvider queue = context
                                          .watch<QueueProvider>();
                                      final bool isPlaying =
                                          queue.currentSong?.id == song.id &&
                                          queue.isPlaying;

                                      return Padding(
                                        padding: EdgeInsets.only(
                                          bottom: index == topTracks.length - 1
                                              ? 0
                                              : 2,
                                        ),
                                        child: _TopTrackRow(
                                          index: index,
                                          song: song,
                                          isPlaying: isPlaying,
                                          liked: likedIds.contains(song.id),
                                          onToggleLike: () => ref
                                              .read(
                                                likedSongsProvider.notifier,
                                              )
                                              .toggle(song.id),
                                          onTap: () => _playSong(
                                            context: context,
                                            ref: ref,
                                            song: song,
                                            contextTracks: topTracks,
                                          ),
                                        ),
                                      );
                                    }),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      );
                    },
                    loading: () => const SizedBox(
                      height: 300,
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppTheme.white,
                        ),
                      ),
                    ),
                    error: (Object error, StackTrace stackTrace) {
                      return SizedBox(
                        height: 300,
                        child: Center(
                          child: Text(
                            'FAILED TO LOAD FEATURED',
                            style: textTheme.labelLarge?.copyWith(
                              color: AppTheme.g40,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const SizedBox(
                  height: 320,
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.white,
                    ),
                  ),
                ),
                error: (Object error, StackTrace stackTrace) {
                  return SizedBox(
                    height: 320,
                    child: Center(
                      child: Text(
                        'FAILED TO LOAD TRACKS',
                        style: textTheme.labelLarge?.copyWith(color: AppTheme.g40),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      ),
    );
  }

  List<Song> _filterByLanguage(List<Song> songs, String selectedLanguage) {
    if (selectedLanguage.isEmpty) {
      return songs;
    }
    return songs
        .where(
          (Song song) => (song.languageCode ?? '').toLowerCase() ==
              selectedLanguage.toLowerCase(),
        )
        .toList(growable: false);
  }

  void _playHeroSong({
    required BuildContext context,
    required WidgetRef ref,
    required Song? song,
    required List<Song> contextTracks,
  }) {
    if (song == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('No track available to play.')),
        );
      return;
    }

    _playSong(
      context: context,
      ref: ref,
      song: song,
      contextTracks: contextTracks,
    );
  }

  void _playSong({
    required BuildContext context,
    required WidgetRef ref,
    required Song song,
    required List<Song> contextTracks,
  }) {
    final QueueProvider queue = context.read<QueueProvider>();
    final PlayerProvider player = context.read<PlayerProvider>();

    queue.playSong(song, context: contextTracks);
    queue.setPlaying(true);
    unawaited(player.playSong(song));
    unawaited(ref.read(playHistoryProvider.notifier).pushSong(song.id));

    context.push('/now-playing/${song.id}');
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.heroSong,
    required this.topTrackCount,
    required this.onPlayPressed,
  });

  final Song? heroSong;
  final int topTrackCount;
  final VoidCallback onPlayPressed;

  @override
  Widget build(BuildContext context) {
    final int year = DateTime.now().year;
    final String durationLabel = _formatDuration(heroSong?.durationSeconds);

    return SizedBox(
      height: 300,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Container(color: AppTheme.black),
          const CustomPaint(painter: _HeroGridPainter()),
          Positioned(
            top: -120,
            right: -120,
            child: Container(
              width: 500,
              height: 500,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.5,
                  colors: <Color>[
                    AppTheme.white.withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 10,
            left: 16,
            child: Text.rich(
              TextSpan(
                children: <InlineSpan>[
                  TextSpan(
                    text: 'NOIR',
                    style: GoogleFonts.bebasNeue(
                      color: AppTheme.white,
                      fontSize: 30,
                      letterSpacing: 1.2,
                    ),
                  ),
                  TextSpan(
                    text: '.',
                    style: GoogleFonts.bebasNeue(
                      color: AppTheme.g40,
                      fontSize: 30,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '— FEATURED RELEASE',
                  style: GoogleFonts.dmMono(
                    color: AppTheme.g40,
                    fontSize: 9,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'DISCOVER',
                  style: GoogleFonts.bebasNeue(
                    color: AppTheme.white,
                    fontSize: 72,
                    height: 0.9,
                  ),
                ),
                Text(
                  'Global Music',
                  style: GoogleFonts.playfairDisplay(
                    color: AppTheme.g40,
                    fontSize: 72 * 0.58,
                    fontStyle: FontStyle.italic,
                    height: 0.9,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    const Icon(Icons.schedule, size: 11, color: AppTheme.g40),
                    const SizedBox(width: 6),
                    Text(
                      '$durationLabel   $topTrackCount TRACKS   $year',
                      style: GoogleFonts.dmMono(
                        color: AppTheme.g40,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const _NowPlayingBadge(),
              ],
            ),
          ),
          Positioned(
            right: 16,
            bottom: 20,
            child: _HeroPlayButton(onPressed: onPlayPressed),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int? seconds) {
    if (seconds == null || seconds <= 0) {
      return '--:--';
    }
    final int mins = seconds ~/ 60;
    final int secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}

class _HeroGridPainter extends CustomPainter {
  const _HeroGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = AppTheme.white.withValues(alpha: 0.015)
      ..strokeWidth = 1;

    for (double x = 0; x <= size.width; x += 60) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y <= size.height; y += 60) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

class _NowPlayingBadge extends StatelessWidget {
  const _NowPlayingBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.g80, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'NOW PLAYING',
            style: GoogleFonts.dmMono(
              color: AppTheme.g40,
              fontSize: 10,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(width: 6),
          const _TinyEqualizer(color: AppTheme.white),
        ],
      ),
    );
  }
}

class _HeroPlayButton extends StatefulWidget {
  const _HeroPlayButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_HeroPlayButton> createState() => _HeroPlayButtonState();
}

class _HeroPlayButtonState extends State<_HeroPlayButton> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bool filled = _pressed || _hovered;

    return MouseRegion(
      onEnter: (_) {
        setState(() {
          _hovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _hovered = false;
        });
      },
      child: GestureDetector(
        onTapDown: (TapDownDetails details) {
          setState(() {
            _pressed = true;
          });
        },
        onTapCancel: () {
          setState(() {
            _pressed = false;
          });
        },
        onTapUp: (TapUpDetails details) {
          setState(() {
            _pressed = false;
          });
          widget.onPressed();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: filled ? AppTheme.white : Colors.transparent,
            border: Border.all(color: AppTheme.white, width: 2),
          ),
          child: Icon(
            Icons.play_arrow,
            color: filled ? AppTheme.black : AppTheme.white,
          ),
        ),
      ),
    );
  }
}

class _FilterPillsRow extends StatelessWidget {
  const _FilterPillsRow({
    required this.languages,
    required this.selectedLanguageCode,
    required this.onLanguageTap,
  });

  final List<String> languages;
  final String selectedLanguageCode;
  final ValueChanged<String> onLanguageTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemBuilder: (BuildContext context, int index) {
          final String label = languages[index];
          final String code = HomeScreen._langCodeMap[label] ?? '';
          final bool active = selectedLanguageCode == code;

          return GestureDetector(
            onTap: () => onLanguageTap(code),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: active ? AppTheme.white : Colors.transparent,
                border: Border.all(
                  color: active ? AppTheme.white : AppTheme.g80,
                  width: 1,
                ),
              ),
              child: Text(
                label,
                style: GoogleFonts.dmMono(
                  color: active ? AppTheme.black : AppTheme.g40,
                  fontSize: 10,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          );
        },
        separatorBuilder: (BuildContext context, int index) {
          return const SizedBox(width: 8);
        },
        itemCount: languages.length,
      ),
    );
  }
}

class _TickerSection extends StatefulWidget {
  const _TickerSection({required this.songTitles});

  final List<String> songTitles;

  @override
  State<_TickerSection> createState() => _TickerSectionState();
}

class _TickerSectionState extends State<_TickerSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final ScrollController _scrollController;
  double _loopExtent = 0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )
      ..addListener(_tick)
      ..repeat();

    WidgetsBinding.instance.addPostFrameCallback((Duration frameTime) {
      _measureExtent();
    });
  }

  @override
  void didUpdateWidget(covariant _TickerSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((Duration frameTime) {
      _measureExtent();
    });
  }

  void _measureExtent() {
    if (!_scrollController.hasClients) {
      return;
    }
    _loopExtent = (_scrollController.position.maxScrollExtent / 2).clamp(0, double.infinity);
  }

  void _tick() {
    if (!_scrollController.hasClients || _loopExtent <= 0) {
      return;
    }
    _scrollController.jumpTo(_controller.value * _loopExtent);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_tick)
      ..dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> titles = widget.songTitles.isEmpty
        ? const <String>['NO TRACKS', 'STAY TUNED', 'GLOBAL BEATS']
        : widget.songTitles;

    return Container(
      height: 28,
      decoration: BoxDecoration(
        color: AppTheme.g80,
        border: Border(
          top: BorderSide(color: AppTheme.g60, width: 1),
          bottom: BorderSide(color: AppTheme.g60, width: 1),
        ),
      ),
      child: SingleChildScrollView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        child: Row(
          children: <Widget>[
            _TickerContent(titles: titles),
            const SizedBox(width: 28),
            _TickerContent(titles: titles),
            const SizedBox(width: 28),
            _TickerContent(titles: titles),
          ],
        ),
      ),
    );
  }
}

class _TickerContent extends StatelessWidget {
  const _TickerContent({required this.titles});

  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: <Widget>[
          for (int index = 0; index < titles.length; index++) ...<Widget>[
            if (index > 0)
              Container(
                width: 3,
                height: 3,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                decoration: const BoxDecoration(
                  color: AppTheme.g40,
                  shape: BoxShape.circle,
                ),
              ),
            Text(
              titles[index].toUpperCase(),
              style: GoogleFonts.dmMono(
                color: AppTheme.g40,
                fontSize: 9,
                letterSpacing: 3,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onActionTap,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onActionTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppTheme.pagePadding,
      child: Row(
        children: <Widget>[
          Text(
            title,
            style: GoogleFonts.bebasNeue(
              color: AppTheme.white,
              fontSize: 26,
            ),
          ),
          const Spacer(),
          InkWell(
            onTap: onActionTap,
            child: Text(
              actionLabel,
              style: GoogleFonts.dmMono(
                color: AppTheme.g40,
                fontSize: 9,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({
    required this.index,
    required this.song,
    required this.onTap,
  });

  final int index;
  final Song? song;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Song? data = song;

    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF131313),
          border: Border.all(color: AppTheme.g80, width: 1),
        ),
        padding: const EdgeInsets.all(10),
        child: Stack(
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  data == null
                      ? 'NO DATA'
                      : (data.languageCode ?? 'GLOBAL').toUpperCase(),
                  style: GoogleFonts.dmMono(
                    color: AppTheme.g40,
                    fontSize: 9,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  data?.title ?? 'COMING SOON',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.playfairDisplay(
                    color: AppTheme.white,
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  data?.artistName ?? 'UNKNOWN ARTIST',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmMono(
                    color: AppTheme.g40,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            Positioned(
              right: -2,
              bottom: -12,
              child: Text(
                '0${index + 1}',
                style: GoogleFonts.bebasNeue(
                  color: AppTheme.g80,
                  fontSize: 64,
                  height: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlbumsGrid extends StatelessWidget {
  const _AlbumsGrid({
    required this.albums,
    required this.onAlbumTap,
  });

  final List<AlbumSummary> albums;
  final ValueChanged<AlbumSummary> onAlbumTap;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final int crossAxisCount = width >= 900 ? 5 : 2;

    final List<AlbumSummary> source = albums.isEmpty
        ? List<AlbumSummary>.generate(
            5,
            (int index) => AlbumSummary(
              id: 'placeholder-$index',
              title: 'ALBUM ${index + 1}',
              artistName: 'UNKNOWN',
            ),
          )
        : albums;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: min(5, source.length),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (BuildContext context, int index) {
        final AlbumSummary album = source[index];
        return _AlbumCard(
          album: album,
          patternType: index,
          onTap: () => onAlbumTap(album),
        );
      },
    );
  }
}

class _AlbumCard extends StatefulWidget {
  const _AlbumCard({
    required this.album,
    required this.patternType,
    required this.onTap,
  });

  final AlbumSummary album;
  final int patternType;
  final VoidCallback onTap;

  @override
  State<_AlbumCard> createState() => _AlbumCardState();
}

class _AlbumCardState extends State<_AlbumCard> {
  bool _showOverlay = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() {
          _showOverlay = true;
        });
      },
      onExit: (_) {
        setState(() {
          _showOverlay = false;
        });
      },
      child: GestureDetector(
        onTapDown: (TapDownDetails details) {
          setState(() {
            _showOverlay = true;
          });
        },
        onTapCancel: () {
          setState(() {
            _showOverlay = false;
          });
        },
        onTapUp: (TapUpDetails details) {
          setState(() {
            _showOverlay = false;
          });
          widget.onTap();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.g80, width: 1),
                ),
                clipBehavior: Clip.hardEdge,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    CustomPaint(
                      painter: _AlbumPatternPainter(widget.patternType),
                    ),
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: _showOverlay ? 1 : 0,
                      child: Container(
                        color: Colors.black.withValues(alpha: 0.45),
                        alignment: Alignment.center,
                        child: Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(color: AppTheme.white, width: 1.5),
                          ),
                          child: const Icon(
                            Icons.play_arrow,
                            color: AppTheme.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.album.title.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.dmMono(
                color: AppTheme.white,
                fontSize: 11,
              ),
            ),
            Text(
              widget.album.artistName.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.dmMono(
                color: AppTheme.g40,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlbumPatternPainter extends CustomPainter {
  const _AlbumPatternPainter(this.patternType);

  final int patternType;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF121212),
    );

    switch (patternType % 5) {
      case 0:
        _drawDiagonalLines(canvas, size);
        break;
      case 1:
        _drawRadialGradient(canvas, size);
        break;
      case 2:
        _drawHorizontalLines(canvas, size);
        break;
      case 3:
        _drawConic(canvas, size);
        break;
      default:
        _drawRepeatingRadial(canvas, size);
        break;
    }

    canvas.restore();
  }

  void _drawDiagonalLines(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = AppTheme.g60.withValues(alpha: 0.35)
      ..strokeWidth = 1;

    for (double i = -size.height; i < size.width; i += 10) {
      canvas.drawLine(Offset(i, 0), Offset(i + size.height, size.height), paint);
    }
  }

  void _drawRadialGradient(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          AppTheme.g20.withValues(alpha: 0.4),
          AppTheme.g80,
          const Color(0xFF121212),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawRect(Offset.zero & size, paint);
  }

  void _drawHorizontalLines(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = AppTheme.g40.withValues(alpha: 0.3)
      ..strokeWidth = 1;

    for (double y = 0; y < size.height; y += 8) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawConic(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..shader = SweepGradient(
        colors: <Color>[
          AppTheme.g90,
          AppTheme.g60,
          AppTheme.g80,
          AppTheme.g20.withValues(alpha: 0.25),
          AppTheme.g90,
        ],
      ).createShader(Offset.zero & size);

    canvas.drawRect(Offset.zero & size, paint);
  }

  void _drawRepeatingRadial(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = AppTheme.g60.withValues(alpha: 0.35)
      ..strokeWidth = 1;

    final Offset center = Offset(size.width * 0.5, size.height * 0.5);
    final double maxRadius = (min(size.width, size.height) * 0.5) - 0.5;
    for (double r = 10; r <= maxRadius; r += 12) {
      canvas.drawCircle(center, r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

class _TopTrackRow extends StatelessWidget {
  const _TopTrackRow({
    required this.index,
    required this.song,
    required this.isPlaying,
    required this.liked,
    required this.onToggleLike,
    required this.onTap,
  });

  final int index;
  final Song song;
  final bool isPlaying;
  final bool liked;
  final VoidCallback onToggleLike;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: isPlaying ? const Color(0xFF131313) : Colors.transparent,
          border: isPlaying
              ? Border.all(color: AppTheme.g80, width: 1)
              : Border.all(color: Colors.transparent, width: 1),
        ),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 32,
              child: isPlaying
                  ? const _TinyEqualizer(color: AppTheme.white)
                  : Text(
                      '${index + 1}'.padLeft(2, '0'),
                      style: GoogleFonts.dmMono(
                        color: AppTheme.g40,
                        fontSize: 11,
                      ),
                    ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmMono(
                      color: AppTheme.white,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    song.artistName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmMono(
                      color: AppTheme.g40,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 58,
              child: Text(
                _formatPlays(song.playCount),
                textAlign: TextAlign.right,
                style: GoogleFonts.dmMono(
                  color: AppTheme.g40,
                  fontSize: 10,
                ),
              ),
            ),
            SizedBox(
              width: 34,
              child: IconButton(
                onPressed: onToggleLike,
                icon: Icon(
                  liked ? Icons.favorite : Icons.favorite_border,
                  size: 16,
                  color: liked ? AppTheme.white : AppTheme.g60,
                ),
              ),
            ),
            SizedBox(
              width: 56,
              child: Text(
                _formatDuration(song.durationSeconds),
                textAlign: TextAlign.right,
                style: GoogleFonts.dmMono(
                  color: AppTheme.g40,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(int? seconds) {
    if (seconds == null || seconds <= 0) {
      return '--:--';
    }
    final int mins = seconds ~/ 60;
    final int secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  String _formatPlays(int? count) {
    final int value = count ?? 0;
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    }
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toString();
  }
}

class _TinyEqualizer extends StatefulWidget {
  const _TinyEqualizer({required this.color});

  final Color color;

  @override
  State<_TinyEqualizer> createState() => _TinyEqualizerState();
}

class _TinyEqualizerState extends State<_TinyEqualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 16,
      height: 14,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          final double t = _controller.value;
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              _bar(4 + (5 * t)),
              _bar(9 - (4 * t)),
              _bar(5 + (4 * t)),
            ],
          );
        },
      ),
    );
  }

  Widget _bar(double height) {
    return Container(
      width: 3,
      height: height,
      color: widget.color,
    );
  }
}
