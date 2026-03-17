import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noir/models/artist.dart';
import 'package:noir/models/song.dart';
import 'package:noir/providers/providers.dart';
import 'package:noir/theme/app_theme.dart';
import 'package:noir/widgets/song_tile.dart';

class ArtistScreen extends ConsumerStatefulWidget {
  const ArtistScreen({super.key, required this.artistId});

  final String artistId;

  @override
  ConsumerState<ArtistScreen> createState() => _ArtistScreenState();
}

class _ArtistScreenState extends ConsumerState<ArtistScreen> {
  late Future<_ArtistScreenData> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadArtist();
  }

  Future<_ArtistScreenData> _loadArtist() async {
    final Artist? artist = await ref
        .read(apiServiceProvider)
        .getArtistById(widget.artistId);
    final List<Song> songs = await ref
        .read(apiServiceProvider)
        .getArtistSongs(widget.artistId);
    return _ArtistScreenData(artist: artist, songs: songs);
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

    return GestureDetector(
      onHorizontalDragEnd: (DragEndDetails details) {
        final double velocity = details.primaryVelocity ?? 0;
        if (velocity > 300 && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: scheme.onPrimary,
        appBar: AppBar(
          backgroundColor: scheme.onPrimary,
          foregroundColor: scheme.primary,
          title: Text(
            'ARTIST',
            style: textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        body: FutureBuilder<_ArtistScreenData>(
          future: _future,
          builder: (
            BuildContext context,
            AsyncSnapshot<_ArtistScreenData> snapshot,
          ) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            }

            final _ArtistScreenData? data = snapshot.data;
            final Artist? artist = data?.artist;
            final List<Song> songs = data?.songs ?? const <Song>[];

            if (artist == null) {
              return Center(
                child: Text(
                  'ARTIST NOT FOUND',
                  style: textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              );
            }

            return ListView(
              padding: spacing.pagePadding.add(const EdgeInsets.only(top: 12)),
              children: <Widget>[
                Text(
                  artist.artistName,
                  style: textTheme.headlineMedium?.copyWith(
                    color: scheme.primary,
                    fontSize: 22,
                  ),
                ),
                if (artist.country != null && artist.country!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    artist.country!,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (songs.isEmpty)
                  Text(
                    'NO SONGS FOUND',
                    style: textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  )
                else
                  ...songs.map((Song song) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SongTile(
                        song: song,
                        playContext: songs,
                      ),
                    );
                  }),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ArtistScreenData {
  const _ArtistScreenData({required this.artist, required this.songs});

  final Artist? artist;
  final List<Song> songs;
}
