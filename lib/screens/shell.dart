import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../services/audio_controller.dart';
import '../widgets/player.dart';
import 'home_screen.dart';
import 'mushaf_screen.dart';
import 'radio_screen.dart';
import 'reciters_screen.dart';
import 'surah_list_screen.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;
  final Set<int> _visited = {0};
  late final AudioController _audio;

  @override
  void initState() {
    super.initState();
    _audio = context.read<AudioController>();
    _audio.addListener(_onAudio);
  }

  void _onAudio() {
    final msg = _audio.takeError();
    if (msg != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 150),
      ));
    }
  }

  @override
  void dispose() {
    _audio.removeListener(_onAudio);
    super.dispose();
  }

  void _go(int i) => setState(() {
        _tab = i;
        _visited.add(i);
      });

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(onNavigate: _go),
      const SurahListScreen(),
      const MushafScreen(),
      const RecitersScreen(),
      const RadioScreen(),
    ];
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(0);
      },
      child: Scaffold(
        extendBody: true,
        body: Stack(
          children: [
            Positioned.fill(
              child: IndexedStack(
                index: _tab,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    _visited.contains(i) ? pages[i] : const SizedBox.shrink(),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const MiniPlayer(),
                  _NavBar(index: _tab, onTap: _go),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.label);
  final IconData icon;
  final String label;
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.index, required this.onTap});
  final int index;
  final ValueChanged<int> onTap;

  static const _items = [
    _NavItem(Icons.home_rounded, 'الرئيسية'),
    _NavItem(Icons.menu_book_rounded, 'السور'),
    _NavItem(Icons.auto_stories_rounded, 'المصحف'),
    _NavItem(Icons.headphones_rounded, 'الاستماع'),
    _NavItem(Icons.sensors_rounded, 'الإذاعة'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 10 + bottom),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.a(AppColors.navy, .78),
              borderRadius: BorderRadius.circular(34),
              border: Border.all(color: AppColors.a(AppColors.gold, .28)),
            ),
            child: Row(
              children: [
                for (var i = 0; i < _items.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onTap(i),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == index ? AppColors.gold : Colors.transparent,
                            ),
                            child: Icon(
                              _items[i].icon,
                              size: 23,
                              color: i == index ? AppColors.ink : AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _items[i].label,
                            style: AppText.ui(
                              10.5,
                              color: i == index ? AppColors.gold : AppColors.muted,
                              weight: i == index ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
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
