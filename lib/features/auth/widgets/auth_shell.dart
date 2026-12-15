import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/widgets/glass.dart';
import 'auth_widgets.dart';

/// Shared page for Login, Signup, Forgot password and Verify email:
/// photo background, dark overlay, brand, frosted glass card, back button
/// and an optional footer below the card.
class AuthShell extends StatelessWidget {
  final Widget? child;
  final Widget? card;
  final Widget? footer;
  final bool showBack;
  final VoidCallback? onBack;

  /// Background picture asset path. null = default picture.
  final String? bgImage;

  const AuthShell({
    super.key,
    this.child,
    this.card,
    this.footer,
    this.showBack = false,
    this.onBack,
    this.bgImage,
  });

  void _handleBack(BuildContext context) {
    if (onBack != null) {
      onBack!();
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasBack = showBack || onBack != null;
    final content = child ?? card ?? const SizedBox.shrink();

    // Auth pages always sit on a dark photo, so force white text/inputs.
    final base = Theme.of(context);
    final darkTheme = base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        brightness: Brightness.dark,
        onSurface: Colors.white,
      ),
    );

    return Theme(
      data: darkTheme,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          body: GlassBackdrop(
            image: bgImage,
            child: SafeArea(
              child: Stack(
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final topPad = hasBack ? 56.0 : 16.0;
                      return SingleChildScrollView(
                        keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: EdgeInsets.fromLTRB(24, topPad, 24, 20),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: math.max(
                                0, constraints.maxHeight - topPad - 20),
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints:
                              const BoxConstraints(maxWidth: 420),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const AuthBrand(size: 40),
                                  const SizedBox(height: 20),
                                  GlassBox(
                                    radius: 28,
                                    blur: 20,
                                    style: GlassStyle.photo,
                                    padding: const EdgeInsets.fromLTRB(
                                        20, 22, 20, 20),
                                    child: content,
                                  ),
                                  if (footer != null) ...[
                                    const SizedBox(height: 16),
                                    footer!,
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  if (hasBack)
                    Positioned(
                      left: 14,
                      top: 8,
                      child: Semantics(
                        button: true,
                        label: 'Back',
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _handleBack(context),
                          child: const GlassBox(
                            radius: 21,
                            style: GlassStyle.photo,
                            width: 42,
                            height: 42,
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 17,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}