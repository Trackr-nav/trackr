import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/constants.dart';
import '../services/user_service.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';

class PremiumGate extends StatefulWidget {
  final String featureName;
  final String featureTitle;
  final String featureDescription;
  final IconData featureIcon;
  final Widget child;
  final VoidCallback? onPremiumRequired;

  const PremiumGate({
    super.key,
    required this.featureName,
    required this.featureTitle,
    required this.featureDescription,
    required this.featureIcon,
    required this.child,
    this.onPremiumRequired,
  });

  @override
  State<PremiumGate> createState() => _PremiumGateState();
}

class _PremiumGateState extends State<PremiumGate> {
  final UserService _userService = UserService();
  bool _isLoading = true;
  bool _hasAccess = false;
  SubscriptionPlan _currentPlan = SubscriptionPlan.free;

  @override
  void initState() {
    super.initState();
    _checkAccess();
  }

  Future<void> _checkAccess() async {
    try {
      final hasAccess = await _userService.canAccessPremiumFeature(widget.featureName);
      final plan = await _userService.getUserSubscriptionPlan();
      
      setState(() {
        _hasAccess = hasAccess;
        _currentPlan = plan;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _hasAccess = false;
        _isLoading = false;
      });
    }
  }

  void _showPremiumDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _PremiumDialog(
        featureName: widget.featureName,
        featureTitle: widget.featureTitle,
        featureDescription: widget.featureDescription,
        featureIcon: widget.featureIcon,
        currentPlan: _currentPlan,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_hasAccess) {
      return widget.child;
    }

    // Show premium required overlay
    return Stack(
      children: [
        // Blurred/disabled content
        Opacity(
          opacity: 0.3,
          child: AbsorbPointer(
            child: widget.child,
          ),
        ),
        
        // Premium overlay
        Container(
          color: Colors.black.withValues(alpha: 0.5),
          child: Center(
            child: AppCard(
              margin: const EdgeInsets.all(AppSpacing.lg),
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.star,
                      size: 40,
                      color: AppColors.warning,
                    ),
                  ),
                  
                  const SizedBox(height: AppSpacing.lg),
                  
                  Text(
                    'Premium Feature',
                    style: AppTextStyles.h4.copyWith(
                      color: AppColors.warning,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: AppSpacing.sm),
                  
                  Text(
                    'Upgrade to Premium to access ${widget.featureTitle}',
                    style: AppTextStyles.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: AppSpacing.xl),
                  
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          text: 'Learn More',
                          type: AppButtonType.outline,
                          onPressed: _showPremiumDialog,
                        ),
                      ),
                      
                      const SizedBox(width: AppSpacing.md),
                      
                      Expanded(
                        child: AppButton(
                          text: 'Upgrade Now',
                          onPressed: () {
                            widget.onPremiumRequired?.call();
                            context.push('/paywall');
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PremiumDialog extends StatelessWidget {
  final String featureName;
  final String featureTitle;
  final String featureDescription;
  final IconData featureIcon;
  final SubscriptionPlan currentPlan;

  const _PremiumDialog({
    required this.featureName,
    required this.featureTitle,
    required this.featureDescription,
    required this.featureIcon,
    required this.currentPlan,
  });

  @override
  Widget build(BuildContext context) {
    final limits = UserService().getFeatureLimits(currentPlan);
    final currentLimit = limits[featureName] ?? 0;
    
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Feature Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                featureIcon,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            
            const SizedBox(height: AppSpacing.lg),
            
            Text(
              featureTitle,
              style: AppTextStyles.h3,
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: AppSpacing.sm),
            
            Text(
              featureDescription,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: AppSpacing.lg),
            
            // Current Plan Info
            AppCard(
              type: AppCardType.filled,
              child: Column(
                children: [
                  Text(
                    'Current Plan: ${_getPlanName(currentPlan)}',
                    style: AppTextStyles.labelLarge,
                  ),
                  
                  const SizedBox(height: AppSpacing.sm),
                  
                  Text(
                    currentLimit == -1 
                        ? 'Unlimited $featureTitle'
                        : 'Monthly Limit: $currentLimit',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: AppSpacing.lg),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Cancel',
                    type: AppButtonType.outline,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                
                const SizedBox(width: AppSpacing.md),
                
                Expanded(
                  child: AppButton(
                    text: 'Upgrade',
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.push('/paywall');
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getPlanName(SubscriptionPlan plan) {
    switch (plan) {
      case SubscriptionPlan.free:
        return 'Free';
      case SubscriptionPlan.premium:
        return 'Premium';
      case SubscriptionPlan.enterprise:
        return 'Enterprise';
    }
  }
}