import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/arabic.dart';
import '../core/endpoints.dart';
import '../models/models.dart';

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

String describeError(Object e) =>
    e is ApiException ? e.message : 'حدث خطأ غير متوقع، حاول مرة أخرى';

class Api {
  Api._();

  static final http.Client _client = http.Client();
  static final Map<String, Future<dynamic>> _cache = {};

  /// GET + JSON decode, cached per URL. A failed request is not cached, so retry works.
  static Future<dynamic> _json(String url) {
    return _cache.putIfAbsent(url, () async {
      try {
        final res = await _client
            .get(Uri.parse(url), headers: {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 30));
        if (res.statusCode != 200) {
          throw ApiException('تعذر تحميل البيانات (${res.statusCode})');
        }
        return json.decode(utf8.decode(res.bodyBytes));
      } catch (e) {
        _cache.remove(url);
        if (e is ApiException) rethrow;
        throw const ApiException('تعذر تحميل البيانات، تحقق من اتصالك بالإنترنت');
      }
    });
  }

  static Future<List<Surah>> surahs() async {
    final d = await _json('${Endpoints.mp3quran}/suwar?language=ar');
    final list = ((d as Map<String, dynamic>)['suwar'] as List)
        .map((e) => Surah.fromJson(e as Map<String, dynamic>))
        .toList();
    list.sort((a, b) => a.id.compareTo(b.id));
    return list;
  }

  static Future<Map<int, String>> surahNames() async =>
      {for (final s in await surahs()) s.id: s.name};

  static Future<List<Reciter>> reciters() async {
    final d = await _json('${Endpoints.mp3quran}/reciters?language=ar');
    final list = ((d as Map<String, dynamic>)['reciters'] as List)
        .map((e) => Reciter.fromJson(e as Map<String, dynamic>))
        .where((r) => r.moshaf.isNotEmpty)
        .toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  /// Default voice for one-tap listening: Al-Afasy if available.
  static Future<Reciter> defaultReciter() async {
    final all = await reciters();
    return all.firstWhere((r) => r.name.contains('العفاسي'),
        orElse: () => all.first);
  }

  static Future<List<RadioStation>> radios() async {
    final d = await _json('${Endpoints.mp3quran}/radios?language=ar');
    return ((d as Map<String, dynamic>)['radios'] as List)
        .map((e) => RadioStation.fromJson(e as Map<String, dynamic>))
        .where((r) => r.url.isNotEmpty)
        .toList();
  }

  static Future<SurahText> surahText(int number) async {
    final d = await _json('${Endpoints.alquran}/surah/$number/quran-uthmani');
    return SurahText.fromJson(
        (d as Map<String, dynamic>)['data'] as Map<String, dynamic>);
  }

  /// A different verse every day (same verse for the whole day).
  static Future<DailyAyah> ayahOfDay() async {
    final days = DateTime.now().difference(DateTime(2024)).inDays;
    final n = (days * 37) % 6236 + 1;
    final d = await _json('${Endpoints.alquran}/ayah/$n/quran-uthmani');
    final data = (d as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    final surah = data['surah'] as Map<String, dynamic>;
    final inSurah = (data['numberInSurah'] as num).toInt();
    final surahNo = (surah['number'] as num).toInt();
    var text = '${data['text']}'.trim();
    if (inSurah == 1 && surahNo != 1) text = stripBasmala(text);
    return DailyAyah(
      text: text,
      surahName: '${surah['name']}'.trim(),
      surahNumber: surahNo,
      inSurah: inSurah,
    );
  }
}
