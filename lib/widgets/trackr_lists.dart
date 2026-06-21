// Shared building blocks for list-heavy screens.
import 'package:flutter/material.dart';
import '../utils/premium_design_system.dart';
import 'trackr_icon.dart';
import 'trackr_buttons.dart';

/// Uppercase group label above a list section.
class GroupLabel extends StatelessWidget {
  final String text;
  const GroupLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
        child: Text(text.toUpperCase(),
            style: PremiumTextStyles.labelSmall
                .copyWith(color: PremiumColors.textMuted, letterSpacing: 2)),
      );
}

/// Rounded card wrapping a vertical list of rows with hairline dividers.
class ListGroup extends StatelessWidget {
  final List<Widget> children;
  const ListGroup({super.key, required this.children});
  @override
  Widget build(BuildContext context) {
    final kids = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      kids.add(children[i]);
      if (i != children.length - 1) {
        kids.add(Divider(
            height: 1,
            thickness: 1,
            color: Colors.white.withValues(alpha: 0.06),
            indent: 52));
      }
    }
    return Container(
      decoration: PremiumEffects.card(radius: PremiumRadius.md),
      clipBehavior: Clip.antiAlias,
      child: Column(children: kids),
    );
  }
}

/// Tappable settings row: icon, title, optional subtitle, optional value/chevron.
class SettingRow extends StatelessWidget {
  final String icon;
  final String title;
  final String? sub;
  final String? value;
  final bool chevron;
  final bool danger;
  final Color? tone;
  final VoidCallback? onTap;
  const SettingRow({
    super.key,
    required this.icon,
    required this.title,
    this.sub,
    this.value,
    this.chevron = true,
    this.danger = false,
    this.tone,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c =
        danger ? PremiumColors.ember : (tone ?? PremiumColors.textPrimary);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: PremiumSpacing.md, vertical: 13),
        child: Row(
          children: [
            SizedBox(
                width: 28,
                child: TrackrIcon(icon,
                    size: 20,
                    color: danger
                        ? PremiumColors.ember
                        : PremiumColors.textSecondary)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: PremiumTextStyles.labelLarge.copyWith(color: c)),
                  if (sub != null) ...[
                    const SizedBox(height: 2),
                    Text(sub!,
                        style: PremiumTextStyles.bodySmall
                            .copyWith(color: PremiumColors.textMuted)),
                  ],
                ],
              ),
            ),
            if (value != null)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(value!,
                    style: PremiumTextStyles.bodySmall
                        .copyWith(color: PremiumColors.textSecondary)),
              ),
            if (chevron && onTap != null)
              TrackrIcon('chevR', size: 18, color: PremiumColors.textMuted),
          ],
        ),
      ),
    );
  }
}

/// Settings row with trailing toggle.
class SettingSwitch extends StatefulWidget {
  final String icon;
  final String title;
  final String? sub;
  final bool initial;
  final ValueChanged<bool>? onChanged;
  const SettingSwitch({
    super.key,
    required this.icon,
    required this.title,
    this.sub,
    this.initial = false,
    this.onChanged,
  });
  @override
  State<SettingSwitch> createState() => _SettingSwitchState();
}

class _SettingSwitchState extends State<SettingSwitch> {
  late bool _on = widget.initial;

  @override
  void didUpdateWidget(covariant SettingSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initial != widget.initial) {
      _on = widget.initial;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        PremiumHaptics.selection();
        setState(() => _on = !_on);
        widget.onChanged?.call(_on);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: PremiumSpacing.md, vertical: 13),
        child: Row(
          children: [
            SizedBox(
                width: 28,
                child: TrackrIcon(widget.icon,
                    size: 20, color: PremiumColors.textSecondary)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.title, style: PremiumTextStyles.labelLarge),
                  if (widget.sub != null) ...[
                    const SizedBox(height: 2),
                    Text(widget.sub!,
                        style: PremiumTextStyles.bodySmall
                            .copyWith(color: PremiumColors.textMuted)),
                  ],
                ],
              ),
            ),
            TrackrToggle(value: _on),
          ],
        ),
      ),
    );
  }
}

/// Small on/off toggle visual.
class TrackrToggle extends StatelessWidget {
  final bool value;
  const TrackrToggle({super.key, required this.value});
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: PremiumAnimations.fast,
      width: 44,
      height: 26,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: value
            ? PremiumColors.primary
            : Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(PremiumRadius.pill),
      ),
      child: AnimatedAlign(
        duration: PremiumAnimations.fast,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle)),
      ),
    );
  }
}

/// Segmented control — equal-width options.
class SegControl extends StatefulWidget {
  final List<String> options;
  final int initial;
  final ValueChanged<int>? onChanged;
  const SegControl(
      {super.key, required this.options, this.initial = 0, this.onChanged});
  @override
  State<SegControl> createState() => _SegControlState();
}

class _SegControlState extends State<SegControl> {
  late int _i = widget.initial;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: PremiumColors.card,
        borderRadius: BorderRadius.circular(PremiumRadius.md),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(
        children: List.generate(widget.options.length, (i) {
          final on = _i == i;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                PremiumHaptics.selection();
                setState(() => _i = i);
                widget.onChanged?.call(i);
              },
              child: AnimatedContainer(
                duration: PremiumAnimations.fast,
                padding: const EdgeInsets.symmetric(vertical: 9),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? PremiumColors.cardElevated : Colors.transparent,
                  borderRadius: BorderRadius.circular(PremiumRadius.sm),
                ),
                child: Text(widget.options[i],
                    style: PremiumTextStyles.labelMedium.copyWith(
                        color: on
                            ? PremiumColors.textPrimary
                            : PremiumColors.textMuted)),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Inline labelled note. tone: 'default' | 'safe' | 'warn'.
class NoteBox extends StatelessWidget {
  final String icon;
  final String text;
  final String tone;
  const NoteBox(
      {super.key,
      this.icon = 'shield',
      required this.text,
      this.tone = 'default'});
  @override
  Widget build(BuildContext context) {
    Color c;
    switch (tone) {
      case 'safe':
        c = PremiumColors.success;
        break;
      case 'warn':
        c = PremiumColors.ember;
        break;
      default:
        c = PremiumColors.textMuted;
    }
    return Container(
      padding: const EdgeInsets.all(PremiumSpacing.md),
      decoration: BoxDecoration(
        color: tone == 'default'
            ? Colors.white.withValues(alpha: 0.04)
            : c.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(PremiumRadius.md),
        border: Border.all(
            color: tone == 'default'
                ? Colors.white.withValues(alpha: 0.07)
                : c.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrackrIcon(icon,
              size: 16, color: tone == 'default' ? PremiumColors.textMuted : c),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: PremiumTextStyles.bodySmall
                    .copyWith(color: PremiumColors.textSecondary, height: 1.5)),
          ),
        ],
      ),
    );
  }
}

/// Labelled text field with a leading icon.
class TrackrField extends StatelessWidget {
  final String icon;
  final String? value;
  final String? hint;
  final bool obscure;
  const TrackrField(
      {super.key,
      required this.icon,
      this.value,
      this.hint,
      this.obscure = false});
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: PremiumColors.card,
        borderRadius: BorderRadius.circular(PremiumRadius.md),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      child: Row(
        children: [
          TrackrIcon(icon, size: 18, color: PremiumColors.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller:
                  value != null ? TextEditingController(text: value) : null,
              obscureText: obscure,
              style: PremiumTextStyles.bodyMedium,
              cursorColor: PremiumColors.primary,
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: PremiumTextStyles.bodyMedium
                    .copyWith(color: PremiumColors.textMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Field label.
class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 14),
        child: Text(text,
            style: PremiumTextStyles.labelMedium
                .copyWith(color: PremiumColors.textSecondary)),
      );
}

/// Three equal stat tiles in a row.
class StatTriple extends StatelessWidget {
  final List<(String, String, Color?)> tiles;
  const StatTriple(this.tiles, {super.key});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final t in tiles)
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: PremiumSpacing.md),
              decoration: PremiumEffects.card(radius: PremiumRadius.md),
              child: Column(
                children: [
                  Text(t.$1,
                      style: PremiumTextStyles.displaySmall
                          .copyWith(fontSize: 24, color: t.$3)),
                  const SizedBox(height: 3),
                  Text(t.$2,
                      style: PremiumTextStyles.labelSmall
                          .copyWith(color: PremiumColors.textMuted)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Labelled range slider.
class LabeledSlider extends StatefulWidget {
  final double min, max, initial, step;
  final String Function(double) label;
  final ValueChanged<double>? onChanged;
  const LabeledSlider({
    super.key,
    required this.min,
    required this.max,
    required this.initial,
    this.step = 1,
    required this.label,
    this.onChanged,
  });
  @override
  State<LabeledSlider> createState() => _LabeledSliderState();
}

class _LabeledSliderState extends State<LabeledSlider> {
  late double _v = widget.initial;

  @override
  void didUpdateWidget(covariant LabeledSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initial != widget.initial) {
      _v = widget.initial;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label(_v),
            style: PremiumTextStyles.displaySmall.copyWith(fontSize: 22)),
        Slider(
          min: widget.min,
          max: widget.max,
          divisions: ((widget.max - widget.min) / widget.step).round(),
          value: _v,
          onChanged: (x) {
            setState(() => _v = x);
            widget.onChanged?.call(x);
          },
          activeColor: PremiumColors.primary,
          inactiveColor: Colors.white.withValues(alpha: 0.12),
        ),
      ],
    );
  }
}

/// Confirmation screen scaffold (reset done, sighting sent, recovered).
class ConfirmScaffold extends StatelessWidget {
  final String badgeIcon;
  final Color badgeColor;
  final String? eyebrow;
  final String title;
  final String message;
  final Widget? extra;
  final List<Widget> actions;
  const ConfirmScaffold({
    super.key,
    required this.badgeIcon,
    this.badgeColor = PremiumColors.success,
    this.eyebrow,
    required this.title,
    required this.message,
    this.extra,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(PremiumSpacing.xl),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: badgeColor.withValues(alpha: 0.14),
                          border: Border.all(
                              color: badgeColor.withValues(alpha: 0.4),
                              width: 2),
                        ),
                        child: Center(
                            child: TrackrIcon(badgeIcon,
                                size: 44, color: badgeColor)),
                      ),
                      const SizedBox(height: PremiumSpacing.xl),
                      if (eyebrow != null) ...[
                        Text(eyebrow!.toUpperCase(),
                            style: PremiumTextStyles.labelSmall.copyWith(
                                color: badgeColor, letterSpacing: 2.4)),
                        const SizedBox(height: 8),
                      ],
                      Text(title,
                          textAlign: TextAlign.center,
                          style: PremiumTextStyles.displaySmall),
                      const SizedBox(height: PremiumSpacing.md),
                      Text(message,
                          textAlign: TextAlign.center,
                          style: PremiumTextStyles.bodyMedium
                              .copyWith(color: PremiumColors.textSecondary)),
                      if (extra != null) ...[
                        const SizedBox(height: PremiumSpacing.xl),
                        extra!
                      ],
                    ],
                  ),
                ),
              ),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}

/// Primary + ghost footer pair, common to confirm screens.
class FooterButtons extends StatelessWidget {
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? ghostLabel;
  final VoidCallback? onGhost;
  const FooterButtons(
      {super.key,
      required this.primaryLabel,
      required this.onPrimary,
      this.ghostLabel,
      this.onGhost});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PrimaryButton(primaryLabel, onTap: onPrimary),
        if (ghostLabel != null) ...[
          const SizedBox(height: 10),
          GhostButton(ghostLabel!, onTap: onGhost),
        ],
      ],
    );
  }
}
