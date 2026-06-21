// /splash — calm radar entry. Auto-advances if already signed in.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/premium_design_system.dart';
import '../widgets/trackr_mark.dart';
import '../widgets/trackr_buttons.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ripple =
      AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();

  @override
  void initState() {
    super.initState();
    // Give the ripple a brief moment to render before routing.
    Future.delayed(const Duration(milliseconds: 600), _checkAuth);
  }

  Future<void> _checkAuth() async {
    if (!mounted) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && mounted) {
      context.go('/app');
    }
  }

  @override
  void dispose() {
    _ripple.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          RippleRings(controller: _ripple),
                          const TrackrMark(size: 108, glow: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: PremiumSpacing.xxxl),
                    const TrackrWordmark(size: 26),
                    const SizedBox(height: PremiumSpacing.md),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        'The community that watches over every vehicle.',
                        textAlign: TextAlign.center,
                        style: PremiumTextStyles.bodyMedium.copyWith(color: PremiumColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(PremiumSpacing.xl),
              child: Column(
                children: [
                  PrimaryButton('Get started', onTap: () => context.go('/pitch')),
                  const SizedBox(height: PremiumSpacing.md),
                  GhostButton('I already have an account', onTap: () => context.go('/auth')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
