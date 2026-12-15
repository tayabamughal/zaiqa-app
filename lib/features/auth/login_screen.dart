import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../core/widgets/glass.dart';
import 'widgets/auth_shell.dart';
import 'widgets/auth_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(message),
      ),
    );
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authControllerProvider.notifier).login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      // Admins go to the dashboard, customers go to the menu
      ref.invalidate(currentUserProvider);
      final user = await ref.read(currentUserProvider.future);
      if (!mounted) return;
      context.go(
          user?.isAdmin == true ? AppRoutes.adminLiveOrders : AppRoutes.home);
      return;
    }

    // Login failed. If the password was right but the email is not verified
    // yet, the user is still signed in: send them to the verify screen.
    final current = FirebaseAuth.instance.currentUser;
    if (current != null && !current.emailVerified) {
      context.go(AppRoutes.verifyEmail);
      return;
    }

    final error = ref.read(authControllerProvider).error;
    _showSnack(error?.toString() ?? 'Something went wrong. Please try again.');
  }

  /// Translucent field, hint only, no icon (like the mockup).
  InputDecoration _fieldDecoration(String hint, {Widget? suffix}) {
    OutlineInputBorder border([Color? c]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: c == null ? BorderSide.none : BorderSide(color: c, width: 1.2),
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 14,
        color: Colors.white.withValues(alpha: 0.75),
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.18),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: border(),
      enabledBorder: border(),
      focusedBorder: border(Colors.white.withValues(alpha: 0.6)),
      errorBorder: border(Colors.redAccent.shade100),
      focusedErrorBorder: border(Colors.redAccent.shade100),
      errorStyle: TextStyle(color: Colors.redAccent.shade100, fontSize: 11.5),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider).isLoading;
    final soft = Colors.white.withValues(alpha: 0.8);

    return AuthShell(
      bgImage: kLoginBgAsset,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FadeSlide(
              index: 0,
              child: Text(
                'Welcome back',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 18),
            FadeSlide(
              index: 1,
              child: TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                cursorColor: Colors.white,
                style: const TextStyle(color: Colors.white, fontSize: 14.5),
                decoration: _fieldDecoration('Email'),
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
            const SizedBox(height: 12),
            FadeSlide(
              index: 2,
              child: TextFormField(
                controller: _passwordController,
                obscureText: _hidePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                cursorColor: Colors.white,
                style: const TextStyle(color: Colors.white, fontSize: 14.5),
                onFieldSubmitted: (_) => _handleLogin(),
                decoration: _fieldDecoration(
                  'Password',
                  suffix: IconButton(
                    splashRadius: 18,
                    icon: Icon(
                      _hidePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 19,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                    onPressed: () =>
                        setState(() => _hidePassword = !_hidePassword),
                  ),
                ),
                validator: (value) =>
                    Helpers.validateRequired(value, 'Password'),
              ),
            ),
            FadeSlide(
              index: 3,
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: isLoading
                      ? null
                      : () => context.push(AppRoutes.forgotPassword),
                  child: const Text(
                    'Forgot password?',
                    style: TextStyle(
                      color: AppColors.orange,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            FadeSlide(
              index: 4,
              child: AuthButton(
                label: 'Login',
                isLoading: isLoading,
                onPressed: _handleLogin,
              ),
            ),
            const SizedBox(height: 18),
            // "New here? Sign up" inside the glass card, like the mockup
            FadeSlide(
              index: 5,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('New here? ',
                      style: TextStyle(fontSize: 14, color: soft)),
                  GestureDetector(
                    onTap:
                    isLoading ? null : () => context.push(AppRoutes.signup),
                    child: const Text(
                      'Sign up',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}