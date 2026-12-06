import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/arabic.dart';
import '../core/theme.dart';
import '../services/app_state.dart';
import '../widgets/common.dart';
import 'surah_reader_screen.dart';

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = state.bookmarks;
    return Scaffold(
      body: GeoBackground(
        child: SafeArea(
          child: Column(
            children: [
              const TopBar(title: 'المحفوظات'),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            'لم تحفظ أي آية بعد.\nاضغط على رقم الآية أثناء القراءة لحفظها.',
                            textAlign: TextAlign.center,
                            style: AppText.ui(15, color: AppColors.muted, height: 1.8),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final b = items[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Material(
                              color: AppColors.a(Colors.white, .05),
                              borderRadius: BorderRadius.circular(20),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                                  builder: (_) => SurahReaderScreen(
                                    number: b.surah,
                                    name: b.surahName,
                                    initialAyah: b.ayah,
                                  ),
                                )),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 14, 6, 12),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(b.text,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppText.quran(20, height: 1.9)),
                                            const SizedBox(height: 4),
                                            Text(
                                              'سورة ${b.surahName} • الآية ${arabicDigits(b.ayah)}',
                                              style: AppText.ui(12, color: AppColors.gold),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'حذف',
                                        onPressed: () => state.toggleBookmark(b),
                                        icon: const Icon(Icons.delete_outline_rounded,
                                            color: AppColors.muted),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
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
