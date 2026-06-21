// Trackr in-app notification toast — replaces all raw SnackBars.
// Usage: TrackrToast.success(context, 'Saved') / .error / .warning / .info / .flare
import 'package:flutter/material.dart';
import '../utils/premium_design_system.dart';
import 'trackr_icon.dart';

enum _ToastType { success, error, warning, info, flare }

class _ToastCfg {
  final Color color;
  final String icon;
  const _ToastCfg(this.color, this.icon);
}

// Not const — textSecondary is a mutable color that adapts to theme.
final _cfg = {
  _ToastType.success: const _ToastCfg(PremiumColors.success, 'check'),
  _ToastType.error:   const _ToastCfg(PremiumColors.ember,   'alert'),
  _ToastType.warning: const _ToastCfg(PremiumColors.primary, 'alert'),
  _ToastType.info:    _ToastCfg(PremiumColors.textSecondary, 'info'),
  _ToastType.flare:   const _ToastCfg(PremiumColors.lime,    'radar'),
};

class TrackrToast {
  TrackrToast._();

  static OverlayEntry? _current;

  static void _show(
    BuildContext context, {
    required _ToastType type,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    Duration duration = const Duration(seconds: 3),
  }) {
    _current?.remove();
    _current = null;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _Toast(
        type: type,
        title: title,
        subtitle: subtitle,
        onTap: onTap,
        onDismiss: () {
          try { entry.remove(); } catch (_) {}
          if (_current == entry) _current = null;
        },
      ),
    );
    _current = entry;

    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    overlay.insert(entry);

    Future.delayed(duration, () {
      if (entry.mounted) {
        try { entry.remove(); } catch (_) {}
        if (_current == entry) _current = null;
      }
    });
  }

  static void success(BuildContext context, String title, {String? subtitle}) =>
      _show(context, type: _ToastType.success, title: title, subtitle: subtitle);

  static void error(BuildContext context, String title, {String? subtitle}) =>
      _show(context, type: _ToastType.error, title: title, subtitle: subtitle,
          duration: const Duration(seconds: 4));

  static void warning(BuildContext context, String title, {String? subtitle}) =>
      _show(context, type: _ToastType.warning, title: title, subtitle: subtitle);

  static void info(BuildContext context, String title, {String? subtitle}) =>
      _show(context, type: _ToastType.info, title: title, subtitle: subtitle);

  static void flare(BuildContext context, String title,
      {String? subtitle, VoidCallback? onTap}) =>
      _show(context, type: _ToastType.flare, title: title, subtitle: subtitle,
          onTap: onTap, duration: const Duration(seconds: 5));
}

// ── widget ───────────────────────────────────────────────────────────────────

class _Toast extends StatefulWidget {
  final _ToastType type;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final VoidCallback onDismiss;
  const _Toast({
    required this.type,
    required this.title,
    this.subtitle,
    this.onTap,
    required this.onDismiss,
  });
  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: PremiumAnimations.normal,
  )..forward();

  late final Animation<double> _opacity =
      CurvedAnimation(parent: _c, curve: PremiumAnimations.ease);
  late final Animation<Offset> _slide = Tween(
    begin: const Offset(0, -0.8),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _c, curve: PremiumAnimations.ease));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _cfg[widget.type]!;
    final isFlare = widget.type == _ToastType.flare;

    return Positioned(
      top: MediaQuery.of(context).padding.top + 12,
      left: PremiumSpacing.lg,
      right: PremiumSpacing.lg,
      child: SlideTransition(
        position: _slide,
        child: FadeTransition(
          opacity: _opacity,
          child: Material(
            color: Colors.transparent,
            child: GestureDetector(
              onTap: widget.onTap ?? widget.onDismiss,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: PremiumSpacing.md, vertical: 14),
                decoration: BoxDecoration(
                  color: isFlare ? PremiumColors.card : PremiumColors.card,
                  borderRadius: BorderRadius.circular(PremiumRadius.md),
                  border: Border.all(color: c.color.withValues(alpha: 0.28)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: c.color.withValues(alpha: isFlare ? 0.20 : 0.10),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // icon badge
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: c.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                          child:
                              TrackrIcon(c.icon, size: 18, color: c.color)),
                    ),
                    const SizedBox(width: 10),
                    // text
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(widget.title,
                              style: PremiumTextStyles.labelLarge),
                          if (widget.subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(widget.subtitle!,
                                style: PremiumTextStyles.bodySmall
                                    .copyWith(color: PremiumColors.textSecondary)),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // dismiss
                    GestureDetector(
                      onTap: widget.onDismiss,
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: TrackrIcon('x', size: 15,
                            color: PremiumColors.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
