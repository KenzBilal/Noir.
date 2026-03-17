class Song {
  Song({
    required this.id,
    required this.title,
    required this.artistName,
    this.artistId,
    this.albumTitle,
    this.languageCode,
    this.languageName,
    this.youtubeVideoId,
    this.thumbnailUrl,
    this.durationSeconds,
    this.playCount,
    this.confidenceScore,
    this.genreNames = const <String>[],
    this.playbackSources = const <Map<String, dynamic>>[],
  });

  final String id;
  final String title;
  final String artistName;
  final String? artistId;
  final String? albumTitle;
  final String? languageCode;
  final String? languageName;
  final String? youtubeVideoId;
  final String? thumbnailUrl;
  final int? durationSeconds;
  final int? playCount;
  final double? confidenceScore;
  final List<String> genreNames;
  final List<Map<String, dynamic>> playbackSources;

    bool get isIndianLanguage {
      const codes = ['hi', 'pa', 'ta', 'te', 'mr', 'bn'];
      return languageCode != null && codes.contains(languageCode);
    }

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'UNKNOWN').toString(),
      artistName: (json['artist_name'] ?? 'UNKNOWN ARTIST').toString(),
      artistId: json['artist_id']?.toString(),
      albumTitle: json['album_title']?.toString(),
      languageCode: json['language_code']?.toString(),
      languageName: json['language_name']?.toString(),
      youtubeVideoId: json['youtube_video_id']?.toString(),
      thumbnailUrl: json['thumbnail_url']?.toString(),
      durationSeconds: _asInt(json['duration_seconds']),
      playCount: _asInt(json['play_count']),
      confidenceScore: _asDouble(json['confidence_score']),
      genreNames: _asStringList(json['genre_names']),
      playbackSources: _asMapList(json['playback_sources']),
    );
  }

  static int? _asInt(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    if (value is double) {
      return value.toInt();
    }
    return int.tryParse(value.toString());
  }

  static double? _asDouble(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is double) {
      return value;
    }
    if (value is int) {
      return value.toDouble();
    }
    return double.tryParse(value.toString());
  }

  static List<String> _asStringList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).toList(growable: false);
    }
    return const <String>[];
  }

  static List<Map<String, dynamic>> _asMapList(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((item) => item.map((key, val) => MapEntry(key.toString(), val)))
          .toList(growable: false);
    }
    return const <Map<String, dynamic>>[];
  }
}
