import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import 'api.dart';
import 'audio_controller.dart';

/// Plays [surah] from [moshaf] and queues the rest of that recitation after it.
Future<void> playSurahFrom(
    BuildContext context, Reciter reciter, Moshaf moshaf, int surah) async {
  final audio = context.read<AudioController>();
  final messenger = ScaffoldMessenger.of(context);
  try {
    final names = await Api.surahNames();
    final items = [
      for (final id in moshaf.surahs)
        QueueItem(
          id: 'm${moshaf.id}_s$id',
          title: 'سورة ${names[id] ?? id}',
          subtitle: reciter.name,
          url: moshaf.audioUrl(id),
        ),
    ];
    final start = items.indexWhere((e) => e.id == 'm${moshaf.id}_s$surah');
    await audio.playQueue(items, start < 0 ? 0 : start);
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(describeError(e))));
  }
}

/// One-tap listening with the default reciter.
Future<void> playSurahWithDefaultReciter(
    BuildContext context, int surah) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final r = await Api.defaultReciter();
    if (!context.mounted) return;
    await playSurahFrom(context, r, r.preferred, surah);
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(describeError(e))));
  }
}
