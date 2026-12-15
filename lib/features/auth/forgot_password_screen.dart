import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import 'widgets/auth_field.dart';
import 'widgets/auth_shell.dart';
import 'widgets/auth_widgets.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final success = await ref
        .read(authControllerProvider.notifier)
        .sendPasswordReset(_emailController.text.trim());

    if (!mounted) return;

    if (success) {
      setState(() => _emailSent = true);
    } else {
      final error = ref.read(authControllerProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            error?.toString() ?? 'Something went wrong. Please try again.',
          ),
        ),
      );
    }
  }

  void _backToLogin() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider).isLoading;
    final soft = Colors.white.withValues(alpha: 0.7);

    return AuthShell(
      showBack: true,
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Remembered it? ',
              style: TextStyle(fontSize: 14.5, color: soft)),
          GestureDetector(
            onTap: isLoading ? null : _backToLogin,
            child: const Text(
              'Login',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: AppColors.orange,
              ),
            ),
          ),
        ],
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: _emailSent
            ? _buildSuccessView(soft)
            : _buildFormView(soft, isLoading),
      ),
    );
  }

  Widget _buildFormView(Color soft, bool isLoading) {
    return Form(
      key: _formKey,
      child: Column(
        key: const ValueKey('form'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FadeSlide(
            index: 0,
            child: Text(
              'Forgot password?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 4),
          FadeSlide(
            index: 1,
            child: Text(
              "Enter your email and we'll send you a link to reset it.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, height: 1.4, color: soft),
            ),
          ),
          const SizedBox(height: 20),
          FadeSlide(
            index: 2,
            child: AuthField(
              controller: _emailController,
              hint: 'Email',
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              onSubmitted: (_) => _handleReset(),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email is required';
                }
                if (!Helpers.isValidEmail(value.trim())) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),
          ),
          const SizedBox(height: 18),
          FadeSlide(
            index: 3,
            child: AuthButton(
              label: 'Send reset link',
              isLoading: isLoading,
              onPressed: _handleReset,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView(Color soft) {
    return Column(
      key: const ValueKey('success'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.6, end: 1.0),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutBack,
            builder: (context, v, child) => Opacity(
              opacity: ((v - 0.6) / 0.4).clamp(0.0, 1.0),
              child: Transform.scale(scale: v, child: child),
            ),
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AppColors.orange.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mark_email_read_outlined,
                size: 36,
                color: AppColors.orange,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const FadeSlide(
          index: 1,
          child: Text(
            'Check your email',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 6),
        FadeSlide(
          index: 2,
          child: Text(
            'We sent a password reset link to\n${_emailController.text.trim()}',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, height: 1.4, color: soft),
          ),
        ),
        const SizedBox(height: 22),
        FadeSlide(
          index: 3,
          child: AuthButton(
            label: 'Back to login',
            onPressed: _backToLogin,
          ),
        ),
        const SizedBox(height: 14),
        FadeSlide(
          index: 4,
          child: Center(
            child: GestureDetector(
              onTap: () => setState(() => _emailSent = false),
              child: Text(
                'Use a different email',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: soft,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}