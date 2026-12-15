import 'package:flutter/material.dart';
import 'app_button.dart';

/// Kept for now so old screens still compile. Use AppButton instead.
class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final IconData? icon;

  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => AppButton(
    label: label,
    onPressed: onPressed,
    isLoading: isLoading,
    outlined: isOutlined,
    icon: icon,
  );
}