// /app — the 5-tab shell.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../utils/premium_design_system.dart';
import '../widgets/trackr_icon.dart';
import 'fleet_screen.dart';
import 'map_screen.dart';
import 'network_screens.dart';
import 'stats_screen.dart';
import 'profile_screen.dart';

class AppShell extends StatefulWidget {
  final int initialTab;
  const AppShell({super.key, this.initialTab = 0});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _index = widget.initialTab;

  static const _tabs = [
    ('fleet',  'Fleet',   false),
    ('map',    'Map',     false),
    ('radar',  'Network', true),
    ('stats',  'Stats',   false),
    ('user',   'Me',      false),
  ];

  void _select(int i) {
    if (i == _index) return;
    PremiumHaptics.selection();
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    // Subscribe to ThemeProvider so this widget rebuilds on theme change.
    // Using Theme.of(context).brightness here is correct — we ARE below the
    // AnimatedTheme widget that MaterialApp sets up.
    final tp = context.watch<ThemeProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    PremiumColors.apply(isDark);

    // Using tp.appThemeMode as the IndexedStack key forces all tab-screen
    // elements to be destroyed and re-created on theme switch, so they build
    // fresh with the updated PremiumColors values.
    final pages = [
      const FleetScreen(),
      const MapScreen(),
      const NetworkHubScreen(),
      const StatsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: PremiumColors.background,
      extendBody: true,
      body: IndexedStack(
        key: ValueKey(tp.appThemeMode),
        index: _index,
        children: pages,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 68,
          margin: const EdgeInsets.fromLTRB(PremiumSpacing.lg, 0, PremiumSpacing.lg, PremiumSpacing.md),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.black.withValues(alpha: 0.82)
                : PremiumColors.card,
            borderRadius: BorderRadius.circular(PremiumRadius.xl),
            border: Border.all(color: PremiumColors.lineSoft),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.40 : 0.10),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_tabs.length, (i) {
              final (icon, label, center) = _tabs[i];
              final selected = _index == i;
              if (center) {
                return _CenterTab(icon: icon, label: label, selected: selected, onTap: () => _select(i));
              }
              return _Tab(icon: icon, label: label, selected: selected, onTap: () => _select(i));
            }),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String icon, label;
  final bool selected;
  final VoidCallback onTap;
  const _Tab({required this.icon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = selected ? PremiumColors.primary : PremiumColors.textMuted;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(PremiumRadius.md),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TrackrIcon(icon, size: 23, color: color),
            const SizedBox(height: 4),
            Text(label, style: PremiumTextStyles.labelSmall.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

class _CenterTab extends StatelessWidget {
  final String icon, label;
  final bool selected;
  final VoidCallback onTap;
  const _CenterTab({required this.icon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(PremiumRadius.md),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: PremiumColors.markGradient,
                boxShadow: [
                  BoxShadow(
                    color: PremiumColors.primary.withValues(alpha: 0.45),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Center(child: TrackrIcon(icon, size: 22, color: PremiumColors.limeInk)),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: PremiumTextStyles.labelSmall.copyWith(
                color: selected ? PremiumColors.primary : PremiumColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
