import 'package:noir/models/song.dart';

class Artist {
  Artist({
    required this.artistId,
    required this.artistName,
    this.country,
    this.profileImageUrl,
    this.songs = const <Song>[],
  });

  final String artistId;
  final String artistName;
  final String? country;
  final String? profileImageUrl;
  final List<Song> songs;

  factory Artist.fromJson(Map<String, dynamic> json) {
    final dynamic songsJson = json['songs'];
    final List<Song> parsedSongs = songsJson is List
        ? songsJson
              .whereType<Map>()
              .map((e) => Song.fromJson(e.map((k, v) => MapEntry(k.toString(), v))))
              .toList(growable: false)
        : const <Song>[];

    return Artist(
      artistId: (json['artist_id'] ?? '').toString(),
      artistName: (json['artist_name'] ?? 'UNKNOWN ARTIST').toString(),
      country: json['country']?.toString(),
      profileImageUrl: json['profile_image_url']?.toString(),
      songs: parsedSongs,
    );
  }
}
