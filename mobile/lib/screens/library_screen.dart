import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noir/models/song.dart';
import 'package:noir/providers/providers.dart';
import 'package:noir/theme/app_theme.dart';
import 'package:noir/widgets/app_bottom_nav.dart';
import 'package:noir/widgets/song_tile.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

    final AsyncValue<List<Song>> likedSongs = ref.watch(likedSongItemsProvider);
    final AsyncValue<List<Song>> historySongs = ref.watch(playHistorySongItemsProvider);

    return GestureDetector(
      onHorizontalDragEnd: (DragEndDetails details) {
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
            child: ListView(
              children: <Widget>[
                const SizedBox(height: 20),
                Text(
                  'LIBRARY',
                  style: textTheme.headlineMedium?.copyWith(
                    color: scheme.primary,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 20),
                _SectionTitle(title: 'LIKED SONGS'),
                const SizedBox(height: 8),
                likedSongs.when(
                  data: (List<Song> songs) {
                    if (songs.isEmpty) {
                      return const _Placeholder(message: 'NO LIKED SONGS');
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: songs.length,
                      itemBuilder: (BuildContext context, int index) {
                        return SongTile(
                          song: songs[index],
                          playContext: songs,
                        );
                      },
                      separatorBuilder: (BuildContext context, int index) {
                        return const SizedBox(height: 12);
                      },
                    );
                  },
                  loading: () => const _Loader(),
                  error: (Object error, StackTrace stackTrace) {
                    return const _Placeholder(message: 'UNABLE TO LOAD LIKES');
                  },
                ),
                const SizedBox(height: 20),
                _SectionTitle(title: 'HISTORY'),
                const SizedBox(height: 8),
                historySongs.when(
                  data: (List<Song> songs) {
                    if (songs.isEmpty) {
                      return const _Placeholder(message: 'NO PLAY HISTORY');
                    }
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: songs.length,
                      itemBuilder: (BuildContext context, int index) {
                        return SongTile(
                          song: songs[index],
                          playContext: songs,
                        );
                      },
                      separatorBuilder: (BuildContext context, int index) {
                        return const SizedBox(height: 12);
                      },
                    );
                  },
                  loading: () => const _Loader(),
                  error: (Object error, StackTrace stackTrace) {
                    return const _Placeholder(message: 'UNABLE TO LOAD HISTORY');
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant, width: 1),
      ),
      child: Text(
        message,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _Loader extends StatelessWidget {
  const _Loader();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 40,
      child: Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}
