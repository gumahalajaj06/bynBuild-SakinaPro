import 'package:flutter/material.dart';

import '../core/arabic.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/api.dart';
import '../services/playback.dart';
import '../widgets/common.dart';
import 'mushaf_screen.dart';
import 'surah_reader_screen.dart';

class SurahListScreen extends StatefulWidget {
  const SurahListScreen({super.key});

  @override
  State<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends State<SurahListScreen> {
  late Future<List<Surah>> _future = Api.surahs();
  String _q = '';

  @override
  Widget build(BuildContext context) {
    return GeoBackground(
      child: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'فهرس السور', subtitle: '١١٤ سورة • اقرأ أو استمع'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: SearchField(
                hint: 'ابحث باسم السورة أو رقمها',
                onChanged: (v) => setState(() => _q = v),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Surah>>(
                future: _future,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const LoadingView();
                  }
                  if (snap.hasError) {
                    return ErrorView(
                      message: describeError(snap.error!),
                      onRetry: () => setState(() => _future = Api.surahs()),
                    );
                  }
                  final nq = normalizeSearch(_q);
                  final list = nq.isEmpty
                      ? snap.data!
                      : snap.data!
                          .where((s) =>
                              normalizeSearch(s.name).contains(nq) || '${s.id}' == nq)
                          .toList();
                  if (list.isEmpty) {
                    return Center(
                      child: Text('لا توجد نتائج', style: AppText.ui(15, color: AppColors.muted)),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 180),
                    itemCount: list.length,
                    itemBuilder: (_, i) => _SurahTile(surah: list[i]),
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

class _SurahTile extends StatelessWidget {
  const _SurahTile({required this.surah});
  final Surah surah;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.a(Colors.white, .045),
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => SurahReaderScreen(number: surah.id, name: surah.name),
          )),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
            child: Row(
              children: [
                StarBadge(label: arabicDigits(surah.id), size: 46),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(surah.name, style: AppText.display(24)),
                      Text(
                        '${surah.typeLabel} • صفحة ${arabicDigits(surah.startPage)}',
                        style: AppText.ui(12, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'المصحف',
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => MushafScreen(initialPage: surah.startPage, embedded: false),
                  )),
                  icon: const Icon(Icons.auto_stories_rounded, color: AppColors.gold),
                ),
                IconButton(
                  tooltip: 'استماع',
                  onPressed: () => playSurahWithDefaultReciter(context, surah.id),
                  icon: const Icon(Icons.play_circle_outline_rounded, color: AppColors.goldSoft),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
