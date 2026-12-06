import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/arabic.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/api.dart';
import '../services/audio_controller.dart';
import '../widgets/common.dart';

class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key});

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> {
  late Future<List<RadioStation>> _future = Api.radios();
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioController>();
    final playingId = audio.current?.id;

    return GeoBackground(
      child: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'الإذاعات', subtitle: 'بث مباشر على مدار الساعة'),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: SearchField(
                hint: 'ابحث عن إذاعة',
                onChanged: (v) => setState(() => _q = v),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<RadioStation>>(
                future: _future,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const LoadingView();
                  }
                  if (snap.hasError) {
                    return ErrorView(
                      message: describeError(snap.error!),
                      onRetry: () => setState(() => _future = Api.radios()),
                    );
                  }
                  final nq = normalizeSearch(_q);
                  final list = nq.isEmpty
                      ? snap.data!
                      : snap.data!.where((r) => normalizeSearch(r.name).contains(nq)).toList();
                  if (list.isEmpty) {
                    return Center(
                      child: Text('لا توجد نتائج', style: AppText.ui(15, color: AppColors.muted)),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 180),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final r = list[i];
                      final id = 'radio_${r.id}';
                      final playing = playingId == id;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: playing
                              ? AppColors.a(AppColors.gold, .12)
                              : AppColors.a(Colors.white, .045),
                          borderRadius: BorderRadius.circular(20),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () {
                              if (playing) {
                                audio.toggle();
                              } else {
                                audio.playQueue([
                                  QueueItem(
                                    id: id,
                                    title: r.name,
                                    subtitle: 'بث مباشر',
                                    url: r.url,
                                    live: true,
                                  ),
                                ], 0);
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                              child: Row(
                                children: [
                                  StarBadge(
                                    icon: Icons.sensors_rounded,
                                    size: 44,
                                    color: playing ? AppColors.gold : AppColors.muted,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(r.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppText.ui(15, weight: FontWeight.w700, height: 1.4)),
                                  ),
                                  if (playing)
                                    const Icon(Icons.graphic_eq_rounded, color: AppColors.gold)
                                  else
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 7,
                                          height: 7,
                                          decoration: const BoxDecoration(
                                              shape: BoxShape.circle, color: AppColors.live),
                                        ),
                                        const SizedBox(width: 6),
                                        Text('مباشر', style: AppText.ui(12, color: AppColors.muted)),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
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
