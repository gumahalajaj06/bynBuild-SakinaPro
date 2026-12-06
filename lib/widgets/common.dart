import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/arabic.dart';
import '../core/theme.dart';
import '../services/app_state.dart';

Path _squarePath(Offset c, double r, double rot) {
  final p = Path();
  for (var i = 0; i < 4; i++) {
    final a = rot + i * math.pi / 2;
    final pt = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
    if (i == 0) {
      p.moveTo(pt.dx, pt.dy);
    } else {
      p.lineTo(pt.dx, pt.dy);
    }
  }
  p.close();
  return p;
}

/// Midnight gradient with a faint eight-point-star lattice.
class GeoBackground extends StatelessWidget {
  const GeoBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0E1A3D), AppColors.midnight],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(child: CustomPaint(painter: _PatternPainter())),
          child,
        ],
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  const _PatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 76.0;
    final paint = Paint()
      ..color = AppColors.a(AppColors.gold, .05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const r = cell * .30;
    var row = 0;
    for (double y = 0; y < size.height + cell; y += cell) {
      final dx = row.isOdd ? cell / 2 : 0.0;
      for (double x = -cell; x < size.width + cell; x += cell) {
        final c = Offset(x + dx, y);
        canvas.drawPath(_squarePath(c, r, math.pi / 4), paint);
        canvas.drawPath(_squarePath(c, r, 0), paint);
      }
      row++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.borderColor,
    this.tint,
    this.blur = 16,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? borderColor;
  final Color? tint;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: r,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: tint ?? AppColors.a(Colors.white, .06),
            borderRadius: r,
            border: Border.all(color: borderColor ?? AppColors.a(Colors.white, .12)),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Eight-point star (two overlapped squares) holding a number or an icon.
class StarBadge extends StatelessWidget {
  const StarBadge({
    super.key,
    this.label,
    this.icon,
    this.size = 44,
    this.color = AppColors.gold,
    this.filled = true,
  });

  final String? label;
  final IconData? icon;
  final double size;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _StarPainter(color: color, filled: filled),
        child: Center(
          child: icon != null
              ? Icon(icon, size: size * .42, color: color)
              : Text(
                  label ?? '',
                  style: AppText.ui(size * .30, color: color, weight: FontWeight.w700),
                ),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter({required this.color, required this.filled});
  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 1.2;
    final a = _squarePath(c, r, math.pi / 4);
    final b = _squarePath(c, r, 0);
    if (filled) {
      final fill = Paint()..color = AppColors.a(color, .14);
      canvas.drawPath(a, fill);
      canvas.drawPath(b, fill);
    }
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(a, line);
    canvas.drawPath(b, line);
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.color != color || old.filled != filled;
}

/// Verse-end marker used inside the running Quran text.
class AyahMarker extends StatelessWidget {
  const AyahMarker({super.key, required this.number, required this.size, this.marked = false});
  final int number;
  final double size;
  final bool marked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.a(AppColors.gold, marked ? .38 : .12),
        border: Border.all(color: AppColors.gold, width: 1.2),
      ),
      child: Text(
        arabicDigits(number),
        style: AppText.ui(size * .42, color: AppColors.goldSoft, weight: FontWeight.w700, height: 1),
      ),
    );
  }
}

class ReciterAvatar extends StatelessWidget {
  const ReciterAvatar({super.key, required this.letter, this.size = 50});
  final String letter;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.goldSoft, AppColors.gold],
        ),
      ),
      child: Text(letter, style: AppText.display(size * .5, color: AppColors.ink)),
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 44, color: AppColors.muted),
            const SizedBox(height: 14),
            Text(message, textAlign: TextAlign.center, style: AppText.ui(15, color: AppColors.muted, height: 1.6)),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}

class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.hint, required this.onChanged});
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: c),
        );
    return TextField(
      onChanged: onChanged,
      style: AppText.ui(15),
      cursorColor: AppColors.gold,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppText.ui(15, color: AppColors.muted),
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted),
        filled: true,
        fillColor: AppColors.a(Colors.white, .06),
        contentPadding: const EdgeInsets.symmetric(vertical: 0),
        border: border(AppColors.a(Colors.white, .10)),
        enabledBorder: border(AppColors.a(Colors.white, .10)),
        focusedBorder: border(AppColors.a(AppColors.gold, .65)),
      ),
    );
  }
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, this.subtitle, this.trailing});
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.display(32)),
                if (subtitle != null)
                  Text(subtitle!, style: AppText.ui(13, color: AppColors.muted)),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.onTitleTap,
    this.showBack = true,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final VoidCallback? onTitleTap;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
      child: Row(
        children: [
          if (showBack) const BackButton() else const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTitleTap,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.display(24)),
                  if (subtitle != null)
                    Text(subtitle!, style: AppText.ui(12, color: AppColors.muted)),
                ],
              ),
            ),
          ),
          if (actions.isEmpty) const SizedBox(width: 48) else ...actions,
        ],
      ),
    );
  }
}

class RoundIconButton extends StatelessWidget {
  const RoundIconButton({super.key, required this.icon, required this.onTap, this.tooltip});
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.a(Colors.white, .06),
            border: Border.all(color: AppColors.a(AppColors.gold, .35)),
          ),
          child: Icon(icon, size: 21, color: AppColors.gold),
        ),
      ),
    );
  }
}

void showReaderSettings(BuildContext context) {
  showModalBottomSheet<void>(context: context, builder: (_) => const _ReaderSettings());
}

class _ReaderSettings extends StatelessWidget {
  const _ReaderSettings();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('حجم الخط', style: AppText.ui(16, weight: FontWeight.w700)),
            Slider(
              min: 22,
              max: 48,
              divisions: 13,
              value: state.fontSize,
              onChanged: state.setFontSize,
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.a(Colors.white, .05),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَـٰلَمِينَ',
                textAlign: TextAlign.center,
                style: AppText.quran(state.fontSize),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
