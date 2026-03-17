import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:noir/models/song.dart';
import 'package:noir/providers/player_provider.dart';
import 'package:noir/providers/providers.dart';
import 'package:noir/providers/queue_provider.dart';
import 'package:provider/provider.dart';

class SongTile extends ConsumerWidget {
  const SongTile({
    super.key,
    required this.song,
    this.playContext,
    this.onTap,
    this.compact = false,
    this.enableSwipeActions = true,
  });

  final Song song;
  final List<Song>? playContext;
  final VoidCallback? onTap;
  final bool compact;
  final bool enableSwipeActions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final QueueProvider queue = context.watch<QueueProvider>();
    final bool isActive = queue.currentSong?.id == song.id && queue.isPlaying;

    final Widget card = _SongCard(
      song: song,
      compact: compact,
      isActive: isActive,
      onTap: onTap ?? () => _playSong(context, ref),
    );

    if (!enableSwipeActions || compact) {
      return card;
    }

    return Dismissible(
      key: ValueKey<String>('song-tile-${song.id}'),
      direction: DismissDirection.horizontal,
      background: _SwipeBackground(
        alignment: Alignment.centerLeft,
        icon: Icons.queue_music,
        label: 'ADD TO QUEUE',
      ),
      secondaryBackground: _SwipeBackground(
        alignment: Alignment.centerRight,
        icon: Icons.playlist_play,
        label: 'PLAYS NEXT',
      ),
      confirmDismiss: (DismissDirection direction) async {
        final QueueProvider queueProvider = context.read<QueueProvider>();
        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

        if (direction == DismissDirection.startToEnd) {
          queueProvider.addToQueue(song);
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(content: Text('Added to queue')),
            );
        } else {
          queueProvider.playNext(song);
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(content: Text('Plays next')),
            );
        }
        return false;
      },
      child: card,
    );
  }

  void _playSong(BuildContext context, WidgetRef ref) {
    final QueueProvider queue = context.read<QueueProvider>();
    final PlayerProvider player = context.read<PlayerProvider>();

    queue.playSong(song, context: playContext);
    queue.setPlaying(true);

    unawaited(player.playSong(song));
    unawaited(ref.read(playHistoryProvider.notifier).pushSong(song.id));

    context.push('/now-playing/${song.id}');
  }
}

class _SongCard extends StatelessWidget {
  const _SongCard({
    required this.song,
    required this.compact,
    required this.isActive,
    required this.onTap,
  });

  final Song song;
  final bool compact;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;

    final double cardHeight = compact ? 56 : 72;
    final double thumbSize = compact ? 48 : 64;
    final String languageCode = (song.languageCode ?? '--').toUpperCase();
    final String? albumTitle = song.albumTitle;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: cardHeight,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: scheme.onPrimary,
          border: Border.all(color: scheme.outlineVariant, width: 1),
          borderRadius: const BorderRadius.all(Radius.circular(2)),
        ),
        child: Row(
          children: <Widget>[
            _Thumb(
              url: song.thumbnailUrl,
              size: thumbSize,
              showPlayingDot: isActive,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge?.copyWith(color: scheme.primary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    song.artistName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  if (!compact && albumTitle != null && albumTitle.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 1),
                    Text(
                      albumTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(color: const Color(0xFF555555)),
                    ),
                  ],
                ],
              ),
            ),
            if (!compact)
              Align(
                alignment: Alignment.topRight,
                child: Container(
                  width: 28,
                  height: 18,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: scheme.outline, width: 1),
                    borderRadius: const BorderRadius.all(Radius.circular(2)),
                  ),
                  child: Text(
                    languageCode,
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      fontSize: 9,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.url,
    required this.size,
    required this.showPlayingDot,
  });

  final String? url;
  final double size;
  final bool showPlayingDot;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    final Widget content;
    if (url == null || url!.isEmpty) {
      content = Container(
        color: scheme.outlineVariant,
        alignment: Alignment.center,
        child: Icon(Icons.music_note, size: 20, color: scheme.outline),
      );
    } else {
      content = CachedNetworkImage(
        imageUrl: url!,
        fit: BoxFit.cover,
        placeholder: (
          BuildContext buildContext,
          String imageUrl,
        ) {
          return Container(
            color: scheme.outlineVariant,
            alignment: Alignment.center,
            child: Icon(Icons.music_note, size: 20, color: scheme.outline),
          );
        },
        errorWidget: (
          BuildContext buildContext,
          String imageUrl,
          Object error,
        ) {
          return Container(
            color: scheme.outlineVariant,
            alignment: Alignment.center,
            child: Icon(Icons.music_note, size: 20, color: scheme.outline),
          );
        },
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        SizedBox(width: size, height: size, child: content),
        if (showPlayingDot)
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: scheme.secondary,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.alignment,
    required this.icon,
    required this.label,
  });

  final Alignment alignment;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary),
          ),
        ],
      ),
    );
  }
}

class SongTileSkeleton extends StatefulWidget {
  const SongTileSkeleton({super.key});

  @override
  State<SongTileSkeleton> createState() => _SongTileSkeletonState();
}

class _SongTileSkeletonState extends State<SongTileSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double t = _controller.value;
        final Color start = theme.colorScheme.outlineVariant;
        final Color mid = theme.colorScheme.surface;
        final Alignment begin = Alignment(-1 + (2 * t), -1);
        final Alignment end = Alignment(1 + (2 * t), 1);

        return Container(
          height: 72,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            border: Border.all(color: theme.colorScheme.outlineVariant, width: 1),
            gradient: LinearGradient(
              begin: begin,
              end: end,
              colors: <Color>[start, mid, start],
            ),
          ),
        );
      },
    );
  }
}
