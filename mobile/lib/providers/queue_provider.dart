import 'package:flutter/foundation.dart';
import 'package:noir/models/song.dart';

class QueueProvider extends ChangeNotifier {
  final List<Song> _queue = <Song>[];
  int _currentIndex = -1;
  bool _isPlaying = false;

  List<Song> get queue => List<Song>.unmodifiable(_queue);

  int get currentIndex => _currentIndex;

  Song? get currentSong {
    if (_currentIndex < 0 || _currentIndex >= _queue.length) {
      return null;
    }
    return _queue[_currentIndex];
  }

  List<Song> get upNext {
    if (_currentIndex < 0 || _queue.isEmpty) {
      return const <Song>[];
    }

    final int start = _currentIndex + 1;
    if (start >= _queue.length) {
      return const <Song>[];
    }

    final int end = (start + 3).clamp(0, _queue.length);
    return List<Song>.unmodifiable(_queue.sublist(start, end));
  }

  bool get isPlaying => _isPlaying;

  void playSong(Song song, {List<Song>? context}) {
    if (context != null && context.isNotEmpty) {
      _queue
        ..clear()
        ..addAll(context);
    } else if (_queue.isEmpty) {
      _queue.add(song);
    }

    int nextIndex = _queue.indexWhere((Song item) => item.id == song.id);
    if (nextIndex == -1) {
      _queue.add(song);
      nextIndex = _queue.length - 1;
    }

    _currentIndex = nextIndex;
    _isPlaying = true;
    notifyListeners();
  }

  void addToQueue(Song song) {
    _queue.add(song);
    if (_currentIndex == -1) {
      _currentIndex = 0;
    }
    notifyListeners();
  }

  void playNext(Song song) {
    if (_queue.isEmpty || _currentIndex == -1) {
      _queue.add(song);
      _currentIndex = 0;
      notifyListeners();
      return;
    }

    final int insertIndex = _currentIndex + 1;
    _queue.insert(insertIndex, song);
    notifyListeners();
  }

  void skipNext() {
    if (_currentIndex + 1 >= _queue.length) {
      return;
    }
    _currentIndex += 1;
    notifyListeners();
  }

  void skipPrevious() {
    if (_currentIndex <= 0) {
      return;
    }
    _currentIndex -= 1;
    notifyListeners();
  }

  void togglePlayPause() {
    _isPlaying = !_isPlaying;
    notifyListeners();
  }

  void setPlaying(bool value) {
    if (_isPlaying == value) {
      return;
    }
    _isPlaying = value;
    notifyListeners();
  }
}
