import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';

class OrderSuccessScreen extends StatelessWidget {
  final String orderId;

  const OrderSuccessScreen({super.key, required this.orderId});

  String get _shortId =>
      (orderId.length <= 6 ? orderId : orderId.substring(0, 6)).toUpperCase();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? AppColors.darkText : AppColors.brown;
    final sub = dark ? AppColors.darkMuted : AppColors.muted;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.orange.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.orange.withValues(alpha: 0.30),
                        blurRadius: 40,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.check_circle_rounded,
                      color: AppColors.orange, size: 74),
                ).animate().scale(
                  duration: 450.ms,
                  curve: Curves.easeOutBack,
                ),
                const SizedBox(height: 28),
                Text(
                  'Order placed!',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
                const SizedBox(height: 10),
                Text(
                  'Your order has been received and is being prepared.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: sub),
                ).animate().fadeIn(delay: 350.ms, duration: 400.ms),
                const SizedBox(height: 18),
                AppCard(
                  radius: 16,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  child: Text(
                    'Order #$_shortId',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                ).animate().fadeIn(delay: 450.ms, duration: 400.ms),
                const SizedBox(height: 40),
                AppButton(
                  label: 'Track order',
                  onPressed: () =>
                      context.go('${AppRoutes.myOrders}/$orderId'),
                ).animate().fadeIn(delay: 550.ms, duration: 400.ms),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Back to home',
                  outlined: true,
                  onPressed: () => context.go(AppRoutes.home),
                ).animate().fadeIn(delay: 650.ms, duration: 400.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}