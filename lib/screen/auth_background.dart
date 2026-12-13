import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AuthBackground extends StatelessWidget {
  final Widget child;

  const AuthBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _AuthBackgroundPainter(isDark: isDark),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _AuthBackgroundPainter extends CustomPainter {
  final bool isDark;

  const _AuthBackgroundPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    // Soft top-left radial aura
    final topAuraRect = Rect.fromCircle(
      center: Offset(size.width * 0.12, size.height * 0.06),
      radius: size.width * 0.55,
    );
    final topAuraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.primaryBlue.withValues(alpha: isDark ? 0.22 : 0.16),
          AppColors.primarySky.withValues(alpha: isDark ? 0.08 : 0.05),
          Colors.transparent,
        ],
      ).createShader(topAuraRect);
    canvas.drawCircle(topAuraRect.center, topAuraRect.width / 2, topAuraPaint);

    // Soft bottom-right radial aura
    final bottomAuraRect = Rect.fromCircle(
      center: Offset(size.width * 0.92, size.height * 0.90),
      radius: size.width * 0.52,
    );
    final bottomAuraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.primaryDeep.withValues(alpha: isDark ? 0.20 : 0.12),
          AppColors.primaryBlue.withValues(alpha: isDark ? 0.06 : 0.04),
          Colors.transparent,
        ],
      ).createShader(bottomAuraRect);
    canvas.drawCircle(
      bottomAuraRect.center,
      bottomAuraRect.width / 2,
      bottomAuraPaint,
    );

    // Subtle geometric accent curves
    final wavePaint1 = Paint()
      ..color = AppColors.primaryBlue.withValues(alpha: isDark ? 0.10 : 0.08)
      ..style = PaintingStyle.fill;

    final wavePaint2 = Paint()
      ..color = AppColors.primarySky.withValues(alpha: isDark ? 0.08 : 0.10)
      ..style = PaintingStyle.fill;

    final topWave = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.52, 0)
      ..cubicTo(
        size.width * 0.36,
        36,
        size.width * 0.24,
        68,
        0,
        104,
      )
      ..close();

    final bottomWave = Path()
      ..moveTo(size.width, size.height)
      ..lineTo(size.width * 0.45, size.height)
      ..cubicTo(
        size.width * 0.65,
        size.height - 28,
        size.width * 0.80,
        size.height - 58,
        size.width,
        size.height - 96,
      )
      ..close();

    canvas.drawPath(topWave, wavePaint1);
    canvas.drawPath(bottomWave, wavePaint2);
  }

  @override
  bool shouldRepaint(covariant _AuthBackgroundPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
