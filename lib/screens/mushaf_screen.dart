import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/arabic.dart';
import '../core/endpoints.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/api.dart';
import '../services/app_state.dart';
import '../widgets/common.dart';

/// Index of the image source that last worked, so later pages skip dead mirrors.
int _preferredSource = 0;

/// Madinah-style mushaf, one image per page, fetched from the internet.
class MushafScreen extends StatefulWidget {
  const MushafScreen({super.key, this.initialPage, this.embedded = true});

  final int? initialPage;
  final bool embedded;

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  late final PageController _pc;
  late int _page;
  List<Surah> _surahs = const [];

  @override
  void initState() {
    super.initState();
    final start = widget.initialPage ?? context.read<AppState>().lastPage;
    _page = start < 1 ? 1 : (start > Endpoints.totalPages ? Endpoints.totalPages : start);
    _pc = PageController(initialPage: _page - 1);
    Api.surahs().then((s) {
      if (mounted) setState(() => _surahs = s);
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  String get _surahName {
    Surah? best;
    for (final s in _surahs) {
      if (s.startPage <= _page) best = s;
    }
    return best == null ? 'المصحف الشريف' : 'سورة ${best.name}';
  }

  void _precache(int page) {
    if (page < 1 || page > Endpoints.totalPages || !mounted) return;
    final url = Endpoints.pageUrls(page)[_preferredSource];
    precacheImage(CachedNetworkImageProvider(url), context, onError: (_, __) {});
  }

  void _onPageChanged(int i) {
    setState(() => _page = i + 1);
    context.read<AppState>().setLastPage(i + 1);
    _precache(i + 2);
    _precache(i + 3);
  }

  void _jump(int page) {
    final p = page < 1 ? 1 : (page > Endpoints.totalPages ? Endpoints.totalPages : page);
    _pc.jumpToPage(p - 1);
  }

  void _openJumpSheet() {
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(sheet).viewInsets.bottom),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('اذهب إلى', style: AppText.ui(16, weight: FontWeight.w700)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        keyboardType: TextInputType.number,
                        style: AppText.ui(15),
                        decoration: const InputDecoration(
                          hintText: 'رقم الصفحة (١ - ٦٠٤)',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                        onSubmitted: (v) {
                          final n = int.tryParse(v.trim());
                          if (n != null) {
                            Navigator.pop(sheet);
                            _jump(n);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: () {
                        final n = int.tryParse(controller.text.trim());
                        if (n != null) {
                          Navigator.pop(sheet);
                          _jump(n);
                        }
                      },
                      child: const Text('اذهب'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 320,
                  child: ListView.builder(
                    itemCount: _surahs.length,
                    itemBuilder: (_, i) {
                      final s = _surahs[i];
                      return ListTile(
                        dense: true,
                        leading: StarBadge(label: arabicDigits(s.id), size: 36),
                        title: Text(s.name, style: AppText.display(20)),
                        trailing: Text('ص ${arabicDigits(s.startPage)}',
                            style: AppText.ui(12, color: AppColors.muted)),
                        onTap: () {
                          Navigator.pop(sheet);
                          _jump(s.startPage);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(controller.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final bar = TopBar(
      title: _surahName,
      subtitle: 'صفحة ${arabicDigits(_page)} من ${arabicDigits(Endpoints.totalPages)}',
      showBack: !widget.embedded,
      onTitleTap: _openJumpSheet,
      actions: [
        IconButton(
          tooltip: 'اذهب إلى',
          onPressed: _openJumpSheet,
          icon: const Icon(Icons.travel_explore_rounded, color: AppColors.gold),
        ),
      ],
    );

    final pages = PageView.builder(
      controller: _pc,
      itemCount: Endpoints.totalPages,
      onPageChanged: _onPageChanged,
      itemBuilder: (_, i) => QuranPageImage(page: i + 1),
    );

    final body = GeoBackground(
      child: SafeArea(
        child: Column(children: [bar, Expanded(child: pages)]),
      ),
    );
    return widget.embedded ? body : Scaffold(body: body);
  }
}

/// One mushaf page on a parchment sheet, with automatic fallback between mirrors.
class QuranPageImage extends StatefulWidget {
  const QuranPageImage({super.key, required this.page});
  final int page;

  @override
  State<QuranPageImage> createState() => _QuranPageImageState();
}

class _QuranPageImageState extends State<QuranPageImage> {
  late final List<String> _urls = Endpoints.pageUrls(widget.page);
  int _i = _preferredSource;
  int _retry = 0;

  void _advance() {
    if (!mounted || _i >= _urls.length - 1) return;
    setState(() {
      _i++;
      _preferredSource = _i;
    });
  }

  void _restart() => setState(() {
        _i = 0;
        _preferredSource = 0;
        _retry++;
      });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 150),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.parchment,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.gold, width: 1.2),
          boxShadow: [
            BoxShadow(color: AppColors.a(Colors.black, .35), blurRadius: 18, offset: const Offset(0, 8)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: CachedNetworkImage(
            key: ValueKey('${widget.page}-$_i-$_retry'),
            imageUrl: _urls[_i],
            fit: BoxFit.contain,
            width: double.infinity,
            height: double.infinity,
            placeholder: (_, __) => const Center(
              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold),
            ),
            errorWidget: (_, __, ___) => _PageFailure(
              canAdvance: _i < _urls.length - 1,
              onAdvance: _advance,
              onRetry: _restart,
            ),
          ),
        ),
      ),
    );
  }
}

class _PageFailure extends StatefulWidget {
  const _PageFailure({required this.canAdvance, required this.onAdvance, required this.onRetry});
  final bool canAdvance;
  final VoidCallback onAdvance;
  final VoidCallback onRetry;

  @override
  State<_PageFailure> createState() => _PageFailureState();
}

class _PageFailureState extends State<_PageFailure> {
  @override
  void initState() {
    super.initState();
    if (widget.canAdvance) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onAdvance());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.canAdvance) {
      return const Center(
        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold),
      );
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded, size: 40, color: AppColors.ink),
          const SizedBox(height: 10),
          Text('تعذر تحميل الصفحة', style: AppText.ui(15, color: AppColors.ink)),
          const SizedBox(height: 12),
          FilledButton(onPressed: widget.onRetry, child: const Text('إعادة المحاولة')),
        ],
      ),
    );
  }
}
