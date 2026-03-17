import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noir/models/song.dart';
import 'package:noir/providers/providers.dart';
import 'package:noir/theme/app_theme.dart';
import 'package:noir/widgets/app_bottom_nav.dart';
import 'package:noir/widgets/song_tile.dart';

class LikedScreen extends ConsumerWidget {
  const LikedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final AsyncValue<List<Song>> likedSongs = ref.watch(likedSongItemsProvider);

    return Scaffold(
      backgroundColor: scheme.onPrimary,
      body: SafeArea(
        child: Padding(
          padding: AppTheme.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SizedBox(height: 16),
              Text(
                'LIKED',
                style: textTheme.headlineMedium?.copyWith(fontSize: 26),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: likedSongs.when(
                  data: (List<Song> songs) {
                    if (songs.isEmpty) {
                      return Center(
                        child: Text(
                          'NO LIKED TRACKS',
                          style: textTheme.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      );
                    }
                    return ListView.separated(
                      itemCount: songs.length,
                      itemBuilder: (BuildContext context, int index) {
                        return SongTile(song: songs[index], playContext: songs);
                      },
                      separatorBuilder: (BuildContext context, int index) {
                        return const SizedBox(height: 12);
                      },
                    );
                  },
                  loading: () => const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  error: (Object error, StackTrace stackTrace) {
                    return Center(
                      child: Text(
                        error.toString(),
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
    );
  }
}
