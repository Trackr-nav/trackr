// /auth — sign in with Firebase Auth.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/premium_design_system.dart';
import '../widgets/trackr_mark.dart';
import '../widgets/trackr_icon.dart';
import '../widgets/trackr_buttons.dart';
import '../widgets/trackr_chrome.dart';
import '../widgets/trackr_toast.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final email = _email.text.trim();
    final pass = _password.text;
    if (email.isEmpty || pass.isEmpty) {
      TrackrToast.warning(context, 'Enter your email and password.');
      return;
    }
    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email, password: pass);
      if (mounted) context.go('/app');
    } on FirebaseAuthException catch (e) {
      if (mounted) TrackrToast.error(context, _authError(e.code));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _authError(String code) {
    switch (code) {
      case 'user-not-found':     return 'No account found with that email.';
      case 'wrong-password':     return 'Incorrect password. Try again.';
      case 'invalid-credential': return 'Incorrect email or password.';
      case 'too-many-requests':  return 'Too many attempts. Try again later.';
      case 'user-disabled':      return 'This account has been disabled.';
      default:                   return 'Sign-in failed. Check your details and try again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
              PremiumSpacing.xl, PremiumSpacing.md, PremiumSpacing.xl, PremiumSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: GlassIconButton('arrowL', onTap: () => context.go('/pitch')),
              ),
              const SizedBox(height: PremiumSpacing.xl),
              const Row(children: [
                TrackrMark(size: 46),
                SizedBox(width: PremiumSpacing.md),
                TrackrWordmark(size: 18),
              ]),
              const SizedBox(height: PremiumSpacing.lg),
              Text('Join the network', style: PremiumTextStyles.displaySmall),
              const SizedBox(height: PremiumSpacing.sm),
              Text(
                'Free forever. Premium adds live tracking & analytics.',
                style: PremiumTextStyles.bodyMedium
                    .copyWith(color: PremiumColors.textSecondary),
              ),
              const SizedBox(height: PremiumSpacing.xl),
              _label('Email'),
              _Field(
                icon: 'mail',
                controller: _email,
                hint: 'you@email.com',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: PremiumSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _label('Password', bottom: 0),
                  GestureDetector(
                    onTap: () => context.push('/forgot'),
                    child: Text('Forgot?',
                        style: PremiumTextStyles.labelSmall
                            .copyWith(color: PremiumColors.primary)),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              _Field(
                icon: 'lock',
                controller: _password,
                obscure: _obscure,
                onSubmit: _signIn,
                trailing: GestureDetector(
                  onTap: () => setState(() => _obscure = !_obscure),
                  child: TrackrIcon('eye', size: 18, color: PremiumColors.textMuted),
                ),
              ),
              const SizedBox(height: PremiumSpacing.xl),
              PrimaryButton(
                _loading ? 'Signing in…' : 'Continue',
                onTap: _loading ? null : _signIn,
              ),
              const _OrDivider(),
              GhostButton('Continue with Passkey', icon: 'key',
                  onTap: () => TrackrToast.info(context, 'Passkey sign-in coming soon.')),
              const SizedBox(height: PremiumSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('New to Trackr? ',
                      style: PremiumTextStyles.bodySmall
                          .copyWith(color: PremiumColors.textSecondary)),
                  GestureDetector(
                    onTap: () => context.push('/register'),
                    child: Text('Create an account',
                        style: PremiumTextStyles.bodySmall.copyWith(
                            color: PremiumColors.primary,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String t, {double bottom = 8}) => Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: Text(t,
            style: PremiumTextStyles.labelMedium
                .copyWith(color: PremiumColors.textSecondary)),
      );
}

class _Field extends StatelessWidget {
  final String icon;
  final TextEditingController controller;
  final String? hint;
  final bool obscure;
  final Widget? trailing;
  final TextInputType keyboardType;
  final VoidCallback? onSubmit;
  const _Field({
    required this.icon,
    required this.controller,
    this.hint,
    this.obscure = false,
    this.trailing,
    this.keyboardType = TextInputType.text,
    this.onSubmit,
  });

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
      child: Row(children: [
        TrackrIcon(icon, size: 18, color: PremiumColors.textMuted),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboardType,
            style: PremiumTextStyles.bodyMedium,
            cursorColor: PremiumColors.primary,
            onSubmitted: onSubmit != null ? (_) => onSubmit!() : null,
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: hint,
              hintStyle:
                  PremiumTextStyles.bodyMedium.copyWith(color: PremiumColors.textMuted),
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();
  @override
  Widget build(BuildContext context) {
    final line = Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.08)));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: PremiumSpacing.lg),
      child: Row(children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('or',
              style: PremiumTextStyles.labelSmall.copyWith(color: PremiumColors.textMuted)),
        ),
        line,
      ]),
    );
  }
}
