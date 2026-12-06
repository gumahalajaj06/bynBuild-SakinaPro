import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/arabic.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/api.dart';
import '../services/app_state.dart';
import '../widgets/common.dart';
import 'bookmarks_screen.dart';
import 'surah_reader_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<DailyAyah> _daily = Api.ayahOfDay();

  void _openReader(int number, String name) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => SurahReaderScreen(number: number, name: name),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final lastNo = state.lastSurah == 0 ? 1 : state.lastSurah;
    final lastName = state.lastSurahName.isEmpty ? 'الفاتحة' : state.lastSurahName;

    return GeoBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 180),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('السلام عليكم ورحمة الله',
                          style: AppText.ui(13, color: AppColors.gold)),
                      const SizedBox(height: 2),
                      Text('القرآن الكريم', style: AppText.display(36)),
                    ],
                  ),
                ),
                RoundIconButton(
                  icon: Icons.bookmarks_rounded,
                  tooltip: 'المحفوظات',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const BookmarksScreen()),
                  ),
                ),
                const SizedBox(width: 8),
                RoundIconButton(
                  icon: Icons.format_size_rounded,
                  tooltip: 'حجم الخط',
                  onTap: () => showReaderSettings(context),
                ),
              ],
            ),
            const SizedBox(height: 22),
            GlassCard(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
              borderColor: AppColors.a(AppColors.gold, .45),
              tint: AppColors.a(AppColors.gold, .07),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_stories_rounded, size: 18, color: AppColors.gold),
                      const SizedBox(width: 8),
                      Text('تابع القراءة', style: AppText.ui(13, color: AppColors.gold)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text('سورة $lastName', style: AppText.display(40)),
                  const SizedBox(height: 4),
                  Text('أكمل من حيث توقفت', style: AppText.ui(13, color: AppColors.muted)),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      FilledButton.icon(
                        onPressed: () => _openReader(lastNo, lastName),
                        icon: const Icon(Icons.menu_book_rounded, size: 18),
                        label: const Text('قراءة'),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: () => widget.onNavigate(2),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.goldSoft,
                          side: BorderSide(color: AppColors.a(AppColors.gold, .5)),
                        ),
                        icon: const Icon(Icons.auto_stories_rounded, size: 18),
                        label: const Text('المصحف'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _Quick(icon: Icons.menu_book_rounded, label: 'السور', onTap: () => widget.onNavigate(1)),
                _Quick(icon: Icons.auto_stories_rounded, label: 'المصحف', onTap: () => widget.onNavigate(2)),
                _Quick(icon: Icons.headphones_rounded, label: 'القرّاء', onTap: () => widget.onNavigate(3)),
                _Quick(icon: Icons.sensors_rounded, label: 'الإذاعات', onTap: () => widget.onNavigate(4)),
              ],
            ),
            const SizedBox(height: 28),
            Text('آية اليوم', style: AppText.ui(15, weight: FontWeight.w700, color: AppColors.gold)),
            const SizedBox(height: 10),
            FutureBuilder<DailyAyah>(
              future: _daily,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const SizedBox(height: 120, child: LoadingView());
                }
                if (snap.hasError) {
                  return GlassCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(describeError(snap.error!),
                              style: AppText.ui(14, color: AppColors.muted)),
                        ),
                        TextButton(
                          onPressed: () => setState(() => _daily = Api.ayahOfDay()),
                          child: const Text('إعادة'),
                        ),
                      ],
                    ),
                  );
                }
                final a = snap.data!;
                return GlassCard(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                  child: Column(
                    children: [
                      Text(
                        a.text,
                        textAlign: TextAlign.center,
                        style: AppText.quran(26, height: 2.0),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${a.surahName} • الآية ${arabicDigits(a.inSurah)}',
                        style: AppText.ui(13, color: AppColors.gold),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Quick extends StatelessWidget {
  const _Quick({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.a(AppColors.navy, .9),
              border: Border.all(color: AppColors.a(AppColors.gold, .45)),
            ),
            child: Icon(icon, color: AppColors.gold, size: 26),
          ),
          const SizedBox(height: 8),
          Text(label, style: AppText.ui(12.5, color: AppColors.goldSoft)),
        ],
      ),
    );
  }
}
