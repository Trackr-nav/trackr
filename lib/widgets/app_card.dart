import 'package:flutter/material.dart';
import '../utils/constants.dart';

enum AppCardType { elevated, outlined, filled }

class AppCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final AppCardType type;
  final Color? backgroundColor;
  final double? elevation;
  final Border? border;
  final BorderRadius? borderRadius;

  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin,
    this.type = AppCardType.elevated,
    this.backgroundColor,
    this.elevation,
    this.border,
    this.borderRadius,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppAnimations.fast,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _elevationAnimation = Tween<double>(
      begin: _getDefaultElevation(),
      end: _getDefaultElevation() * 1.5,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  double _getDefaultElevation() {
    switch (widget.type) {
      case AppCardType.elevated:
        return widget.elevation ?? AppElevation.sm;
      case AppCardType.outlined:
      case AppCardType.filled:
        return widget.elevation ?? AppElevation.none;
    }
  }

  Color _getBackgroundColor() {
    if (widget.backgroundColor != null) return widget.backgroundColor!;
    
    switch (widget.type) {
      case AppCardType.elevated:
        return AppColors.glassCard;
      case AppCardType.outlined:
        return AppColors.surface;
      case AppCardType.filled:
        return AppColors.surfaceVariant;
    }
  }

  Border? _getBorder() {
    if (widget.border != null) return widget.border;
    
    switch (widget.type) {
      case AppCardType.elevated:
      case AppCardType.filled:
        return null;
      case AppCardType.outlined:
        return Border.all(
          color: AppColors.divider,
          width: 1,
        );
    }
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onTap != null) {
      setState(() => _isPressed = true);
      _animationController.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    _resetPress();
  }

  void _handleTapCancel() {
    _resetPress();
  }

  void _resetPress() {
    if (_isPressed) {
      setState(() => _isPressed = false);
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget card = AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.onTap != null ? _scaleAnimation.value : 1.0,
          child: Container(
            margin: widget.margin ?? const EdgeInsets.all(AppSpacing.sm),
            decoration: widget.type == AppCardType.elevated
                ? GlassEffect.glassMorphism(
                    borderRadius: (widget.borderRadius ?? BorderRadius.circular(AppRadius.lg)).topLeft.x,
                  )
                : BoxDecoration(
                    color: _getBackgroundColor(),
                    borderRadius: widget.borderRadius ?? 
                        BorderRadius.circular(AppRadius.lg),
                    border: _getBorder(),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.glassShadow,
                        blurRadius: widget.onTap != null 
                            ? _elevationAnimation.value * 2
                            : _getDefaultElevation() * 2,
                        offset: Offset(
                          0,
                          widget.onTap != null 
                              ? _elevationAnimation.value / 2
                              : _getDefaultElevation() / 2,
                        ),
                      ),
                    ],
                  ),
            child: ClipRRect(
              borderRadius: widget.borderRadius ?? 
                  BorderRadius.circular(AppRadius.lg),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onTap,
                  borderRadius: widget.borderRadius ?? 
                      BorderRadius.circular(AppRadius.lg),
                  splashColor: AppColors.primary.withValues(alpha: 0.1),
                  highlightColor: AppColors.primary.withValues(alpha: 0.05),
                  child: Padding(
                    padding: widget.padding ?? 
                        const EdgeInsets.all(AppSpacing.md),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    if (widget.onTap != null) {
      return GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        child: card,
      );
    }

    return card;
  }
}