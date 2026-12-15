import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_colors.dart';
import '../routes/app_router.dart';

/// Background picture used behind Welcome / Login / Signup.
/// Put your image at this path (and list `assets/images/` in pubspec.yaml).
/// If the file is missing, a plain black background is shown instead.
const String kAuthBgAsset = 'assets/images/auth_bg.jpg';

/// Separate pictures for the Login and Signup screens.
const String kLoginBgAsset = 'assets/images/login_bg.jpg';
const String kSignupBgAsset = 'assets/images/signup_bg.jpg';

/// Old network image option. No longer used, kept so other files do not break.
const String kAuthBgUrl = '';

/// surface = normal glass, photo = glass over a dark photo
enum GlassStyle { surface, photo }

/// Har glass cheez isi se banti hai.
/// `radius` aur `borderRadius` dono chalte hain.
class GlassBox extends StatelessWidget {
  final Widget child;
  final double radius;
  final double blur;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;

  /// null = theme se decide hota hai. Dark background par true do.
  final bool? dark;

  /// photo = dark photo ke upar glass
  final GlassStyle? style;

  const GlassBox({
    super.key,
    required this.child,
    double? radius,
    double? borderRadius,
    this.blur = 16,
    this.padding,
    this.width,
    this.height,
    this.dark,
    this.style,
  }) : radius = radius ?? borderRadius ?? 20;

  @override
  Widget build(BuildContext context) {
    final photo = style == GlassStyle.photo;
    final isDark = photo ||
        (dark ?? Theme.of(context).colorScheme.brightness == Brightness.dark);
    final fill = Colors.white
        .withValues(alpha: photo ? 0.16 : (isDark ? 0.10 : 0.60));
    final border = Colors.white
        .withValues(alpha: photo ? 0.38 : (isDark ? 0.20 : 0.75));

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: border, width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Welcome / Login / Signup ka peeche wala hissa: black + photo + halka parda.
class GlassBackdrop extends StatelessWidget {
  final Widget child;

  /// Asset path of the picture. null = default [kAuthBgAsset].
  final String? image;
  const GlassBackdrop({super.key, required this.child, this.image});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Plain black base (shown if the image is missing)
        const ColoredBox(color: Colors.black),
        // Your picture from assets
        Image.asset(
          image ?? kAuthBgAsset,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),

        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.25),
                Colors.black.withValues(alpha: 0.55),
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }
}


class AuthBackground extends StatelessWidget {
  final Widget child;
  final String? image;
  const AuthBackground({super.key, required this.child, this.image});

  @override
  Widget build(BuildContext context) {
    return GlassBackdrop(image: image, child: child);
  }
}


class GlassNavBar extends StatelessWidget {
  final int currentIndex;
  final int cartCount;
  final ValueChanged<int>? onTap;

  const GlassNavBar({
    super.key,
    required this.currentIndex,
    this.onTap,
    this.cartCount = 0,
  });

  static const _icons = [
    Icons.home_rounded,
    Icons.shopping_bag_outlined,
    Icons.receipt_long_outlined,
    Icons.person_outline_rounded,
  ];
  static const _labels = ['Home', 'Cart', 'Orders', 'Profile'];

  void _go(BuildContext context, int i) {
    if (i == currentIndex) return;
    switch (i) {
      case 0:
        context.go(AppRoutes.home);
        break;
      case 1:
        context.push(AppRoutes.cart);
        break;
      case 2:
        context.push(AppRoutes.myOrders);
        break;
      case 3:
        context.push(AppRoutes.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final inactive =
    Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);

    return GlassBox(
      radius: 28,
      blur: 18,
      height: 64,
      child: Row(
        children: List.generate(4, (i) {
          final on = i == currentIndex;
          final color = on ? AppColors.orange : inactive;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap != null ? onTap!(i) : _go(context, i),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Badge(
                    isLabelVisible: i == 1 && cartCount > 0,
                    backgroundColor: AppColors.orange,
                    label: Text('$cartCount'),
                    child: Icon(_icons[i], color: color, size: 24),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _labels[i],
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// "2 items   View cart" wali glass pill.
class GlassCartPill extends StatelessWidget {
  final int count;
  final String? total;
  final VoidCallback onTap;

  const GlassCartPill({
    super.key,
    required this.count,
    required this.onTap,
    this.total,
  });

  @override
  Widget build(BuildContext context) {
    final label = '$count ${count == 1 ? 'item' : 'items'}'
        '${total != null ? ' · $total' : ''}';
    return GestureDetector(
      onTap: onTap,
      child: GlassBox(
        radius: 28,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            const Text(
              'View cart',
              style: TextStyle(
                color: AppColors.orange,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}