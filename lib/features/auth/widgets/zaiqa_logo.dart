import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Zaiqa logo: round badge + food cover (cloche), code se bana hua.
class ZaiqaLogo extends StatelessWidget {
  final double size;
  final Color background;
  final Color foreground;
  final bool animated;

  const ZaiqaLogo({
    super.key,
    this.size = 72,
    this.background = AppColors.orange,
    this.foreground = Colors.white,
    this.animated = true,
  });

  @override
  Widget build(BuildContext context) {
    final logo = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: background.withValues(alpha: 0.35),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: CustomPaint(painter: _LogoPainter(background, foreground)),
    );

    if (!animated) return logo;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.8, end: 1.0),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutBack,
      builder: (context, v, child) {
        return Opacity(
          opacity: ((v - 0.8) / 0.2).clamp(0.0, 1.0),
          child: Transform.scale(scale: v, child: child),
        );
      },
      child: logo,
    );
  }
}

class _LogoPainter extends CustomPainter {
  final Color background;
  final Color foreground;

  _LogoPainter(this.background, this.foreground);

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 100; // design grid 100 x 100

    final bg = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(background, Colors.white, 0.18)!,
          background,
        ],
      ).createShader(Offset.zero & size);
    final fg = Paint()..color = foreground;

    canvas.drawCircle(Offset(50 * k, 50 * k), 50 * k, bg);

    final dome = Path()
      ..moveTo(29 * k, 61.3 * k)
      ..arcTo(
        Rect.fromCircle(center: Offset(50 * k, 61.3 * k), radius: 21 * k),
        3.141592653589793,
        3.141592653589793,
        false,
      )
      ..close();
    canvas.drawPath(dome, fg);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(29 * k, 61.3 * k, 71 * k, 66.3 * k),
        Radius.circular(2.5 * k),
      ),
      fg,
    );

    canvas.drawCircle(Offset(50 * k, 37.3 * k), 3.6 * k, fg);
  }

  @override
  bool shouldRepaint(covariant _LogoPainter old) =>
      old.background != background || old.foreground != foreground;
}