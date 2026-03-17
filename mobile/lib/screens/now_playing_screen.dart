import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noir/models/song.dart';
import 'package:noir/providers/player_provider.dart';
import 'package:noir/providers/queue_provider.dart';
import 'package:noir/theme/app_theme.dart';
import 'package:noir/widgets/song_tile.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  late final WebViewController _webViewController;
  String? _loadedSongId;

  @override
  void initState() {
    super.initState();
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {},
          onPageFinished: (String url) {},
        ),
      );

    WidgetsBinding.instance.addPostFrameCallback((Duration frameTime) {
      if (!mounted) {
        return;
      }
      final PlayerProvider player = context.read<PlayerProvider>();
      unawaited(player.setWebViewController(_webViewController));
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final NoirSpacing spacing =
        theme.extension<NoirSpacing>() ??
        const NoirSpacing(
          pagePadding: EdgeInsets.symmetric(horizontal: 24),
          cardGap: 12,
          cornerRadius: 2,
        );

    final QueueProvider queue = context.watch<QueueProvider>();
    final PlayerProvider player = context.watch<PlayerProvider>();
    final Song? song = queue.currentSong;

    if (song == null) {
      return GestureDetector(
        onHorizontalDragEnd: (DragEndDetails details) {
          final double velocity = details.primaryVelocity ?? 0;
          if (velocity > 300 && Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        },
        onVerticalDragEnd: (DragEndDetails details) {
          final double velocity = details.primaryVelocity ?? 0;
          if (velocity > 300 && Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        },
        child: Scaffold(
          backgroundColor: scheme.onPrimary,
          body: Center(
            child: Text(
              'NO SONG SELECTED',
              style: textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ),
      );
    }

    if (_loadedSongId != song.id) {
      _loadedSongId = song.id;
      WidgetsBinding.instance.addPostFrameCallback((Duration frameTime) {
        if (!mounted) {
          return;
        }
        final PlayerProvider provider = context.read<PlayerProvider>();
        unawaited(provider.playSong(song));
      });
    }

    return GestureDetector(
      onHorizontalDragEnd: (DragEndDetails details) {
        final double velocity = details.primaryVelocity ?? 0;
        if (velocity > 300 && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      },
      onVerticalDragEnd: (DragEndDetails details) {
        final double velocity = details.primaryVelocity ?? 0;
        if (velocity > 300 && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: scheme.onPrimary,
        body: SafeArea(
          child: Padding(
            padding: spacing.pagePadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SizedBox(height: 10),
                IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    color: scheme.primary,
                    size: 20,
                  ),
                  onPressed: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      context.go('/');
                    }
                  },
                ),
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: WebViewWidget(controller: _webViewController),
                ),
                const SizedBox(height: 16),
                Divider(color: scheme.outlineVariant, height: 1, thickness: 1),
                const SizedBox(height: 16),
                Text(
                  song.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge?.copyWith(color: scheme.primary),
                ),
                const SizedBox(height: 4),
                InkWell(
                  onTap: () {
                    final String? artistId = song.artistId;
                    if (artistId != null && artistId.isNotEmpty) {
                      context.push('/artist/$artistId');
                    }
                  },
                  child: Text(
                    song.artistName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _GenreRow(song: song),
                const SizedBox(height: 16),
                Divider(color: scheme.outlineVariant, height: 1, thickness: 1),
                const SizedBox(height: 16),
                Text(
                  'UP NEXT',
                  style: textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: queue.upNext.isEmpty
                      ? Center(
                          child: Text(
                            'QUEUE IS EMPTY',
                            style: textTheme.labelLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      : ListView.separated(
                          itemCount: queue.upNext.length,
                          itemBuilder: (BuildContext context, int index) {
                            final Song nextSong = queue.upNext[index];
                            return SongTile(
                              song: nextSong,
                              compact: true,
                              enableSwipeActions: false,
                              onTap: () => _playQueuedSong(nextSong),
                            );
                          },
                          separatorBuilder: (BuildContext context, int index) {
                            return const SizedBox(height: 8);
                          },
                        ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    IconButton(
                      onPressed: () => _skipPrevious(queue),
                      icon: Icon(
                        Icons.skip_previous,
                        color: scheme.primary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _togglePlayPause(queue, player),
                      icon: Icon(
                        queue.isPlaying ? Icons.pause : Icons.play_arrow,
                        color: scheme.primary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _skipNext(queue),
                      icon: Icon(
                        Icons.skip_next,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _playQueuedSong(Song song) {
    final QueueProvider queue = context.read<QueueProvider>();
    final PlayerProvider player = context.read<PlayerProvider>();

    queue.playSong(song, context: queue.queue);
    queue.setPlaying(true);
    unawaited(player.playSong(song));
  }

  void _togglePlayPause(QueueProvider queue, PlayerProvider player) {
    queue.togglePlayPause();
    if (queue.isPlaying) {
      unawaited(player.resume());
    } else {
      unawaited(player.pause());
    }
  }

  void _skipNext(QueueProvider queue) {
    queue.skipNext();
    final Song? nextSong = queue.currentSong;
    if (nextSong == null) {
      return;
    }

    final PlayerProvider player = context.read<PlayerProvider>();
    queue.setPlaying(true);
    unawaited(player.playSong(nextSong));
  }

  void _skipPrevious(QueueProvider queue) {
    queue.skipPrevious();
    final Song? previousSong = queue.currentSong;
    if (previousSong == null) {
      return;
    }

    final PlayerProvider player = context.read<PlayerProvider>();
    queue.setPlaying(true);
    unawaited(player.playSong(previousSong));
  }
}

class _GenreRow extends StatelessWidget {
  const _GenreRow({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;

    return Row(
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: song.genreNames
                  .map(
                    (String genre) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Container(
                        height: 24,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(color: scheme.outline, width: 1),
                          borderRadius: const BorderRadius.all(Radius.circular(2)),
                        ),
                        child: Text(
                          genre.toUpperCase(),
                          style: textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
          ),
        ),
        Container(
          width: 30,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outline, width: 1),
            borderRadius: const BorderRadius.all(Radius.circular(2)),
          ),
          child: Text(
            (song.languageCode ?? '--').toUpperCase(),
            style: textTheme.labelSmall?.copyWith(color: scheme.primary),
          ),
        ),
      ],
    );
  }
}
