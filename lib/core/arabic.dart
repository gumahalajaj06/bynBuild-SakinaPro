/// Western digits -> Arabic-Indic digits (and the decimal point).
String arabicDigits(Object value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  final out = StringBuffer();
  for (final ch in value.toString().split('')) {
    if (ch == '.') {
      out.write('٫');
      continue;
    }
    final d = int.tryParse(ch);
    out.write(d == null ? ch : digits[d]);
  }
  return out.toString();
}

final RegExp _marks = RegExp('[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]');

String _plain(String s) =>
    s.replaceAll(_marks, '').replaceAll('\u0671', '\u0627');

/// Removes diacritics and unifies letter variants, for forgiving search.
String normalizeSearch(String s) => _plain(s)
    .replaceAll(RegExp('[\u0623\u0625\u0622]'), '\u0627')
    .replaceAll('\u0649', '\u064A')
    .replaceAll('\u0629', '\u0647')
    .toLowerCase()
    .trim();

/// The text API puts the basmala inside ayah 1 of every surah (except Al-Fatiha).
/// We show it as a separate header, so strip it from the verse itself.
String stripBasmala(String text) {
  const basmala = ['بسم', 'الله', 'الرحمن', 'الرحيم'];
  final words = text.trim().split(RegExp(r'\s+'));
  if (words.length <= basmala.length) return text;
  for (var i = 0; i < basmala.length; i++) {
    if (_plain(words[i]) != basmala[i]) return text;
  }
  return words.skip(basmala.length).join(' ');
}
