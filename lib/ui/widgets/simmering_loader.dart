/// Cozy stirring & simmering animation shown while the solver runs.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/kitchen_theme.dart';
import 'bakery_decorations.dart';

class SimmeringLoader extends StatefulWidget {
  final double tolerance;

  const SimmeringLoader({
    super.key,
    required this.tolerance,
  });

  @override
  State<SimmeringLoader> createState() => _SimmeringLoaderState();
}

class _SimmeringLoaderState extends State<SimmeringLoader>
    with TickerProviderStateMixin {
  late final AnimationController _stirController;
  late final AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _stirController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();
  }

  @override
  void dispose() {
    _stirController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  String _statusMessageFor(double progress) {
    if (progress < 0.36) {
      return 'Whisking the matrix coefficients...';
    }
    if (progress < 0.72) {
      return 'Simmering until Eₐ ≤ ${widget.tolerance}...';
    }
    return 'Tasting for convergence...';
  }

  @override
  Widget build(BuildContext context) {
    return RecipeCardContainer(
      badgeLabel: 'In the Mixing Bowl · Simmering',
      badgeIcon: Icons.soup_kitchen_rounded,
      badgeColor: KitchenColors.terracotta,
      badgeBackground: KitchenColors.terracottaSoft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 210,
              height: 175,
              child: AnimatedBuilder(
                animation: _stirController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _StirringBowlPainter(
                      t: _stirController.value,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            AnimatedBuilder(
              animation: _progressController,
              builder: (context, _) {
                final progress = _progressController.value.clamp(0.0, 1.0);
                final message = _statusMessageFor(progress);
                return Column(
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: Text(
                        message,
                        key: ValueKey(message),
                        textAlign: TextAlign.center,
                        style: KitchenTheme.sectionTitle(
                          size: 18,
                          color: KitchenColors.espresso,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Updating each variable sequentially until every Eₐ,ᵢ settles.',
                      textAlign: TextAlign.center,
                      style: KitchenTheme.labelStyle(size: 12.5),
                    ),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: Container(
                        height: 11,
                        width: double.infinity,
                        padding: const EdgeInsets.all(1.5),
                        decoration: BoxDecoration(
                          color: KitchenColors.warmCream,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: KitchenColors.warmBorder,
                            width: 1,
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: math.max(0.06, progress),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: const LinearGradient(
                                  colors: [
                                    KitchenColors.terracotta,
                                    KitchenColors.honeyMustard,
                                    KitchenColors.sageGreen,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StirringBowlPainter extends CustomPainter {
  final double t;

  _StirringBowlPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final bowlTopY = size.height * 0.56;
    final bowlWidth = size.width * 0.72;
    final bowlHeight = size.height * 0.34;
    final halfW = bowlWidth / 2;

    // 1. Soft shadow beneath the ceramic bowl
    final shadowPaint = Paint()
      ..color = KitchenColors.espresso.withValues(alpha: 0.08);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, bowlTopY + bowlHeight + 4),
        width: bowlWidth * 0.66,
        height: 14,
      ),
      shadowPaint,
    );

    // 2. Floating steam puffs & golden sparkles rising above the bowl
    _drawSteamAndSparkles(canvas, cx, bowlTopY - 12);

    // 3. Back rim of terracotta bowl
    final rimRect = Rect.fromCenter(
      center: Offset(cx, bowlTopY),
      width: bowlWidth,
      height: 36,
    );
    final innerRimPaint = Paint()..color = const Color(0xFFB54424);
    canvas.drawOval(rimRect, innerRimPaint);

    // 4. Creamy batter surface inside the bowl
    final batterRect = Rect.fromCenter(
      center: Offset(cx, bowlTopY + 3),
      width: bowlWidth - 14,
      height: 28,
    );
    final batterPaint = Paint()..color = const Color(0xFFF3E5AB);
    canvas.drawOval(batterRect, batterPaint);

    // Inner cream highlight
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, bowlTopY + 4),
        width: bowlWidth * 0.68,
        height: 18,
      ),
      Paint()..color = KitchenColors.warmCream.withValues(alpha: 0.85),
    );

    // Swirling ripple rings inside the batter
    final theta = t * 2 * math.pi;
    final rippleOffsetX = math.cos(theta) * 8;
    final rippleOffsetY = math.sin(theta) * 2.5;
    final ripplePaint = Paint()
      ..color = const Color(0xFFE6D18A).withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx + rippleOffsetX * 0.6, bowlTopY + 3 + rippleOffsetY),
        width: bowlWidth * 0.56,
        height: 15,
      ),
      theta,
      math.pi * 1.15,
      false,
      ripplePaint,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx - rippleOffsetX * 0.4, bowlTopY + 3 - rippleOffsetY),
        width: bowlWidth * 0.32,
        height: 9,
      ),
      theta + math.pi,
      math.pi * 1.25,
      false,
      ripplePaint,
    );

    // 5. Animated wooden spoon moving in an elliptical stirring path
    final spoonTipX = cx + math.cos(theta) * (bowlWidth * 0.22);
    final spoonTipY = bowlTopY + 4 + math.sin(theta) * 6.5;
    final tiltAngle = 0.24 * math.cos(theta);

    canvas.save();
    canvas.translate(spoonTipX, spoonTipY);
    canvas.rotate(tiltAngle);

    // Submerged wooden spoon bowl tip
    final spoonBowlPaint = Paint()..color = const Color(0xFFB97D4B);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -4), width: 20, height: 24),
      spoonBowlPaint,
    );

    // Wooden handle extending upward
    final handlePath = Path()
      ..moveTo(-4.5, -12)
      ..lineTo(-6.5, -78)
      ..quadraticBezierTo(0, -86, 6.5, -78)
      ..lineTo(4.5, -12)
      ..close();
    canvas.drawPath(
      handlePath,
      Paint()..color = const Color(0xFFC98E5B),
    );

    // Wood grain highlight along handle
    canvas.drawLine(
      const Offset(-1.5, -18),
      const Offset(-2.5, -74),
      Paint()
        ..color = const Color(0xFFE3B78D).withValues(alpha: 0.75)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();

    // Soft batter splash/ripple where spoon meets batter
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(spoonTipX, spoonTipY + 1),
        width: 22,
        height: 7,
      ),
      Paint()..color = const Color(0xFFF3E5AB).withValues(alpha: 0.85),
    );

    // 6. Front terracotta ceramic bowl body (drawn over lower spoon tip)
    final bowlBodyPath = Path()
      ..moveTo(cx - halfW, bowlTopY)
      ..quadraticBezierTo(
        cx - halfW + 4,
        bowlTopY + bowlHeight,
        cx,
        bowlTopY + bowlHeight,
      )
      ..quadraticBezierTo(
        cx + halfW - 4,
        bowlTopY + bowlHeight,
        cx + halfW,
        bowlTopY,
      )
      // Follow front curve of the rim ellipse
      ..arcToPoint(
        Offset(cx - halfW, bowlTopY),
        radius: Radius.elliptical(halfW, 18),
        clockwise: true,
      )
      ..close();

    final bowlPaint = Paint()..color = KitchenColors.terracotta;
    canvas.drawPath(bowlBodyPath, bowlPaint);

    // Subtle ceramic glaze highlight band on left side of bowl
    final glazePath = Path()
      ..moveTo(cx - halfW + 14, bowlTopY + 18)
      ..quadraticBezierTo(
        cx - halfW + 18,
        bowlTopY + bowlHeight * 0.65,
        cx - halfW * 0.42,
        bowlTopY + bowlHeight * 0.84,
      );
    canvas.drawPath(
      glazePath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );

    // Front rim lip accent
    final frontRimPath = Path()
      ..moveTo(cx - halfW, bowlTopY)
      ..arcToPoint(
        Offset(cx + halfW, bowlTopY),
        radius: Radius.elliptical(halfW, 18),
        clockwise: false,
      );
    canvas.drawPath(
      frontRimPath,
      Paint()
        ..color = const Color(0xFFE87B5A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );
  }

  void _drawSteamAndSparkles(Canvas canvas, double cx, double baseTopY) {
    // 4 staggered floating elements (2 steam puffs + 2 golden sparkles)
    const offsetsX = [-34.0, -8.0, 18.0, 38.0];
    const phases = [0.0, 0.28, 0.52, 0.76];

    for (var i = 0; i < 4; i++) {
      final p = (t + phases[i]) % 1.0;
      final opacity = (math.sin(p * math.pi)).clamp(0.0, 1.0);
      final riseY = baseTopY - p * 54.0;
      final swayX = cx + offsetsX[i] + math.sin(p * 2 * math.pi + i) * 5.0;

      if (i.isEven) {
        // Soft steam puff
        final steamPaint = Paint()
          ..color = KitchenColors.flourWhite.withValues(alpha: 0.85 * opacity);
        final borderPaint = Paint()
          ..color = KitchenColors.warmBorder.withValues(alpha: 0.65 * opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;
        final r = 5.5 + p * 3.0;
        canvas.drawCircle(Offset(swayX, riseY), r, steamPaint);
        canvas.drawCircle(Offset(swayX + 5, riseY - 2), r * 0.78, steamPaint);
        canvas.drawCircle(Offset(swayX, riseY), r, borderPaint);
      } else {
        // Golden 4-point bakery sparkle
        final sparklePaint = Paint()
          ..color = KitchenColors.honeyMustard.withValues(alpha: 0.9 * opacity);
        final s = 4.5 + math.sin(p * math.pi) * 2.5;
        final star = Path()
          ..moveTo(swayX, riseY - s)
          ..quadraticBezierTo(swayX, riseY, swayX + s, riseY)
          ..quadraticBezierTo(swayX, riseY, swayX, riseY + s)
          ..quadraticBezierTo(swayX, riseY, swayX - s, riseY)
          ..quadraticBezierTo(swayX, riseY, swayX, riseY - s)
          ..close();
        canvas.drawPath(star, sparklePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StirringBowlPainter oldDelegate) {
    return oldDelegate.t != t;
  }
}
