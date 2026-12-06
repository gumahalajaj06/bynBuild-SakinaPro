import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

class QueueItem {
  const QueueItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.url,
    this.live = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String url;
  final bool live;
}

/// One player for recitations and radio. Keeps its own queue so that
/// surahs play one after another, including with the screen off.
class AudioController extends ChangeNotifier {
  AudioController() {
    _sub = player.playerStateStream.listen(_onPlayerState);
  }

  final AudioPlayer player = AudioPlayer();
  late final StreamSubscription<PlayerState> _sub;

  List<QueueItem> _queue = const [];
  int _index = -1;
  int _token = 0;
  bool _advancing = false;
  bool _loading = false;
  String? _error;
  double _speed = 1.0;
  Timer? _sleepTimer;
  DateTime? _sleepAt;

  QueueItem? get current =>
      (_index >= 0 && _index < _queue.length) ? _queue[_index] : null;
  bool get hasNext => _index >= 0 && _index < _queue.length - 1;
  bool get hasPrevious => _index > 0;
  bool get loading => _loading;
  double get speed => _speed;
  DateTime? get sleepAt => _sleepAt;

  String? takeError() {
    final e = _error;
    _error = null;
    return e;
  }

  Future<void> playQueue(List<QueueItem> items, int start) async {
    if (items.isEmpty) return;
    _queue = items;
    await _load(start);
  }

  Future<void> _load(int i) async {
    if (i < 0 || i >= _queue.length) return;
    final token = ++_token;
    _index = i;
    _loading = true;
    notifyListeners();
    final item = _queue[i];
    try {
      await player.setAudioSource(AudioSource.uri(
        Uri.parse(item.url),
        tag: MediaItem(id: item.id, title: item.title, artist: item.subtitle),
      ));
      if (token != _token) return;
      await player.setSpeed(item.live ? 1.0 : _speed);
      if (token != _token) return;
      _loading = false;
      notifyListeners();
      unawaited(player.play());
    } on PlayerInterruptedException {
      // a newer request replaced this one
    } catch (_) {
      if (token != _token) return;
      _loading = false;
      _error = 'تعذر تشغيل هذا المقطع. تحقق من اتصالك بالإنترنت.';
      notifyListeners();
    }
  }

  void _onPlayerState(PlayerState s) {
    if (s.processingState == ProcessingState.completed &&
        !_advancing &&
        (current?.live == false) &&
        hasNext) {
      _advancing = true;
      _load(_index + 1).whenComplete(() => _advancing = false);
    }
  }

  Future<void> toggle() async {
    if (player.playing) {
      await player.pause();
      return;
    }
    if (player.processingState == ProcessingState.idle && current != null) {
      await _load(_index);
      return;
    }
    if (player.processingState == ProcessingState.completed) {
      await player.seek(Duration.zero);
    }
    unawaited(player.play());
  }

  Future<void> next() async {
    if (hasNext) await _load(_index + 1);
  }

  Future<void> previous() async {
    if (current?.live ?? true) return;
    if (player.position > const Duration(seconds: 3) || !hasPrevious) {
      await player.seek(Duration.zero);
    } else {
      await _load(_index - 1);
    }
  }

  Future<void> setSpeed(double v) async {
    _speed = v;
    notifyListeners();
    if (current?.live == false) await player.setSpeed(v);
  }

  void setSleepTimer(Duration? d) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepAt = null;
    if (d != null) {
      _sleepAt = DateTime.now().add(d);
      _sleepTimer = Timer(d, () {
        player.pause();
        _sleepAt = null;
        _sleepTimer = null;
        notifyListeners();
      });
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _sleepTimer?.cancel();
    _sub.cancel();
    player.dispose();
    super.dispose();
  }
}
