import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_colors.dart';
import 'app_background.dart';
import 'app_button.dart';
import 'app_card.dart';

bool adminIsDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color adminInk(BuildContext c) =>
    adminIsDark(c) ? Colors.white : AppColors.brown;
Color adminMuted(BuildContext c) => adminIsDark(c)
    ? Colors.white.withValues(alpha: 0.7)
    : AppColors.muted;
Color adminAccent(BuildContext c) =>
    adminIsDark(c) ? AppColors.orange : AppColors.accentText;
Color adminDanger(BuildContext c) =>
    adminIsDark(c) ? AppColors.darkError : AppColors.error;

class AdminBackdrop extends StatelessWidget {
  final Widget child;
  const AdminBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) => AppBackground(child: child);
}

// ---------------------------------------------------------------------------
// Card
// ---------------------------------------------------------------------------
/// Kept for now so admin screens still compile. Use AppCard instead.
class AdminCard extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final double borderWidth;

  const AdminCard({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding,
    this.borderColor,
    this.borderWidth = 1,
  });

  @override
  Widget build(BuildContext context) => AppCard(
    padding: padding ?? EdgeInsets.zero,
    radius: radius,
    borderColor: borderColor,
    borderWidth: borderWidth,
    child: child,
  );
}

// ---------------------------------------------------------------------------
// Header (back button + title)
// ---------------------------------------------------------------------------
class AdminHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final bool showBack;

  const AdminHeader({
    super.key,
    required this.title,
    this.trailing,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    final dark = adminIsDark(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            if (showBack) ...[
              Semantics(
                button: true,
                label: 'Back',
                child: GestureDetector(
                  onTap: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/admin/orders');
                    }
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: dark ? 0.10 : 0.66),
                      border: Border.all(
                        color:
                        Colors.white.withValues(alpha: dark ? 0.14 : 0.9),
                      ),
                    ),
                    child: Icon(Icons.arrow_back_ios_new_rounded,
                        size: 18, color: adminInk(context)),
                  ),
                ),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: adminInk(context),
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Buttons
// ---------------------------------------------------------------------------
/// Kept for now so admin screens still compile. Use AppButton instead.
class AdminButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const AdminButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) => AppButton(
    label: label,
    onPressed: onPressed,
    isLoading: isLoading,
  );
}

/// Kept for now so admin screens still compile. Use AppButton instead.
class AdminOutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const AdminOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => AppButton(
    label: label,
    onPressed: onPressed,
    outlined: true,
  );
}

/// Round orange + button (floats at the bottom right).
class AdminFab extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;

  const AdminFab({super.key, required this.onPressed, this.label = 'Add'});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: AppColors.orangeDeep,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.orangeDeep.withValues(alpha: 0.4),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Switch (orange when on, beige when off)
// ---------------------------------------------------------------------------
class AdminSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const AdminSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final dark = adminIsDark(context);
    return Switch(
      value: value,
      onChanged: onChanged,
      activeThumbColor: Colors.white,
      activeTrackColor: AppColors.orangeDeep,
      inactiveThumbColor: Colors.white,
      inactiveTrackColor:
      dark ? Colors.white.withValues(alpha: 0.2) : const Color(0xFFDDCFC4),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    );
  }
}

// ---------------------------------------------------------------------------
// Text field
// ---------------------------------------------------------------------------
InputDecoration adminInputDecoration(
    BuildContext context, {
      required String label,
      String? hint,
    }) {
  final dark = adminIsDark(context);
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: c, width: w),
  );
  final idle = Colors.white.withValues(alpha: dark ? 0.16 : 0.95);
  const error = AppColors.error;

  return InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle: TextStyle(color: adminMuted(context)),
    floatingLabelStyle:
    TextStyle(color: adminAccent(context), fontWeight: FontWeight.w600),
    hintStyle: TextStyle(color: adminMuted(context).withValues(alpha: 0.7)),
    filled: true,
    fillColor: Colors.white.withValues(alpha: dark ? 0.08 : 0.65),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: border(idle),
    enabledBorder: border(idle),
    focusedBorder: border(AppColors.orange, 1.6),
    errorBorder: border(error, 1.2),
    focusedErrorBorder: border(error, 1.6),
    errorStyle: const TextStyle(fontSize: 12, color: error),
  );
}

class AdminField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final int maxLines;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const AdminField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      cursorColor: AppColors.orange,
      style: TextStyle(fontSize: 15, color: adminInk(context)),
      decoration: adminInputDecoration(context, label: label, hint: hint),
    );
  }
}