import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_router.dart';
import '../../providers/auth_provider.dart';
import '../auth/widgets/zaiqa_logo.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  static const orangeLight = Color(0xFFFF8A3D);
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _decideNextRoute();
  }

  Future<void> _decideNextRoute() async {
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;

    String target;
    try {
      final user = await ref
          .read(currentUserProvider.future)
          .timeout(const Duration(seconds: 10));

      if (user == null) {
        target = AppRoutes.onboarding;
      } else if (user.isAdmin) {
        target = AppRoutes.adminLiveOrders;
      } else {
        target = AppRoutes.home;
      }
    } catch (e, st) {
      // Never get stuck on splash: log the error and fall back to login.
      debugPrint('Splash error: $e\n$st');
      target = AppRoutes.login;
    }

    if (!mounted) return;
    context.go(target);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.orange,
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.orangeLight, AppColors.orange, AppColors.orangeDeep],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(),
                const ZaiqaLogo(
                  size: 96,
                  background: Colors.white,
                  foreground: AppColors.orange,
                )
                    .animate()
                    .fadeIn(duration: 350.ms)
                    .scale(
                  begin: const Offset(0.8, 0.8),
                  duration: 300.ms,
                  curve: Curves.easeOutBack,
                ),
                const SizedBox(height: 18),
                const Text(
                  AppStrings.appName,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ).animate().fadeIn(delay: 160.ms, duration: 250.ms),
                const SizedBox(height: 6),
                Text(
                  'Order smart. Eat happy.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ).animate().fadeIn(delay: 300.ms, duration: 300.ms),
                const Spacer(),
                const SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                ).animate().fadeIn(delay: 500.ms, duration: 300.ms),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}