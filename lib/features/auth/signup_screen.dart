import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/utils/helpers.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import '../../core/widgets/glass.dart';
import 'widgets/auth_field.dart';
import 'widgets/auth_shell.dart';
import 'widgets/auth_widgets.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authService = AuthService();

  late final TapGestureRecognizer _termsTap;
  late final TapGestureRecognizer _privacyTap;

  bool _googleLoading = false;
  bool _accepted = false;
  bool _showTermsError = false;

  @override
  void initState() {
    super.initState();
    _termsTap = TapGestureRecognizer()..onTap = () => _openLegal(0);
    _privacyTap = TapGestureRecognizer()..onTap = () => _openLegal(1);
  }

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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

  /// Opens the Terms / Privacy sheet. [tab] 0 = Terms, 1 = Privacy.
  Future<void> _openLegal(int tab) async {
    FocusScope.of(context).unfocus();
    final accepted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LegalSheet(initialTab: tab),
    );
    if (accepted == true && mounted) {
      setState(() {
        _accepted = true;
        _showTermsError = false;
      });
    }
  }

  Future<void> _handleSignup() async {
    FocusScope.of(context).unfocus();
    final formOk = _formKey.currentState!.validate();

    if (!_accepted) {
      setState(() => _showTermsError = true);
    }
    if (!formOk || !_accepted) return;

    final success = await ref.read(authControllerProvider.notifier).signUp(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      // A verification link was emailed. The user must click it first.
      context.go(AppRoutes.verifyEmail);
    } else {
      final error = ref.read(authControllerProvider).error;
      _showSnack(error?.toString() ?? 'Something went wrong. Please try again.');
    }
  }

  Future<void> _handleGoogle() async {
    FocusScope.of(context).unfocus();
    setState(() => _googleLoading = true);
    try {
      await _authService.signInWithGoogle();
      if (!mounted) return;
      ref.invalidate(currentUserProvider);
      final user = await ref.read(currentUserProvider.future);
      if (!mounted) return;
      context.go(user?.isAdmin == true ? AppRoutes.adminLiveOrders : AppRoutes.home);
    } catch (e) {
      if (!mounted) return;
      _showSnack(_authService.getErrorMessage(e));
    } finally {
      if (mounted) setState(() => _googleLoading = false);
    }
  }

  void _goToLogin() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.login);
    }
  }

  Widget _buildTermsRow() {
    final soft = Colors.white.withValues(alpha: 0.7);
    const link = TextStyle(
      color: AppColors.orange,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
      decorationColor: AppColors.orange,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() {
                _accepted = !_accepted;
                if (_accepted) _showTermsError = false;
              }),
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: _accepted ? AppColors.orange : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: _showTermsError
                          ? Colors.redAccent
                          : (_accepted
                          ? AppColors.orange
                          : Colors.white.withValues(alpha: 0.5)),
                      width: 1.5,
                    ),
                  ),
                  child: _accepted
                      ? const Icon(Icons.check, size: 15, color: Colors.white)
                      : null,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: TextStyle(fontSize: 12.5, height: 1.4, color: soft),
                  children: [
                    const TextSpan(text: 'I agree to the '),
                    TextSpan(
                        text: 'Terms & Conditions',
                        style: link,
                        recognizer: _termsTap),
                    const TextSpan(text: ' and '),
                    TextSpan(
                        text: 'Privacy Policy',
                        style: link,
                        recognizer: _privacyTap),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (_showTermsError)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 30),
            child: Text(
              'Please accept the Terms & Privacy Policy to continue',
              style: TextStyle(fontSize: 11.5, color: Colors.redAccent.shade100),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider).isLoading;
    final busy = isLoading || _googleLoading;
    final soft = Colors.white.withValues(alpha: 0.7);

    return AuthShell(
      showBack: true,
      bgImage: kSignupBgAsset,
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Already have an account? ',
              style: TextStyle(fontSize: 13.5, color: soft)),
          GestureDetector(
            onTap: busy ? null : _goToLogin,
            child: const Text(
              'Login',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.orange,
              ),
            ),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FadeSlide(
              index: 0,
              child: Text(
                'Create account',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 2),
            FadeSlide(
              index: 1,
              child: Text(
                'Join Zaiqa and order smarter',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: soft),
              ),
            ),
            const SizedBox(height: 12),
            FadeSlide(
              index: 2,
              child: AuthField(
                controller: _nameController,
                hint: 'Full name',
                icon: Icons.person_outline,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                validator: (value) => Helpers.validateRequired(value, 'Name'),
              ),
            ),
            const SizedBox(height: 8),
            FadeSlide(
              index: 3,
              child: AuthField(
                controller: _emailController,
                hint: 'Email',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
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
            const SizedBox(height: 8),
            FadeSlide(
              index: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthField(
                    controller: _passwordController,
                    hint: 'Password',
                    icon: Icons.lock_outline,
                    isPassword: true,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password is required';
                      }
                      if (value.length < 8) return 'Minimum 8 characters';
                      return null;
                    },
                  ),
                  PasswordStrengthBar(controller: _passwordController),
                ],
              ),
            ),
            const SizedBox(height: 8),
            FadeSlide(
              index: 5,
              child: AuthField(
                controller: _confirmPasswordController,
                hint: 'Confirm password',
                icon: Icons.lock_outline,
                isPassword: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _handleSignup(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please confirm your password';
                  }
                  if (value != _passwordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: 12),
            FadeSlide(
              index: 6,
              child: _buildTermsRow(),
            ),
            const SizedBox(height: 12),
            FadeSlide(
              index: 7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthButton(
                    label: 'Sign up',
                    isLoading: isLoading,
                    onPressed: _handleSignup,
                  ),
                  const SizedBox(height: 10),
                  const AuthDivider(),
                  const SizedBox(height: 10),
                  GoogleButton(onPressed: busy ? null : _handleGoogle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Terms & Conditions / Privacy Policy sheet
// NOTE: This is sample text. Replace it with your own (or a lawyer-reviewed)
// policy before you publish the app.
// ---------------------------------------------------------------------------

class _LegalSection {
  final String title;
  final String body;
  const _LegalSection(this.title, this.body);
}

const _termsSections = <_LegalSection>[
  _LegalSection('1. Acceptance of terms',
      'By creating an account and using Zaiqa, you agree to these Terms & Conditions. If you do not agree, please do not use the app.'),
  _LegalSection('2. Your account',
      'You must provide a correct name and email address. You are responsible for keeping your password safe and for all activity on your account.'),
  _LegalSection('3. Orders and payments',
      'Orders you place are sent to the restaurant. Prices, availability and delivery time may change. Once an order is being prepared it may not be possible to cancel it.'),
  _LegalSection('4. Acceptable use',
      'You agree not to misuse the app, place fake orders, or try to access data that is not yours.'),
  _LegalSection('5. Changes and contact',
      'We may update these terms from time to time. Continuing to use the app means you accept the updated terms. For any question, use the Help & Support section in the app.'),
];

const _privacySections = <_LegalSection>[
  _LegalSection('1. What we collect',
      'We collect your name, email address, and (when you order) your phone number and delivery address. Your order history is also stored.'),
  _LegalSection('2. How we use it',
      'We use your information to create your account, process and deliver your orders, send order updates, and improve the app.'),
  _LegalSection('3. Sharing',
      'We share your order details with the restaurant that prepares your food. We do not sell your personal information.'),
  _LegalSection('4. Security',
      'Your data is stored with Google Firebase using industry standard protection. No system is 100% secure, so please keep your password private.'),
  _LegalSection('5. Your choices',
      'You can update your profile details in the app, and you can ask us to delete your account and data at any time through Help & Support.'),
];

class _LegalSheet extends StatelessWidget {
  final int initialTab;
  const _LegalSheet({required this.initialTab});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1B1B1B),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                TabBar(
                  indicatorColor: AppColors.orange,
                  labelColor: AppColors.orange,
                  unselectedLabelColor: Colors.white.withValues(alpha: 0.6),
                  dividerColor: Colors.white.withValues(alpha: 0.1),
                  labelStyle:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  tabs: const [
                    Tab(text: 'Terms & Conditions'),
                    Tab(text: 'Privacy Policy'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _LegalList(
                          sections: _termsSections, controller: scrollController),
                      _LegalList(sections: _privacySections),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                                color: Colors.white.withValues(alpha: 0.3)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('Close'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.orange,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('I Agree',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LegalList extends StatelessWidget {
  final List<_LegalSection> sections;
  final ScrollController? controller;
  const _LegalList({required this.sections, this.controller});

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      children: [
        Text(
          'Last updated: November 2026',
          style: TextStyle(
              fontSize: 12, color: Colors.white.withValues(alpha: 0.5)),
        ),
        const SizedBox(height: 12),
        for (final s in sections) ...[
          Text(
            s.title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            s.body,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}