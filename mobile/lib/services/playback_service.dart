import 'package:noir/models/song.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PlaybackService {
  PlaybackService._private();

  static final PlaybackService _instance = PlaybackService._private();
  static PlaybackService get instance => _instance;

  Song? _currentSong;
  String? _currentEmbedUrl;
  bool _isLoading = false;
  String? _error;

  Song? get currentSong => _currentSong;
  String? get currentEmbedUrl => _currentEmbedUrl;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> play(Song song) async {
    _isLoading = true;
    _error = null;
    _currentSong = song;

    final String? videoId = song.youtubeVideoId?.trim();
    if (videoId == null || videoId.isEmpty) {
      _currentEmbedUrl = null;
      _error = 'Playback unavailable for this track';
      _isLoading = false;
      return;
    }

    _currentEmbedUrl =
        'https://www.youtube.com/embed/$videoId?autoplay=1&playsinline=1&controls=0';
    _isLoading = false;
  }

  Future<void> loadCurrentSongInWebView(WebViewController controller) async {
    final String? url = _currentEmbedUrl;
    if (url == null || url.isEmpty) {
      return;
    }
    await controller.loadRequest(Uri.parse(url));
  }
}
