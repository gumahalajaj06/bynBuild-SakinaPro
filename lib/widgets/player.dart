import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';

import '../core/arabic.dart';
import '../core/theme.dart';
import '../services/audio_controller.dart';
import 'common.dart';

/// Compact player that floats above the navigation bar.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioController>();
    final item = audio.current;
    if (item == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: GestureDetector(
        onTap: () => showPlayerSheet(context),
        child: GlassCard(
          radius: 22,
          blur: 20,
          padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
          borderColor: AppColors.a(AppColors.gold, .35),
          tint: AppColors.a(AppColors.navy, .82),
          child: Row(
            children: [
              StarBadge(
                icon: item.live ? Icons.sensors_rounded : Icons.headphones_rounded,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.ui(14, weight: FontWeight.w700)),
                    Text(item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.ui(12, color: AppColors.muted)),
                  ],
                ),
              ),
              _PlayButton(audio: audio, size: 30),
              if (!item.live)
                IconButton(
                  onPressed: audio.hasNext ? audio.next : null,
                  icon: const Icon(Icons.skip_next_rounded),
                  color: AppColors.goldSoft,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.audio, required this.size});
  final AudioController audio;
  final double size;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PlayerState>(
      stream: audio.player.playerStateStream,
      builder: (context, snap) {
        final st = snap.data;
        final playing = st?.playing ?? false;
        final busy = audio.loading ||
            st?.processingState == ProcessingState.loading ||
            st?.processingState == ProcessingState.buffering;
        if (busy && playing || audio.loading) {
          return SizedBox(
            width: size + 16,
            height: size + 16,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: const CircularProgressIndicator(strokeWidth: 2.2),
            ),
          );
        }
        return IconButton(
          onPressed: audio.toggle,
          iconSize: size,
          color: AppColors.gold,
          icon: Icon(playing ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded),
        );
      },
    );
  }
}

void showPlayerSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const PlayerSheet(),
  );
}

class PlayerSheet extends StatelessWidget {
  const PlayerSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioController>();
    final item = audio.current;
    if (item == null) return const SizedBox(height: 120);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.a(Colors.white, .25),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 26),
            StarBadge(
              icon: item.live ? Icons.sensors_rounded : Icons.menu_book_rounded,
              size: 168,
            ),
            const SizedBox(height: 24),
            Text(item.title,
                textAlign: TextAlign.center, style: AppText.display(32)),
            const SizedBox(height: 2),
            Text(item.subtitle,
                textAlign: TextAlign.center,
                style: AppText.ui(15, color: AppColors.muted)),
            const SizedBox(height: 18),
            if (item.live)
              const _LivePill()
            else
              _SeekBar(player: audio.player),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!item.live)
                  IconButton(
                    iconSize: 40,
                    color: AppColors.goldSoft,
                    onPressed: audio.previous,
                    icon: const Icon(Icons.skip_previous_rounded),
                  ),
                const SizedBox(width: 8),
                _PlayButton(audio: audio, size: 72),
                const SizedBox(width: 8),
                if (!item.live)
                  IconButton(
                    iconSize: 40,
                    color: AppColors.goldSoft,
                    onPressed: audio.hasNext ? audio.next : null,
                    icon: const Icon(Icons.skip_next_rounded),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (!item.live)
                  PopupMenuButton<double>(
                    tooltip: 'السرعة',
                    initialValue: audio.speed,
                    onSelected: audio.setSpeed,
                    itemBuilder: (_) => [
                      for (final s in const [0.75, 1.0, 1.25, 1.5, 2.0])
                        PopupMenuItem<double>(
                          value: s,
                          child: Text('×${arabicDigits(s)}'),
                        ),
                    ],
                    child: _OptionChip(
                      icon: Icons.speed_rounded,
                      label: 'السرعة ×${arabicDigits(audio.speed)}',
                    ),
                  ),
                PopupMenuButton<int>(
                  tooltip: 'مؤقت النوم',
                  onSelected: (m) =>
                      audio.setSleepTimer(m == 0 ? null : Duration(minutes: m)),
                  itemBuilder: (_) => const [
                    PopupMenuItem<int>(value: 0, child: Text('إيقاف المؤقت')),
                    PopupMenuItem<int>(value: 15, child: Text('بعد ١٥ دقيقة')),
                    PopupMenuItem<int>(value: 30, child: Text('بعد ٣٠ دقيقة')),
                    PopupMenuItem<int>(value: 60, child: Text('بعد ساعة')),
                  ],
                  child: _OptionChip(
                    icon: Icons.bedtime_outlined,
                    label: audio.sleepAt == null ? 'مؤقت النوم' : 'المؤقت يعمل',
                    active: audio.sleepAt != null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({required this.icon, required this.label, this.active = false});
  final IconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: AppColors.a(AppColors.gold, active ? .18 : .06),
        border: Border.all(color: AppColors.a(AppColors.gold, active ? .7 : .3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.gold),
          const SizedBox(width: 8),
          Text(label, style: AppText.ui(13)),
        ],
      ),
    );
  }
}

class _LivePill extends StatelessWidget {
  const _LivePill();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.a(AppColors.live, .16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.live),
          ),
          const SizedBox(width: 8),
          Text('بث مباشر', style: AppText.ui(14, weight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _SeekBar extends StatefulWidget {
  const _SeekBar({required this.player});
  final AudioPlayer player;

  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  double? _drag;

  String _fmt(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return arabicDigits(h > 0 ? '$h:$m:$s' : '$m:$s');
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Duration?>(
      stream: widget.player.durationStream,
      builder: (context, durSnap) {
        final total = durSnap.data ?? Duration.zero;
        return StreamBuilder<Duration>(
          stream: widget.player.positionStream,
          builder: (context, posSnap) {
            final pos = posSnap.data ?? Duration.zero;
            final max = math.max(total.inMilliseconds, 1).toDouble();
            final value = _drag ?? math.min(pos.inMilliseconds.toDouble(), max);
            return Column(
              children: [
                Slider(
                  value: value,
                  max: max,
                  onChanged: (v) => setState(() => _drag = v),
                  onChangeEnd: (v) {
                    widget.player.seek(Duration(milliseconds: v.round()));
                    setState(() => _drag = null);
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(_fmt(Duration(milliseconds: value.round())),
                          style: AppText.ui(12, color: AppColors.muted)),
                      Text(_fmt(total), style: AppText.ui(12, color: AppColors.muted)),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
