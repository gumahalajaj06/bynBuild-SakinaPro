import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Bookmark {
  const Bookmark({
    required this.surah,
    required this.ayah,
    required this.surahName,
    required this.text,
  });

  final int surah;
  final int ayah;
  final String surahName;
  final String text;

  bool matches(int s, int a) => surah == s && ayah == a;

  Map<String, dynamic> toJson() =>
      {'s': surah, 'a': ayah, 'n': surahName, 't': text};

  factory Bookmark.fromJson(Map<String, dynamic> j) => Bookmark(
        surah: j['s'] as int,
        ayah: j['a'] as int,
        surahName: j['n'] as String,
        text: j['t'] as String,
      );
}

/// Small persisted state: reading position, font size, bookmarks, favorite reciters.
class AppState extends ChangeNotifier {
  AppState._(this._p) {
    _bookmarks = _readBookmarks();
  }

  static Future<AppState> load() async =>
      AppState._(await SharedPreferences.getInstance());

  final SharedPreferences _p;

  late double _fontSize = _p.getDouble('fontSize') ?? 30;
  late int _lastSurah = _p.getInt('lastSurah') ?? 0;
  late String _lastSurahName = _p.getString('lastSurahName') ?? '';
  late int _lastPage = _p.getInt('lastPage') ?? 1;
  late Set<int> _favReciters = (_p.getStringList('favReciters') ?? const [])
      .map(int.tryParse)
      .whereType<int>()
      .toSet();
  late List<Bookmark> _bookmarks;

  double get fontSize => _fontSize;
  int get lastSurah => _lastSurah;
  String get lastSurahName => _lastSurahName;
  int get lastPage => _lastPage;
  List<Bookmark> get bookmarks => List.unmodifiable(_bookmarks);
  bool isFavoriteReciter(int id) => _favReciters.contains(id);
  Set<int> get favoriteReciters => Set.unmodifiable(_favReciters);
  bool isBookmarked(int surah, int ayah) =>
      _bookmarks.any((b) => b.matches(surah, ayah));

  Future<void> setFontSize(double v) async {
    _fontSize = v;
    notifyListeners();
    await _p.setDouble('fontSize', v);
  }

  Future<void> setLastRead(int surah, String name) async {
    _lastSurah = surah;
    _lastSurahName = name;
    notifyListeners();
    await _p.setInt('lastSurah', surah);
    await _p.setString('lastSurahName', name);
  }

  Future<void> setLastPage(int page) async {
    if (page == _lastPage) return;
    _lastPage = page;
    await _p.setInt('lastPage', page);
  }

  Future<void> toggleFavoriteReciter(int id) async {
    if (!_favReciters.remove(id)) _favReciters.add(id);
    notifyListeners();
    await _p.setStringList('favReciters', _favReciters.map((e) => '$e').toList());
  }

  Future<void> toggleBookmark(Bookmark b) async {
    final i = _bookmarks.indexWhere((x) => x.matches(b.surah, b.ayah));
    if (i >= 0) {
      _bookmarks.removeAt(i);
    } else {
      _bookmarks.insert(0, b);
    }
    notifyListeners();
    await _p.setStringList(
        'bookmarks', _bookmarks.map((x) => json.encode(x.toJson())).toList());
  }

  List<Bookmark> _readBookmarks() {
    final raw = _p.getStringList('bookmarks') ?? const <String>[];
    final out = <Bookmark>[];
    for (final s in raw) {
      try {
        out.add(Bookmark.fromJson(json.decode(s) as Map<String, dynamic>));
      } catch (_) {
        // skip a corrupted entry
      }
    }
    return out;
  }
}
