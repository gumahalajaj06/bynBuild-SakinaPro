import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/arabic.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/api.dart';
import '../services/app_state.dart';
import '../services/playback.dart';
import '../widgets/common.dart';

const String _basmala = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ';

class SurahReaderScreen extends StatefulWidget {
  const SurahReaderScreen({
    super.key,
    required this.number,
    required this.name,
    this.initialAyah,
  });

  final int number;
  final String name;
  final int? initialAyah;

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  late Future<SurahText> _future = Api.surahText(widget.number);
  final GlobalKey _targetKey = GlobalKey();
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AppState>().setLastRead(widget.number, widget.name);
    });
  }

  void _retry() => setState(() => _future = Api.surahText(widget.number));

  void _toast(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  String _verseText(SurahText t, Ayah a) =>
      (a.inSurah == 1 && t.number != 1) ? stripBasmala(a.text) : a.text;

  void _showAyah(SurahText t, Ayah a) {
    final state = context.read<AppState>();
    final text = _verseText(t, a);
    final marked = state.isBookmarked(t.number, a.inSurah);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text,
                  textAlign: TextAlign.center,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.quran(24)),
              const SizedBox(height: 6),
              Text('${widget.name} • الآية ${arabicDigits(a.inSurah)}',
                  style: AppText.ui(13, color: AppColors.gold)),
              const Divider(height: 28),
              ListTile(
                leading: const Icon(Icons.copy_rounded),
                title: const Text('نسخ الآية'),
                onTap: () {
                  Clipboard.setData(ClipboardData(
                      text: '$text ﴿${arabicDigits(a.inSurah)}﴾ — سورة ${widget.name}'));
                  Navigator.pop(sheet);
                  _toast('تم نسخ الآية');
                },
              ),
              ListTile(
                leading: Icon(marked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
                title: Text(marked ? 'إزالة من المحفوظات' : 'حفظ الآية'),
                onTap: () {
                  state.toggleBookmark(Bookmark(
                    surah: t.number,
                    ayah: a.inSurah,
                    surahName: widget.name,
                    text: text,
                  ));
                  Navigator.pop(sheet);
                  _toast(marked ? 'أُزيلت من المحفوظات' : 'تم الحفظ');
                },
              ),
              ListTile(
                leading: const Icon(Icons.headphones_rounded),
                title: const Text('استماع للسورة'),
                onTap: () {
                  Navigator.pop(sheet);
                  playSurahWithDefaultReciter(context, t.number);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final fs = state.fontSize;

    return Scaffold(
      body: GeoBackground(
        child: SafeArea(
          child: Column(
            children: [
              TopBar(
                title: 'سورة ${widget.name}',
                actions: [
                  IconButton(
                    tooltip: 'حجم الخط',
                    onPressed: () => showReaderSettings(context),
                    icon: const Icon(Icons.format_size_rounded, color: AppColors.gold),
                  ),
                  IconButton(
                    tooltip: 'استماع',
                    onPressed: () => playSurahWithDefaultReciter(context, widget.number),
                    icon: const Icon(Icons.headphones_rounded, color: AppColors.gold),
                  ),
                ],
              ),
              Expanded(
                child: FutureBuilder<SurahText>(
                  future: _future,
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const LoadingView();
                    }
                    if (snap.hasError) {
                      return ErrorView(message: describeError(snap.error!), onRetry: _retry);
                    }
                    final t = snap.data!;
                    _scheduleScroll();
                    return _content(t, fs, state);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _scheduleScroll() {
    if (_scrolled || widget.initialAyah == null) return;
    _scrolled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _targetKey.currentContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(ctx,
            alignment: 0.1, duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
      }
    });
  }

  Widget _content(SurahText t, double fs, AppState state) {
    final groups = <int, List<Ayah>>{};
    for (final a in t.ayahs) {
      groups.putIfAbsent(a.page, () => <Ayah>[]).add(a);
    }
    final showBasmala = t.number != 1 && t.number != 9;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 60),
      child: Column(
        children: [
          _Banner(name: widget.name, count: t.count, makki: t.makki),
          if (showBasmala)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Text(_basmala,
                  textAlign: TextAlign.center, style: AppText.quran(fs * .95, color: AppColors.goldSoft)),
            ),
          for (final e in groups.entries)
            _PageBlock(
              key: (widget.initialAyah != null && e.value.any((a) => a.inSurah == widget.initialAyah))
                  ? _targetKey
                  : null,
              page: e.key,
              ayahs: e.value,
              fontSize: fs,
              textOf: (a) => _verseText(t, a),
              isMarked: (a) => state.isBookmarked(t.number, a.inSurah),
              onTap: (a) => _showAyah(t, a),
            ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.name, required this.count, required this.makki});
  final String name;
  final int count;
  final bool makki;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(vertical: 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.a(AppColors.gold, .5), width: 1.2),
        gradient: LinearGradient(
          colors: [AppColors.a(AppColors.gold, .14), AppColors.a(AppColors.gold, .03)],
        ),
      ),
      child: Column(
        children: [
          Text('سورة $name', style: AppText.display(38, color: AppColors.goldSoft)),
          const SizedBox(height: 4),
          Text(
            '${makki ? 'مكية' : 'مدنية'} • ${arabicDigits(count)} آية',
            style: AppText.ui(13, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _PageBlock extends StatelessWidget {
  const _PageBlock({
    super.key,
    required this.page,
    required this.ayahs,
    required this.fontSize,
    required this.textOf,
    required this.isMarked,
    required this.onTap,
  });

  final int page;
  final List<Ayah> ayahs;
  final double fontSize;
  final String Function(Ayah) textOf;
  final bool Function(Ayah) isMarked;
  final void Function(Ayah) onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      decoration: BoxDecoration(
        color: AppColors.a(AppColors.navy, .72),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.a(AppColors.gold, .16)),
      ),
      child: Column(
        children: [
          Text.rich(
            TextSpan(
              children: [
                for (final a in ayahs) ...[
                  TextSpan(text: '${textOf(a)} '),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: GestureDetector(
                      onTap: () => onTap(a),
                      child: AyahMarker(
                        number: a.inSurah,
                        size: fontSize * .92,
                        marked: isMarked(a),
                      ),
                    ),
                  ),
                  const TextSpan(text: ' '),
                ],
              ],
            ),
            textAlign: TextAlign.justify,
            textDirection: TextDirection.rtl,
            style: AppText.quran(fontSize),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: Divider(color: AppColors.a(AppColors.gold, .25))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('صفحة ${arabicDigits(page)}',
                    style: AppText.ui(12, color: AppColors.a(AppColors.gold, .8))),
              ),
              Expanded(child: Divider(color: AppColors.a(AppColors.gold, .25))),
            ],
          ),
        ],
      ),
    );
  }
}
