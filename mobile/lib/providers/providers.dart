import 'package:noir/models/album.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noir/models/song.dart';
import 'package:noir/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String _likedSongsKey = 'liked_song_ids';
const String _playHistoryKey = 'play_history';
const String _searchHistoryKey = 'search_history';

final supabaseProvider = Provider<SupabaseClient>((Ref ref) {
  return Supabase.instance.client;
});

final apiServiceProvider = Provider<ApiService>((Ref ref) {
  return ApiService(ref.read(supabaseProvider));
});

final currentSongProvider = StateProvider<Song?>((Ref ref) => null);

final isPlayingProvider = StateProvider<bool>((Ref ref) => false);

final languageFilterProvider = StateProvider<String?>((Ref ref) => null);

final searchQueryProvider = StateProvider<String>((Ref ref) => '');

class LikedSongsNotifier extends StateNotifier<List<String>> {
  LikedSongsNotifier() : super(const <String>[]) {
    _load();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    state = prefs.getStringList(_likedSongsKey) ?? const <String>[];
  }

  Future<void> toggle(String songId) async {
    final String normalizedId = songId.trim();
    if (normalizedId.isEmpty) {
      return;
    }

    final Set<String> next = state.toSet();
    if (next.contains(normalizedId)) {
      next.remove(normalizedId);
    } else {
      next.add(normalizedId);
    }

    state = next.toList(growable: false);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_likedSongsKey, state);
  }
}

class PlayHistoryNotifier extends StateNotifier<List<String>> {
  PlayHistoryNotifier() : super(const <String>[]) {
    _load();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    state = prefs.getStringList(_playHistoryKey) ?? const <String>[];
  }

  Future<void> pushSong(String songId) async {
    final String normalizedId = songId.trim();
    if (normalizedId.isEmpty) {
      return;
    }

    final List<String> next = <String>[normalizedId];
    for (final String item in state) {
      if (item != normalizedId) {
        next.add(item);
      }
      if (next.length == 20) {
        break;
      }
    }

    state = next;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_playHistoryKey, state);
  }
}

class SearchHistoryNotifier extends StateNotifier<List<String>> {
  SearchHistoryNotifier() : super(const <String>[]) {
    _load();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    state = prefs.getStringList(_searchHistoryKey) ?? const <String>[];
  }

  Future<void> saveQuery(String query) async {
    final String trimmed = query.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final List<String> next = <String>[trimmed];
    for (final String item in state) {
      if (item.toLowerCase() != trimmed.toLowerCase()) {
        next.add(item);
      }
      if (next.length == 5) {
        break;
      }
    }

    state = next;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_searchHistoryKey, state);
  }
}

final likedSongsProvider = StateNotifierProvider<LikedSongsNotifier, List<String>>((Ref ref) {
  return LikedSongsNotifier();
});

final playHistoryProvider = StateNotifierProvider<PlayHistoryNotifier, List<String>>((Ref ref) {
  return PlayHistoryNotifier();
});

final searchHistoryProvider = StateNotifierProvider<SearchHistoryNotifier, List<String>>((Ref ref) {
  return SearchHistoryNotifier();
});

final songsProvider = FutureProvider.family<List<Song>, String?>((Ref ref, String? lang) async {
  return ref.read(apiServiceProvider).getSongs(languageCode: lang);
});

final featuredTracksProvider = FutureProvider<List<Song>>((Ref ref) async {
  return ref.read(apiServiceProvider).getFeaturedTracks();
});

final topTracksProvider = FutureProvider<List<Song>>((Ref ref) async {
  return ref.read(apiServiceProvider).getTopTracks(limit: 10);
});

final newArrivalAlbumsProvider = FutureProvider<List<AlbumSummary>>((Ref ref) async {
  return ref.read(apiServiceProvider).getNewArrivalAlbums(limit: 5);
});

final searchResultsProvider = FutureProvider.family<List<Song>, String>((Ref ref, String query) async {
  if (query.isEmpty) {
    return const <Song>[];
  }

  return ref.read(apiServiceProvider).searchSongs(
        query,
        lang: ref.watch(languageFilterProvider),
      );
});

final likedSongItemsProvider = FutureProvider<List<Song>>((Ref ref) async {
  final List<String> ids = ref.watch(likedSongsProvider);
  return _fetchSongsByIds(ref.read(apiServiceProvider), ids);
});

final playHistorySongItemsProvider = FutureProvider<List<Song>>((Ref ref) async {
  final List<String> ids = ref.watch(playHistoryProvider);
  return _fetchSongsByIds(ref.read(apiServiceProvider), ids.take(20).toList(growable: false));
});

Future<List<Song>> _fetchSongsByIds(ApiService apiService, List<String> ids) async {
  final List<Song> songs = <Song>[];
  for (final String id in ids) {
    final Song? song = await apiService.getSongById(id);
    if (song != null) {
      songs.add(song);
    }
  }
  return songs;
}
