import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/arabic.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/api.dart';
import '../services/app_state.dart';
import '../services/audio_controller.dart';
import '../services/playback.dart';
import '../widgets/common.dart';

class RecitersScreen extends StatefulWidget {
  const RecitersScreen({super.key});

  @override
  State<RecitersScreen> createState() => _RecitersScreenState();
}

class _RecitersScreenState extends State<RecitersScreen> {
  late Future<List<Reciter>> _future = Api.reciters();
  String _q = '';
  bool _favOnly = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final fav = state.favoriteReciters;

    return GeoBackground(
      child: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'القرّاء', subtitle: 'المصحف المرتّل بأصوات كبار القرّاء'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: SearchField(
                hint: 'ابحث عن قارئ',
                onChanged: (v) => setState(() => _q = v),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Row(
                children: [
                  _Chip(label: 'الكل', selected: !_favOnly, onTap: () => setState(() => _favOnly = false)),
                  const SizedBox(width: 8),
                  _Chip(label: 'المفضلة', selected: _favOnly, onTap: () => setState(() => _favOnly = true)),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Reciter>>(
                future: _future,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const LoadingView();
                  }
                  if (snap.hasError) {
                    return ErrorView(
                      message: describeError(snap.error!),
                      onRetry: () => setState(() => _future = Api.reciters()),
                    );
                  }
                  final nq = normalizeSearch(_q);
                  var list = snap.data!;
                  if (_favOnly) list = list.where((r) => fav.contains(r.id)).toList();
                  if (nq.isNotEmpty) {
                    list = list.where((r) => normalizeSearch(r.name).contains(nq)).toList();
                  }
                  if (list.isEmpty) {
                    return Center(
                      child: Text(
                        _favOnly ? 'لم تضف قرّاء إلى المفضلة بعد' : 'لا توجد نتائج',
                        style: AppText.ui(15, color: AppColors.muted),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 180),
                    itemCount: list.length,
                    itemBuilder: (_, i) => _ReciterTile(reciter: list[i], isFav: fav.contains(list[i].id)),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: selected ? AppColors.gold : AppColors.a(Colors.white, .06),
          border: Border.all(color: AppColors.a(AppColors.gold, selected ? 1 : .35)),
        ),
        child: Text(label,
            style: AppText.ui(13,
                color: selected ? AppColors.ink : AppColors.goldSoft,
                weight: FontWeight.w700)),
      ),
    );
  }
}

class _ReciterTile extends StatelessWidget {
  const _ReciterTile({required this.reciter, required this.isFav});
  final Reciter reciter;
  final bool isFav;

  @override
  Widget build(BuildContext context) {
    final count = reciter.preferred.surahs.length;
    final extra = reciter.moshaf.length > 1 ? '${arabicDigits(reciter.moshaf.length)} روايات • ' : '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.a(Colors.white, .045),
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => ReciterScreen(reciter: reciter)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
            child: Row(
              children: [
                ReciterAvatar(letter: reciter.initial),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(reciter.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.ui(16, weight: FontWeight.w700)),
                      Text('$extra${arabicDigits(count)} سورة',
                          style: AppText.ui(12, color: AppColors.muted)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'المفضلة',
                  onPressed: () => context.read<AppState>().toggleFavoriteReciter(reciter.id),
                  icon: Icon(
                    isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: isFav ? AppColors.gold : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ReciterScreen extends StatefulWidget {
  const ReciterScreen({super.key, required this.reciter});
  final Reciter reciter;

  @override
  State<ReciterScreen> createState() => _ReciterScreenState();
}

class _ReciterScreenState extends State<ReciterScreen> {
  late Moshaf _m = widget.reciter.preferred;
  late Future<Map<int, String>> _names = Api.surahNames();

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioController>();
    final state = context.watch<AppState>();
    final r = widget.reciter;
    final isFav = state.isFavoriteReciter(r.id);
    final playingId = audio.current?.id;

    return Scaffold(
      body: GeoBackground(
        child: SafeArea(
          child: Column(
            children: [
              TopBar(
                title: r.name,
                actions: [
                  IconButton(
                    tooltip: 'المفضلة',
                    onPressed: () => state.toggleFavoriteReciter(r.id),
                    icon: Icon(
                      isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: AppColors.gold,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: FutureBuilder<Map<int, String>>(
                  future: _names,
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const LoadingView();
                    }
                    if (snap.hasError) {
                      return ErrorView(
                        message: describeError(snap.error!),
                        onRetry: () => setState(() => _names = Api.surahNames()),
                      );
                    }
                    final names = snap.data!;
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 180),
                      children: [
                        Center(child: ReciterAvatar(letter: r.initial, size: 84)),
                        const SizedBox(height: 14),
                        if (r.moshaf.length > 1)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final m in r.moshaf)
                                  _Chip(
                                    label: m.name,
                                    selected: m.id == _m.id,
                                    onTap: () => setState(() => _m = m),
                                  ),
                              ],
                            ),
                          ),
                        FilledButton.icon(
                          onPressed: () => playSurahFrom(context, r, _m, _m.surahs.first),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: Text('تشغيل الكل • ${arabicDigits(_m.surahs.length)} سورة'),
                        ),
                        const SizedBox(height: 14),
                        for (final id in _m.surahs)
                          _SurahRow(
                            id: id,
                            name: names[id] ?? '$id',
                            playing: playingId == 'm${_m.id}_s$id',
                            onTap: () => playSurahFrom(context, r, _m, id),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SurahRow extends StatelessWidget {
  const _SurahRow({required this.id, required this.name, required this.playing, required this.onTap});
  final int id;
  final String name;
  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: playing ? AppColors.a(AppColors.gold, .12) : AppColors.a(Colors.white, .045),
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                StarBadge(label: arabicDigits(id), size: 40),
                const SizedBox(width: 14),
                Expanded(child: Text('سورة $name', style: AppText.display(22))),
                Icon(
                  playing ? Icons.graphic_eq_rounded : Icons.play_arrow_rounded,
                  color: playing ? AppColors.gold : AppColors.goldSoft,
                ),
                const SizedBox(width: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
