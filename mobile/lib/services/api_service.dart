import 'package:noir/models/album.dart';
import 'package:noir/models/artist.dart';
import 'package:noir/models/song.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ApiService {
  ApiService(this._client);

  final SupabaseClient _client;

  Future<List<Song>> getSongs({String? languageCode}) async {
    try {
      dynamic query = _client.from('song_details').select();
      final String? normalizedLanguage = _normalizeOptional(languageCode)?.toLowerCase();
      if (normalizedLanguage != null) {
        query = query.eq('language_code', normalizedLanguage);
      }

      final dynamic result = await query.order('play_count', ascending: false).order('title');
      return _songsFromResult(result);
    } catch (_) {
      return const <Song>[];
    }
  }

  Future<List<Song>> getFeaturedTracks() async {
    try {
      final dynamic result = await _client
          .from('songs')
          .select('id,title,artist_id,language_code,youtube_video_id,thumbnail_url,duration_seconds,play_count,artists(name)')
          .order('play_count', ascending: false)
          .limit(2);

      final List<Song> songs = _normalizeMapList(_extractRows(result))
          .map(_songFromSongsRow)
          .whereType<Song>()
          .toList(growable: false);

      if (songs.isNotEmpty) {
        return songs;
      }
    } catch (_) {}

    try {
      final dynamic fallback = await _client
          .from('song_details')
          .select()
          .order('play_count', ascending: false)
          .limit(2);
      return _songsFromResult(fallback);
    } catch (_) {
      return const <Song>[];
    }
  }

  Future<List<Song>> getTopTracks({int limit = 10}) async {
    try {
      final dynamic result = await _client
          .from('song_details')
          .select()
          .order('play_count', ascending: false)
          .limit(limit);
      return _songsFromResult(result);
    } catch (_) {
      return const <Song>[];
    }
  }

  Future<List<AlbumSummary>> getNewArrivalAlbums({int limit = 5}) async {
    try {
      final dynamic result = await _client
          .from('albums')
          .select('id,title,name,cover_url,artists(name)')
          .order('created_at', ascending: false)
          .limit(limit);

      return _normalizeMapList(_extractRows(result))
          .map((Map<String, dynamic> item) => AlbumSummary.fromJson(item))
          .toList(growable: false);
    } catch (_) {
      try {
        final dynamic fallback = await _client
            .from('albums')
            .select('id,title,name,cover_url,artists(name)')
            .limit(limit);
        return _normalizeMapList(_extractRows(fallback))
            .map((Map<String, dynamic> item) => AlbumSummary.fromJson(item))
            .toList(growable: false);
      } catch (_) {
        return const <AlbumSummary>[];
      }
    }
  }

  Future<List<Song>> searchSongs(String query, {String? lang, String? genre}) async {
    final String trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      return const <Song>[];
    }

    try {
      dynamic request = _client.from('song_details').select().ilike('title', '%$trimmedQuery%');
      final String? normalizedLanguage = _normalizeOptional(lang)?.toLowerCase();
      final String? normalizedGenre = _normalizeOptional(genre);

      if (normalizedLanguage != null) {
        request = request.eq('language_code', normalizedLanguage);
      }
      if (normalizedGenre != null) {
        request = request.contains('genre_names', <String>[normalizedGenre]);
      }

      final dynamic result = await request.order('play_count', ascending: false).order('title').limit(50);
      return _songsFromResult(result);
    } catch (_) {
      return const <Song>[];
    }
  }

  Future<Song?> getSongById(String id) async {
    final String normalizedId = id.trim();
    if (normalizedId.isEmpty) {
      return null;
    }

    try {
      final dynamic result = await _client.from('song_details').select().eq('id', normalizedId).single();
      final Map<String, dynamic> songMap = _normalizeMap(_extractSingleRow(result));
      if (songMap.isEmpty) {
        return null;
      }
      return Song.fromJson(songMap);
    } catch (_) {
      return null;
    }
  }

  Future<Artist?> getArtistById(String id) async {
    final String normalizedId = id.trim();
    if (normalizedId.isEmpty) {
      return null;
    }

    try {
      final dynamic result = await _client.from('artists').select().eq('id', normalizedId).single();
      final Map<String, dynamic> artistMap = _normalizeMap(_extractSingleRow(result));
      if (artistMap.isEmpty) {
        return null;
      }

      return Artist.fromJson(<String, dynamic>{
        'artist_id': (artistMap['id'] ?? normalizedId).toString(),
        'artist_name': artistMap['name']?.toString() ?? 'UNKNOWN ARTIST',
        'country': artistMap['country'],
        'profile_image_url': artistMap['profile_image_url'],
        'songs': const <Map<String, dynamic>>[],
      });
    } catch (_) {
      return null;
    }
  }

  Future<List<Song>> getArtistSongs(String artistId) async {
    final String normalizedId = artistId.trim();
    if (normalizedId.isEmpty) {
      return const <Song>[];
    }

    try {
      final dynamic result = await _client
          .from('song_details')
          .select()
          .eq('artist_id', normalizedId)
          .order('play_count', ascending: false)
          .order('title');
      return _songsFromResult(result);
    } catch (_) {
      return const <Song>[];
    }
  }

  List<Song> _songsFromResult(dynamic result) {
    return _normalizeMapList(_extractRows(result))
        .map((Map<String, dynamic> item) => Song.fromJson(item))
        .toList(growable: false);
  }

  Song? _songFromSongsRow(Map<String, dynamic> item) {
    final dynamic artistsData = item['artists'];
    String artistName = 'UNKNOWN ARTIST';

    if (artistsData is Map && artistsData['name'] != null) {
      artistName = artistsData['name'].toString();
    }

    final String id = (item['id'] ?? '').toString();
    final String title = (item['title'] ?? '').toString();
    if (id.isEmpty || title.isEmpty) {
      return null;
    }

    return Song(
      id: id,
      title: title,
      artistName: artistName,
      artistId: item['artist_id']?.toString(),
      languageCode: item['language_code']?.toString(),
      youtubeVideoId: item['youtube_video_id']?.toString(),
      thumbnailUrl: item['thumbnail_url']?.toString(),
      durationSeconds: _asInt(item['duration_seconds']),
      playCount: _asInt(item['play_count']),
    );
  }

  List<dynamic> _extractRows(dynamic result) {
    if (result is List) {
      return result;
    }

    final dynamic data = _tryData(result);
    if (data is List) {
      return data;
    }

    return const <dynamic>[];
  }

  dynamic _extractSingleRow(dynamic result) {
    if (result is Map) {
      return result;
    }

    final dynamic data = _tryData(result);
    if (data is Map) {
      return data;
    }

    return const <String, dynamic>{};
  }

  dynamic _tryData(dynamic result) {
    try {
      return result.data;
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _normalizeMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map((dynamic key, dynamic val) => MapEntry(key.toString(), val));
    }
    return const <String, dynamic>{};
  }

  List<Map<String, dynamic>> _normalizeMapList(List<dynamic> rows) {
    return rows
        .map(_normalizeMap)
        .where((Map<String, dynamic> row) => row.isNotEmpty)
        .toList(growable: false);
  }

  String? _normalizeOptional(String? value) {
    final String? trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }

  int? _asInt(dynamic value) {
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

  void dispose() {}
}
