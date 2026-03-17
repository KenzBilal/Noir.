import 'dart:async';

import 'package:flutter/material.dart';
import 'package:noir/models/song.dart';
import 'package:noir/services/playback_service.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PlayerProvider extends ChangeNotifier {
  Song? currentSong;
  bool isPlaying = false;
  bool isLoading = false;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  String? error;

  WebViewController? _webViewController;
  Timer? _positionTimer;

  Future<void> setWebViewController(WebViewController controller) async {
    _webViewController = controller;
    await PlaybackService.instance.loadCurrentSongInWebView(controller);
    if (currentSong != null) {
      isPlaying = true;
      isLoading = false;
      _startTicker();
      notifyListeners();
    }
  }

  Future<void> playSong(Song song) async {
    currentSong = song;
    isLoading = true;
    error = null;
    position = Duration.zero;
    duration = Duration(seconds: song.durationSeconds ?? 0);
    notifyListeners();

    await PlaybackService.instance.play(song);

    error = PlaybackService.instance.error;
    if (_webViewController != null) {
      await PlaybackService.instance.loadCurrentSongInWebView(_webViewController!);
    }

    isPlaying = error == null;
    isLoading = false;
    if (isPlaying) {
      _startTicker();
    } else {
      _stopTicker();
    }
    notifyListeners();
  }

  Future<void> pause() async {
    final WebViewController? controller = _webViewController;
    if (controller != null) {
      await controller
          .runJavaScript("document.querySelector('video').pause()");
    }
    isPlaying = false;
    _stopTicker();
    notifyListeners();
  }

  Future<void> resume() async {
    final WebViewController? controller = _webViewController;
    if (controller != null) {
      await controller.runJavaScript("document.querySelector('video').play()");
    }
    isPlaying = true;
    _startTicker();
    notifyListeners();
  }

  Future<void> seek(Duration d) async {
    final Duration max = duration.inSeconds > 0 ? duration : d;
    final Duration next = d > max ? max : d;
    position = next;

    final WebViewController? controller = _webViewController;
    if (controller != null) {
      await controller.runJavaScript(
        "var v=document.querySelector('video'); if(v){v.currentTime=${next.inSeconds};}",
      );
    }

    notifyListeners();
  }

  Future<void> stop() async {
    final WebViewController? controller = _webViewController;
    if (controller != null) {
      await controller
          .runJavaScript("document.querySelector('video').pause()");
    }
    isPlaying = false;
    position = Duration.zero;
    _stopTicker();
    notifyListeners();
  }

  void _startTicker() {
    _stopTicker();
    _positionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isPlaying) {
        return;
      }
      final Duration max = duration.inSeconds > 0
          ? duration
          : Duration(seconds: currentSong?.durationSeconds ?? 0);
      if (max.inSeconds <= 0) {
        return;
      }
      if (position >= max) {
        isPlaying = false;
        _stopTicker();
      } else {
        position += const Duration(seconds: 1);
      }
      notifyListeners();
    });
  }

  void _stopTicker() {
    _positionTimer?.cancel();
    _positionTimer = null;
  }

  bool isLiked(Song song) => false;
  void toggleLike(Song song) {}
  void addToPlaylist(Song song) {}

  void playNext() {}
  void playPrevious() {}

  @override
  void dispose() {
    _stopTicker();
    super.dispose();
  }
}
