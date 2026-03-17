import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:noir/models/song.dart';
import 'package:noir/providers/player_provider.dart';
import 'package:noir/providers/queue_provider.dart';
import 'package:noir/theme/app_theme.dart';
import 'package:provider/provider.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final QueueProvider queue = context.watch<QueueProvider>();
    final Song? currentSong = queue.currentSong;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (currentSong != null) const _MiniPlayer(),
        Container(
          height: 60,
          decoration: BoxDecoration(
            color: AppTheme.g90,
            border: Border(top: BorderSide(color: AppTheme.g80, width: 1)),
          ),
          child: Row(
            children: const <Widget>[
              _NavItem(index: 0, label: 'HOME', icon: Icons.home_outlined, route: '/'),
              _NavItem(index: 1, label: 'SEARCH', icon: Icons.search, route: '/search'),
              _NavItem(index: 2, label: 'LIBRARY', icon: Icons.library_music_outlined, route: '/library'),
            ],
          ),
        ),
      ],
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.index,
    required this.label,
    required this.icon,
    required this.route,
  });

  final int index;
  final String label;
  final IconData icon;
  final String route;

  @override
  Widget build(BuildContext context) {
    final AppBottomNav? nav = context.findAncestorWidgetOfExactType<AppBottomNav>();
    final int currentIndex = nav?.currentIndex ?? -1;
    final bool active = currentIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () => context.go(route),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: active ? AppTheme.white : AppTheme.black,
                width: 2,
              ),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 18,
                color: active ? AppTheme.white : AppTheme.g40,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: GoogleFonts.dmMono(
                fontSize: 8,
                letterSpacing: 1.5,
                color: active ? AppTheme.white : AppTheme.g40,
              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniPlayer extends StatelessWidget {
  const _MiniPlayer();

  @override
  Widget build(BuildContext context) {
    final QueueProvider queue = context.watch<QueueProvider>();
    final PlayerProvider player = context.watch<PlayerProvider>();
    final ThemeData theme = Theme.of(context);
    final Song? song = queue.currentSong;

    if (song == null) {
      return const SizedBox.shrink();
    }

    final int durationMs = player.duration.inMilliseconds <= 0
        ? 1
        : player.duration.inMilliseconds;
    final double progress = (player.position.inMilliseconds / durationMs).clamp(0, 1);

    return GestureDetector(
      onTap: () => context.push('/now-playing/${song.id}'),
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: AppTheme.g90,
          border: Border(top: BorderSide(color: AppTheme.g80, width: 1)),
        ),
        child: Column(
          children: <Widget>[
            SizedBox(
              height: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(color: AppTheme.white),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: <Widget>[
                    _MiniThumb(url: song.thumbnailUrl),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            song.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontSize: 12,
                              color: AppTheme.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            song.artistName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 10,
                              color: AppTheme.g40,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _MiniControls(queue: queue, player: player),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniThumb extends StatelessWidget {
  const _MiniThumb({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final String? image = url;

    return SizedBox(
      width: 42,
      height: 42,
      child: image == null || image.isEmpty
          ? Container(
              color: AppTheme.g90,
              alignment: Alignment.center,
              child: const Icon(Icons.music_note, size: 18, color: AppTheme.g40),
            )
          : CachedNetworkImage(
              imageUrl: image,
              fit: BoxFit.cover,
              placeholder: (BuildContext context, String url) {
                return Container(
                  color: AppTheme.g90,
                  alignment: Alignment.center,
                  child: const Icon(Icons.music_note, size: 18, color: AppTheme.g40),
                );
              },
              errorWidget: (BuildContext context, String url, Object error) {
                return Container(
                  color: AppTheme.g90,
                  alignment: Alignment.center,
                  child: const Icon(Icons.music_note, size: 18, color: AppTheme.g40),
                );
              },
            ),
    );
  }
}

class _MiniControls extends StatelessWidget {
  const _MiniControls({required this.queue, required this.player});

  final QueueProvider queue;
  final PlayerProvider player;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton(
          onPressed: () {
            queue.skipPrevious();
            final Song? song = queue.currentSong;
            if (song != null) {
              unawaited(player.playSong(song));
              queue.setPlaying(true);
            }
          },
          icon: const Icon(Icons.skip_previous, size: 18, color: AppTheme.white),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
        ),
        InkWell(
          onTap: () {
            queue.togglePlayPause();
            if (queue.isPlaying) {
              unawaited(player.resume());
            } else {
              unawaited(player.pause());
            }
          },
          child: Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.white, width: 1.5),
            ),
            child: Icon(
              queue.isPlaying ? Icons.pause : Icons.play_arrow,
              size: 16,
              color: AppTheme.white,
            ),
          ),
        ),
        IconButton(
          onPressed: () {
            queue.skipNext();
            final Song? song = queue.currentSong;
            if (song != null) {
              unawaited(player.playSong(song));
              queue.setPlaying(true);
            }
          },
          icon: const Icon(Icons.skip_next, size: 18, color: AppTheme.white),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
        ),
      ],
    );
  }
}
