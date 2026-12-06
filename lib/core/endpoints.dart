/// All remote sources live here. Change a URL once and the whole app follows.
class Endpoints {
  Endpoints._();

  /// mp3quran.net API v3: surah index, reciters, radio stations.
  static const mp3quran = 'https://www.mp3quran.net/api/v3';

  /// alquran.cloud: Uthmani text of the Quran.
  static const alquran = 'https://api.alquran.cloud/v1';

  static const totalPages = 604;

  /// Mushaf page images (001.png ... 604.png). Tried in order until one loads.
  static const pageBases = <String>[
    'https://govarjabbar.github.io/Quran-PNG/',
    'https://cdn.jsdelivr.net/gh/GovarJabbar/Quran-PNG/',
    'https://raw.githubusercontent.com/GovarJabbar/Quran-PNG/master/',
    'https://raw.githubusercontent.com/GovarJabbar/Quran-PNG/main/',
  ];

  static List<String> pageUrls(int page) {
    final n = page.toString().padLeft(3, '0');
    return [for (final b in pageBases) '$b$n.png'];
  }
}
