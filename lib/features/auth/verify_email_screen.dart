import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../services/auth_service.dart';
import 'widgets/auth_shell.dart';
import 'widgets/auth_widgets.dart';

/// Shown after sign up (or login with an unverified email).
/// Checks every 3 seconds if the user clicked the link in their inbox.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _auth = AuthService();
  Timer? _timer;
  bool _sending = false;
  bool _checking = false;
  int _cooldown = 0;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _check());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  /// [manual] = true when the customer taps "I have verified".
  Future<void> _check({bool manual = false}) async {
    if (manual) setState(() => _checking = true);
    try {
      final verified = await _auth.reloadAndCheckVerified();
      if (!mounted) return;
      if (verified) {
        _timer?.cancel();
        context.go(AppRoutes.home);
        return;
      }
      if (manual) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Your email is not verified yet. Please open the link we sent.'),
          ),
        );
      }
    } catch (_) {
      if (manual && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Could not check right now. Please try again.')),
        );
      }
    } finally {
      if (manual && mounted) setState(() => _checking = false);
    }
  }

  Future<void> _resend() async {
    if (_sending || _cooldown > 0) return;
    setState(() => _sending = true);
    try {
      await _auth.sendVerificationEmail();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verification email sent again.')),
      );
      setState(() => _cooldown = 30);
      _cooldownTimer?.cancel();
      _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return t.cancel();
        setState(() => _cooldown--);
        if (_cooldown <= 0) t.cancel();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_auth.getErrorMessage(e))),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _backToLogin() async {
    await _auth.logout();
    if (mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final email = _auth.currentUser?.email ?? '';
    final cooling = _cooldown > 0;

    return AuthShell(
      onBack: _backToLogin,
      footer: TextButton(
        onPressed: _backToLogin,
        child: Text(
          'Use a different email',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 6),
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: AppColors.orange.withValues(alpha: 0.18),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.orange.withValues(alpha: 0.30),
                  blurRadius: 30,
                ),
              ],
            ),
            child: const Icon(Icons.mark_email_read_outlined,
                size: 42, color: AppColors.orange),
          ),
          const SizedBox(height: 18),
          const Text(
            'Verify your email',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'We sent a verification link to',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 10),
          if (email.isNotEmpty)
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16)),
              ),
              child: Text(
                email,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          const SizedBox(height: 14),
          Text(
            'Open the link in your inbox and this screen will continue automatically.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 16),

          // Live waiting indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.orange,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Waiting for verification...',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          AuthButton(
            label: cooling ? 'Resend in ${_cooldown}s' : 'Resend email',
            isLoading: _sending,
            onPressed: (_sending || cooling) ? null : _resend,
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: _checking ? null : () => _check(manual: true),
            child: _checking
                ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : const Text(
              'I have verified',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: AppColors.orange,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Can't find it? Check your spam folder.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}