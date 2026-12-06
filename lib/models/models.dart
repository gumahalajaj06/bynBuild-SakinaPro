int _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
String _s(Object? v) => '${v ?? ''}'.trim();

class Surah {
  const Surah({
    required this.id,
    required this.name,
    required this.startPage,
    required this.endPage,
    required this.makki,
  });

  final int id;
  final String name;
  final int startPage;
  final int endPage;
  final bool makki;

  String get typeLabel => makki ? 'مكية' : 'مدنية';

  factory Surah.fromJson(Map<String, dynamic> j) => Surah(
        id: _int(j['id']),
        name: _s(j['name']),
        startPage: _int(j['start_page']),
        endPage: _int(j['end_page']),
        makki: _int(j['makkia']) == 1,
      );
}

class Moshaf {
  const Moshaf({
    required this.id,
    required this.name,
    required this.server,
    required this.surahs,
  });

  final int id;
  final String name;
  final String server;
  final List<int> surahs;

  String audioUrl(int surah) {
    final base = server.endsWith('/') ? server : '$server/';
    return '$base${surah.toString().padLeft(3, '0')}.mp3';
  }

  factory Moshaf.fromJson(Map<String, dynamic> j) => Moshaf(
        id: _int(j['id']),
        name: _s(j['name']),
        server: _s(j['server']),
        surahs: (_s(j['surah_list'])
            .split(',')
            .map((e) => int.tryParse(e.trim()))
            .whereType<int>()
            .toList()
          ..sort()),
      );
}

class Reciter {
  const Reciter({required this.id, required this.name, required this.moshaf});

  final int id;
  final String name;
  final List<Moshaf> moshaf;

  String get initial => name.trim().isEmpty ? '؟' : name.trim().substring(0, 1);

  /// Prefers Hafs, then the most complete recitation.
  Moshaf get preferred {
    int score(Moshaf m) => (m.name.contains('حفص') ? 1000 : 0) + m.surahs.length;
    var best = moshaf.first;
    for (final m in moshaf) {
      if (score(m) > score(best)) best = m;
    }
    return best;
  }

  factory Reciter.fromJson(Map<String, dynamic> j) => Reciter(
        id: _int(j['id']),
        name: _s(j['name']),
        moshaf: ((j['moshaf'] as List?) ?? const [])
            .map((e) => Moshaf.fromJson(e as Map<String, dynamic>))
            .where((m) => m.server.isNotEmpty && m.surahs.isNotEmpty)
            .toList(),
      );
}

class RadioStation {
  const RadioStation({required this.id, required this.name, required this.url});

  final int id;
  final String name;
  final String url;

  factory RadioStation.fromJson(Map<String, dynamic> j) => RadioStation(
        id: _int(j['id']),
        name: _s(j['name']),
        url: _s(j['url']),
      );
}

class Ayah {
  const Ayah({
    required this.number,
    required this.inSurah,
    required this.text,
    required this.page,
  });

  final int number;
  final int inSurah;
  final String text;
  final int page;
}

class SurahText {
  const SurahText({
    required this.number,
    required this.name,
    required this.makki,
    required this.ayahs,
  });

  final int number;
  final String name;
  final bool makki;
  final List<Ayah> ayahs;

  int get count => ayahs.length;

  factory SurahText.fromJson(Map<String, dynamic> d) {
    final ayahs = (d['ayahs'] as List).map((e) {
      final m = e as Map<String, dynamic>;
      return Ayah(
        number: _int(m['number']),
        inSurah: _int(m['numberInSurah']),
        text: _s(m['text']),
        page: _int(m['page']),
      );
    }).toList();
    return SurahText(
      number: _int(d['number']),
      name: _s(d['name']),
      makki: _s(d['revelationType']).toLowerCase().startsWith('mecc'),
      ayahs: ayahs,
    );
  }
}

class DailyAyah {
  const DailyAyah({
    required this.text,
    required this.surahName,
    required this.surahNumber,
    required this.inSurah,
  });

  final String text;
  final String surahName;
  final int surahNumber;
  final int inSurah;
}
