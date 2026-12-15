import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Compact text field: glass card ke andar translucent, light page par orange.
/// onPhoto: true do to dark photo ke upar white style milti hai.
class AuthField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool isPassword;
  final bool onPhoto;
  final TextInputType keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;

  const AuthField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.isPassword = false,
    this.onPhoto = false,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.validator,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
  });

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = widget.onPhoto || scheme.brightness == Brightness.dark;
    final onSurface = widget.onPhoto ? Colors.white : scheme.onSurface;

    final iconColor =
    dark ? Colors.white.withValues(alpha: 0.85) : AppColors.orange;
    final hintColor = onSurface.withValues(alpha: dark ? 0.55 : 0.42);
    final idleBorder = dark
        ? Colors.white.withValues(alpha: 0.22)
        : AppColors.orange.withValues(alpha: 0.4);
    final errorColor = dark ? AppColors.darkError : Colors.redAccent;

    OutlineInputBorder border(Color color, [double width = 1.1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return TextFormField(
      controller: widget.controller,
      obscureText: widget.isPassword ? _hidden : false,
      keyboardType: widget.keyboardType,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      validator: widget.validator,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      onFieldSubmitted: widget.onSubmitted,
      cursorColor: AppColors.orange,
      style: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        color: onSurface,
      ),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: TextStyle(fontSize: 13.5, color: hintColor),
        prefixIcon: Icon(widget.icon, size: 18, color: iconColor),
        prefixIconConstraints:
        const BoxConstraints(minWidth: 38, minHeight: 34),
        suffixIcon: widget.isPassword
            ? IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 34),
          icon: Icon(
            _hidden
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            size: 18,
            color: iconColor,
          ),
          onPressed: () => setState(() => _hidden = !_hidden),
        )
            : null,
        filled: true,
        fillColor: dark
            ? Colors.white.withValues(alpha: 0.10)
            : AppColors.orange.withValues(alpha: 0.06),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 9),
        border: border(idleBorder),
        enabledBorder: border(idleBorder),
        focusedBorder: border(AppColors.orange, 1.6),
        errorBorder: border(dark ? errorColor : onSurface, 1.3),
        focusedErrorBorder: border(dark ? errorColor : onSurface, 1.6),
        errorStyle: TextStyle(fontSize: 11, height: 1, color: errorColor),
      ),
    );
  }
}