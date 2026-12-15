import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'app_background.dart';
import 'app_button.dart';
import 'app_card.dart';

class ZBackground extends StatelessWidget {
  final Widget child;
  const ZBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) => AppBackground(child: child);
}

/// Kept for now so old screens still compile. Use AppCard instead.
class ZGlass extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;

  const ZGlass({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => AppCard(
    padding: padding,
    radius: radius,
    onTap: onTap,
    child: child,
  );
}

/// Kept for now so old screens still compile. Use AppButton instead.
/// Kept for now so old screens still compile. Use AppButton instead.
class ZButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool outlined;

  const ZButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) => AppButton(
    label: label,
    onPressed: onPressed,
    isLoading: isLoading,
    outlined: outlined,
  );
}

/// Glass text field.
class ZField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;

  const ZField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c),
    );
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style:
      const TextStyle(color: AppColors.brown, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppColors.brown.withValues(alpha: 0.6)),
        prefixIcon: Icon(icon, color: AppColors.orange),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.6),
        enabledBorder: border(Colors.white),
        focusedBorder: border(AppColors.orange),
        errorBorder: border(Colors.redAccent),
        focusedErrorBorder: border(Colors.redAccent),
      ),
    );
  }
}

/// Small glass round icon button used in app bars.
class ZRoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const ZRoundIcon({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ZGlass(
      onTap: onTap,
      radius: 14,
      padding: const EdgeInsets.all(10),
      child: Icon(icon, size: 20, color: AppColors.brown),
    );
  }
}

/// Status chip colors shared by Orders and Tracking.
Color zStatusColor(String status) {
  switch (status) {
    case 'delivered':
      return const Color(0xFF2E9E5B);
    case 'cancelled':
      return const Color(0xFFD64545);
    case 'ready':
      return const Color(0xFF1C7ED6);
    default:
      return AppColors.orange;
  }
}

String zStatusLabel(String status) =>
    status == 'cancelled' ? 'Cancelled' : _label(status);

String _label(String s) {
  switch (s) {
    case 'received':
      return 'Received';
    case 'preparing':
      return 'Preparing';
    case 'ready':
      return 'Ready';
    case 'delivered':
      return 'Delivered';
    default:
      return s;
  }
}