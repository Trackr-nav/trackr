// Auth recovery & registration flow:
// Register · Verify email · Forgot · Verify code · Reset · Reset done.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/premium_design_system.dart';
import '../widgets/trackr_mark.dart';
import '../widgets/trackr_icon.dart';
import '../widgets/trackr_buttons.dart';
import '../widgets/trackr_lists.dart';
import '../widgets/trackr_chrome.dart';
import '../widgets/trackr_toast.dart';

String _authError(String code) {
  switch (code) {
    case 'email-already-in-use': return 'An account already exists with that email.';
    case 'weak-password': return 'Password must be at least 6 characters.';
    case 'invalid-email': return 'Enter a valid email address.';
    case 'user-not-found': return 'No account found with that email.';
    case 'too-many-requests': return 'Too many attempts. Try again later.';
    default: return 'Something went wrong. Please try again.';
  }
}

class _AuthShell extends StatelessWidget {
  final VoidCallback onBack;
  final Widget header;
  final List<Widget> children;
  const _AuthShell({required this.onBack, required this.header, required this.children});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(PremiumSpacing.xl, PremiumSpacing.md, PremiumSpacing.xl, PremiumSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(alignment: Alignment.centerLeft, child: GlassIconButton('arrowL', onTap: onBack)),
              const SizedBox(height: PremiumSpacing.lg),
              header,
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  final int current;
  const _Steps(this.current);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PremiumSpacing.xl),
      child: Row(
        children: List.generate(3, (i) {
          return Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: i == 2 ? 0 : 7),
              decoration: BoxDecoration(
                color: i <= current ? PremiumColors.primary : Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  final String icon;
  const _IconBadge(this.icon);
  @override
  Widget build(BuildContext context) => Container(
        width: 56, height: 56,
        decoration: BoxDecoration(
          color: PremiumColors.primary.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(PremiumRadius.md),
        ),
        child: Center(child: TrackrIcon(icon, size: 26, color: PremiumColors.primary)),
      );
}

Widget _title(String t) => Padding(
      padding: const EdgeInsets.only(top: PremiumSpacing.lg),
      child: Text(t, style: PremiumTextStyles.displaySmall),
    );

Widget _body(String t) => Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(t, style: PremiumTextStyles.bodyMedium.copyWith(color: PremiumColors.textSecondary, height: 1.5)),
    );

class _OtpRow extends StatelessWidget {
  const _OtpRow();
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(6, (i) {
        return SizedBox(
          width: 48, height: 58,
          child: TextField(
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            maxLength: 1,
            style: PremiumTextStyles.displaySmall.copyWith(fontSize: 24),
            cursorColor: PremiumColors.primary,
            onChanged: (v) {
              if (v.isNotEmpty) FocusScope.of(context).nextFocus();
            },
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: PremiumColors.card,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(PremiumRadius.md),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(PremiumRadius.md),
                borderSide: const BorderSide(color: PremiumColors.primary),
              ),
            ),
          ),
        );
      }),
    );
  }
}

// ── REGISTER ────────────────────────────────────────────────────────────────
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final name = _name.text.trim();
    final email = _email.text.trim();
    final pass = _password.text;
    if (name.isEmpty || email.isEmpty || pass.isEmpty) {
      TrackrToast.warning(context, 'Fill in all required fields.');
      return;
    }
    if (pass.length < 6) {
      TrackrToast.warning(context, 'Password must be at least 6 characters.');
      return;
    }
    setState(() => _loading = true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: pass);
      await cred.user?.updateDisplayName(name);
      if (mounted) context.go('/verify-email');
    } on FirebaseAuthException catch (e) {
      if (mounted) TrackrToast.error(context, _authError(e.code));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _field(String icon, TextEditingController c, String hint, {bool obscure = false, TextInputType keyboardType = TextInputType.text}) {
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
              controller: c,
              obscureText: obscure,
              keyboardType: keyboardType,
              style: PremiumTextStyles.bodyMedium,
              cursorColor: PremiumColors.primary,
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: PremiumTextStyles.bodyMedium.copyWith(color: PremiumColors.textMuted),
              ),
            ),
          ),
          if (obscure || icon == 'lock')
            GestureDetector(
              onTap: () => setState(() => _obscure = !_obscure),
              child: TrackrIcon('eye', size: 18, color: PremiumColors.textMuted),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _AuthShell(
      onBack: () => context.go('/auth'),
      header: const Row(children: [TrackrMark(size: 46), SizedBox(width: 12), TrackrWordmark(size: 18)]),
      children: [
        _title('Create your account'),
        _body('Free to join the guardian network. Add a tracker any time to unlock live control.'),
        const FieldLabel('Full name'),
        _field('user', _name, 'Your name'),
        const FieldLabel('Email'),
        _field('mail', _email, 'you@email.com', keyboardType: TextInputType.emailAddress),
        const FieldLabel('Phone (optional)'),
        _field('phone', _phone, '+234 800 000 0000', keyboardType: TextInputType.phone),
        const FieldLabel('Password'),
        _field('lock', _password, 'At least 6 characters', obscure: _obscure),
        const SizedBox(height: PremiumSpacing.xl),
        PrimaryButton(_loading ? 'Creating account…' : 'Create account', onTap: _loading ? null : _register),
        const SizedBox(height: PremiumSpacing.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Already have an account? ',
                style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textSecondary)),
            GestureDetector(
              onTap: () => context.go('/auth'),
              child: Text('Sign in',
                  style: PremiumTextStyles.bodySmall.copyWith(
                      color: PremiumColors.primary, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ],
    );
  }
}

// ── VERIFY EMAIL ────────────────────────────────────────────────────────────
class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? 'your email';
    return _AuthShell(
      onBack: () => context.go('/register'),
      header: const _IconBadge('mail'),
      children: [
        _title('Verify your email'),
        _body('We sent a verification link to $email. Tap the link in your inbox, then continue.'),
        const SizedBox(height: PremiumSpacing.xl),
        PrimaryButton('I\'ve verified — continue', onTap: () async {
          await user?.reload();
          final refreshed = FirebaseAuth.instance.currentUser;
          if (refreshed?.emailVerified == true) {
            if (context.mounted) context.go('/app');
          } else {
            if (context.mounted) {
              TrackrToast.warning(context, 'Email not yet verified.',
                  subtitle: 'Check your inbox and tap the link.');
            }
          }
        }),
        const SizedBox(height: PremiumSpacing.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Didn't get it? ",
                style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textSecondary)),
            GestureDetector(
              onTap: () async {
                try {
                  await user?.sendEmailVerification();
                  if (context.mounted) {
                    TrackrToast.success(context, 'Verification email sent.');
                  }
                } catch (_) {}
              },
              child: Text('Resend email',
                  style: PremiumTextStyles.bodySmall.copyWith(
                      color: PremiumColors.primary, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ],
    );
  }
}

// ── FORGOT PASSWORD ─────────────────────────────────────────────────────────
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  bool _loading = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      TrackrToast.warning(context, 'Enter your email address.');
      return;
    }
    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      setState(() => _sent = true);
    } on FirebaseAuthException catch (e) {
      if (mounted) TrackrToast.error(context, _authError(e.code));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_sent) {
      return ConfirmScaffold(
        badgeIcon: 'mail',
        title: 'Check your email',
        message: 'We sent a password reset link to ${_email.text.trim()}. Follow the link to create a new password.',
        actions: [
          FooterButtons(
            primaryLabel: 'Back to sign in',
            onPrimary: () => context.go('/auth'),
          ),
        ],
      );
    }
    return _AuthShell(
      onBack: () => context.go('/auth'),
      header: const _Steps(0),
      children: [
        const _IconBadge('lock'),
        _title('Forgot password?'),
        _body("No worries. Enter the email on your account and we'll send a reset link."),
        const FieldLabel('Email'),
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: PremiumColors.card,
            borderRadius: BorderRadius.circular(PremiumRadius.md),
            border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
          ),
          child: Row(
            children: [
              TrackrIcon('mail', size: 18, color: PremiumColors.textMuted),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  style: PremiumTextStyles.bodyMedium,
                  cursorColor: PremiumColors.primary,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: 'you@email.com',
                    hintStyle: PremiumTextStyles.bodyMedium.copyWith(color: PremiumColors.textMuted),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PremiumSpacing.xl),
        PrimaryButton(_loading ? 'Sending…' : 'Send reset link', onTap: _loading ? null : _send),
        const SizedBox(height: PremiumSpacing.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Remembered it? ',
                style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textSecondary)),
            GestureDetector(
              onTap: () => context.go('/auth'),
              child: Text('Back to sign in',
                  style: PremiumTextStyles.bodySmall.copyWith(
                      color: PremiumColors.primary, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ],
    );
  }
}

// ── VERIFY CODE (reset flow fallback — Firebase uses email link, not OTP) ────
class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({super.key});
  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  int _seconds = 28;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_seconds == 0) {
        _timer?.cancel();
      } else {
        setState(() => _seconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AuthShell(
      onBack: () => context.go('/forgot'),
      header: const _Steps(1),
      children: [
        const _IconBadge('mail'),
        _title('Check your email'),
        _body('Enter the 6-digit code we sent. Codes expire after 10 minutes.'),
        const SizedBox(height: PremiumSpacing.md),
        const _OtpRow(),
        const SizedBox(height: PremiumSpacing.xl),
        PrimaryButton('Verify code', onTap: () => context.go('/reset')),
        const SizedBox(height: PremiumSpacing.lg),
        Center(
          child: _seconds > 0
              ? Text("Resend in 0:${_seconds.toString().padLeft(2, '0')}",
                  style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textMuted))
              : GestureDetector(
                  onTap: () {
                    setState(() => _seconds = 28);
                    _startTimer();
                  },
                  child: Text('Resend code',
                      style: PremiumTextStyles.bodySmall.copyWith(
                          color: PremiumColors.primary, fontWeight: FontWeight.w600)),
                ),
        ),
      ],
    );
  }
}

// ── RESET PASSWORD ──────────────────────────────────────────────────────────
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure1 = true, _obscure2 = true;

  @override
  void dispose() {
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _has8 => _pass.text.length >= 8;
  bool get _hasNum => _pass.text.contains(RegExp(r'\d'));
  bool get _hasSymbol => _pass.text.contains(RegExp(r'[!@#\$&*~_\-]'));

  @override
  Widget build(BuildContext context) {
    Widget rule(String t, bool ok) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(children: [
            Container(
              width: 18, height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ok ? PremiumColors.success.withValues(alpha: 0.18) : Colors.white.withValues(alpha: 0.06),
              ),
              child: Center(child: TrackrIcon('check', size: 12, color: ok ? PremiumColors.success : PremiumColors.textMuted)),
            ),
            const SizedBox(width: 8),
            Text(t, style: PremiumTextStyles.bodySmall.copyWith(color: PremiumColors.textSecondary)),
          ]),
        );

    Widget passField(TextEditingController c, bool obscure, VoidCallback toggleObscure) => Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: PremiumColors.card,
            borderRadius: BorderRadius.circular(PremiumRadius.md),
            border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
          ),
          child: Row(
            children: [
              TrackrIcon('lock', size: 18, color: PremiumColors.textMuted),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: c,
                  obscureText: obscure,
                  style: PremiumTextStyles.bodyMedium,
                  cursorColor: PremiumColors.primary,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(isCollapsed: true, border: InputBorder.none),
                ),
              ),
              GestureDetector(onTap: toggleObscure, child: TrackrIcon('eye', size: 18, color: PremiumColors.textMuted)),
            ],
          ),
        );

    return _AuthShell(
      onBack: () => context.go('/verify'),
      header: const _Steps(2),
      children: [
        const _IconBadge('key'),
        _title('Set a new password'),
        _body('Make it strong — this also protects your engine immobilizer.'),
        const FieldLabel('New password'),
        passField(_pass, _obscure1, () => setState(() => _obscure1 = !_obscure1)),
        const SizedBox(height: 6),
        rule('At least 8 characters', _has8),
        rule('One number', _hasNum),
        rule('One symbol (recommended)', _hasSymbol),
        const FieldLabel('Confirm password'),
        passField(_confirm, _obscure2, () => setState(() => _obscure2 = !_obscure2)),
        const SizedBox(height: PremiumSpacing.xl),
        PrimaryButton('Reset password', onTap: () {
          if (_pass.text.isEmpty || _confirm.text.isEmpty) {
            TrackrToast.warning(context, 'Fill in both password fields.');
            return;
          }
          if (_pass.text != _confirm.text) {
            TrackrToast.warning(context, "Passwords don't match.");
            return;
          }
          if (!_has8) {
            TrackrToast.warning(context, 'Password must be at least 8 characters.');
            return;
          }
          context.go('/reset-done');
        }),
      ],
    );
  }
}

// ── RESET DONE ──────────────────────────────────────────────────────────────
class ResetDoneScreen extends StatelessWidget {
  const ResetDoneScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return ConfirmScaffold(
      badgeIcon: 'check',
      title: 'Password reset',
      message: "You're all set. Sign in with your new password to get back to protecting your fleet.",
      actions: [
        FooterButtons(
          primaryLabel: 'Continue to sign in',
          onPrimary: () => context.go('/auth'),
          ghostLabel: 'Back to app',
          onGhost: () => context.go('/app'),
        ),
      ],
    );
  }
}
