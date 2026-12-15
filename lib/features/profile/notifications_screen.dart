import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_router.dart';
import '../../core/widgets/app_background.dart';
import '../../core/widgets/app_card.dart';
import '../../providers/auth_provider.dart';

bool _isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color _ink(BuildContext c) => _isDark(c) ? AppColors.darkText : AppColors.brown;
Color _sub(BuildContext c) => _isDark(c) ? AppColors.darkMuted : AppColors.muted;

/// Notification switches. The choices are saved on the user's profile.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _save(
      BuildContext context, WidgetRef ref, String key, bool value) async {
    try {
      await ref.read(authServiceProvider).updateSettings({key: value});
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.errorGeneric)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = _isDark(context);
    final ink = _ink(context);
    final sub = _sub(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: AppBackground(
          child: SafeArea(
            child: Column(
              children: [
                const _Header(title: 'Notifications'),
                Expanded(
                  child: StreamBuilder<Map<String, dynamic>>(
                    stream: ref.read(authServiceProvider).watchUserDoc(),
                    builder: (context, snapshot) {
                      final data = snapshot.data ?? <String, dynamic>{};
                      // Both are on unless the customer turned them off
                      final orderUpdates = data['notifyOrderUpdates'] != false;
                      final offers = data['notifyOffers'] != false;

                      return ListView(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                        children: [
                          Text(
                            'Stay in the loop',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Choose what you want to hear about.',
                            style: TextStyle(fontSize: 14, color: sub),
                          ),
                          const SizedBox(height: 18),
                          AppCard(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                _SwitchRow(
                                  icon: Icons.receipt_long_rounded,
                                  title: 'Order updates',
                                  subtitle:
                                  'When your order is received, being prepared, out for delivery or delivered',
                                  value: orderUpdates,
                                  onChanged: (v) => _save(
                                      context, ref, 'notifyOrderUpdates', v),
                                ),
                                Divider(
                                  height: 1,
                                  indent: 16,
                                  endIndent: 16,
                                  color: ink.withValues(alpha: 0.12),
                                ),
                                _SwitchRow(
                                  icon: Icons.local_offer_outlined,
                                  title: 'Offers and news',
                                  subtitle:
                                  'New dishes and special deals from the restaurant',
                                  value: offers,
                                  onChanged: (v) =>
                                      _save(context, ref, 'notifyOffers', v),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.orange.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.info_outline_rounded,
                                    size: 20, color: AppColors.orange),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'You can change these settings at any time. Important messages about your active orders may still be shown in the app.',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      height: 1.4,
                                      color: sub,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final dark = _isDark(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.orange.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: AppColors.orange),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _ink(context),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.35,
                    color: _sub(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.orange,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: dark
                ? Colors.white.withValues(alpha: 0.2)
                : const Color(0xFFDDCFC4),
            trackOutlineColor:
            const WidgetStatePropertyAll(Colors.transparent),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String title;
  const _Header({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 20, 0),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Back',
            child: GestureDetector(
              onTap: () => context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.profile),
              child: SizedBox(
                width: 38,
                height: 38,
                child: AppCard(
                  radius: 18,
                  padding: EdgeInsets.zero,
                  child: Center(
                    child: Icon(Icons.arrow_back_ios_new_rounded,
                        size: 16, color: _ink(context)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _ink(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}