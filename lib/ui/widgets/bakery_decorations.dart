/// Custom bakery awning banner, recipe-card parchment frames, and dividers.
library;

import 'package:material_ui/material_ui.dart';

import '../../models/gauss_seidel_models.dart';
import '../theme/kitchen_theme.dart';

/// Top header with a terracotta-and-cream scalloped pastry-shop awning,
/// bakery icons, and live Kitchen Status pill.
class BakeryAwningHeader extends StatelessWidget {
  final KitchenStatus kitchenStatus;

  const BakeryAwningHeader({
    super.key,
    required this.kitchenStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: KitchenColors.flourWhite,
        border: Border(
          bottom: BorderSide(color: KitchenColors.warmBorder, width: 1.4),
        ),
      ),
      child: Column(
        children: [
          // Scalloped pastry-shop awning strip
          SizedBox(
            width: double.infinity,
            height: 26,
            child: CustomPaint(
              painter: _BakeryAwningPainter(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1380),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: KitchenColors.terracottaSoft,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: KitchenColors.terracotta.withValues(alpha: 0.4),
                              width: 1.3,
                            ),
                          ),
                          child: const Icon(
                            Icons.bakery_dining_rounded,
                            color: KitchenColors.terracotta,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Gauss-Seidel Kitchen',
                                      style: KitchenTheme.displayTitle(size: 27),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Icon(
                                    Icons.blender_outlined,
                                    size: 20,
                                    color: KitchenColors.roastedCocoa,
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.timer_outlined,
                                    size: 19,
                                    color: KitchenColors.roastedCocoa,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Adjusting one ingredient at a time until the math is fully baked.',
                                style: KitchenTheme.labelStyle(
                                  size: 13.5,
                                  weight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    _KitchenStatusPill(status: kitchenStatus),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BakeryAwningPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const stripeWidth = 34.0;
    const scallopRadius = stripeWidth / 2;
    final bodyHeight = size.height - 9;

    final terracottaPaint = Paint()..color = KitchenColors.terracotta;
    final creamPaint = Paint()..color = KitchenColors.warmCream;
    final trimPaint = Paint()
      ..color = KitchenColors.espresso.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    var x = 0.0;
    var index = 0;
    while (x < size.width) {
      final paint = index.isEven ? terracottaPaint : creamPaint;
      final rectWidth =
          (x + stripeWidth > size.width) ? (size.width - x) : stripeWidth;

      // Vertical awning stripe
      canvas.drawRect(
        Rect.fromLTWH(x, 0, rectWidth, bodyHeight),
        paint,
      );

      // Scallop semicircle
      final center = Offset(x + scallopRadius, bodyHeight);
      final scallopRect = Rect.fromCircle(center: center, radius: scallopRadius);
      canvas.drawArc(scallopRect, 0, 3.141592653589793, true, paint);
      canvas.drawArc(scallopRect, 0, 3.141592653589793, false, trimPaint);

      x += stripeWidth;
      index++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _KitchenStatusPill extends StatelessWidget {
  final KitchenStatus status;

  const _KitchenStatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final String label;
    final IconData icon;
    final Color bg;
    final Color fg;
    final Color border;

    switch (status) {
      case KitchenStatus.preheating:
        label = 'Kitchen Status: Preheating';
        icon = Icons.thermostat_rounded;
        bg = KitchenColors.honeySoft;
        fg = const Color(0xFF9F640F);
        border = KitchenColors.honeyMustard.withValues(alpha: 0.55);
      case KitchenStatus.simmering:
        label = 'Kitchen Status: Simmering...';
        icon = Icons.soup_kitchen_rounded;
        bg = KitchenColors.terracottaSoft;
        fg = KitchenColors.terracotta;
        border = KitchenColors.terracotta.withValues(alpha: 0.45);
      case KitchenStatus.freshOutOfOven:
        label = 'Kitchen Status: Fresh Out of the Oven!';
        icon = Icons.verified_rounded;
        bg = KitchenColors.sageSoft;
        fg = KitchenColors.sageGreen;
        border = KitchenColors.sageGreen.withValues(alpha: 0.45);
      case KitchenStatus.overcooked:
        label = 'Kitchen Status: Overcooked!';
        icon = Icons.hourglass_disabled_rounded;
        bg = KitchenColors.honeySoft;
        fg = const Color(0xFF9F640F);
        border = KitchenColors.honeyMustard.withValues(alpha: 0.6);
      case KitchenStatus.kitchenFire:
        label = 'Kitchen Status: Kitchen Fire!';
        icon = Icons.local_fire_department_rounded;
        bg = KitchenColors.chiliSoft;
        fg = KitchenColors.chiliRed;
        border = KitchenColors.chiliRed.withValues(alpha: 0.45);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border, width: 1.3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: fg),
          const SizedBox(width: 7),
          Text(
            label,
            style: KitchenTheme.labelStyle(
              size: 12.5,
              weight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Parchment-styled recipe card with subtle warm corner flourishes and optional
/// playful top section badge.
class RecipeCardContainer extends StatelessWidget {
  final Widget child;
  final String? badgeLabel;
  final IconData? badgeIcon;
  final Color badgeColor;
  final Color badgeBackground;

  const RecipeCardContainer({
    super.key,
    required this.child,
    this.badgeLabel,
    this.badgeIcon,
    this.badgeColor = KitchenColors.terracotta,
    this.badgeBackground = KitchenColors.terracottaSoft,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: KitchenColors.flourWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: KitchenColors.warmBorder, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: KitchenColors.espresso.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _RecipeCornerAccentPainter(),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (badgeLabel != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBackground,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: badgeColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (badgeIcon != null) ...[
                        Icon(badgeIcon, size: 14, color: badgeColor),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        badgeLabel!,
                        style: KitchenTheme.labelStyle(
                          size: 11.5,
                          weight: FontWeight.w700,
                          color: badgeColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _RecipeCornerAccentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final accentPaint = Paint()
      ..color = KitchenColors.terracotta.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    const inset = 9.0;
    const arm = 12.0;

    // Top-left L-flourish
    canvas.drawPath(
      Path()
        ..moveTo(inset, inset + arm)
        ..lineTo(inset, inset)
        ..lineTo(inset + arm, inset),
      accentPaint,
    );

    // Top-right L-flourish
    canvas.drawPath(
      Path()
        ..moveTo(size.width - inset - arm, inset)
        ..lineTo(size.width - inset, inset)
        ..lineTo(size.width - inset, inset + arm),
      accentPaint,
    );

    // Bottom-left L-flourish
    canvas.drawPath(
      Path()
        ..moveTo(inset, size.height - inset - arm)
        ..lineTo(inset, size.height - inset)
        ..lineTo(inset + arm, size.height - inset),
      accentPaint,
    );

    // Bottom-right L-flourish
    canvas.drawPath(
      Path()
        ..moveTo(size.width - inset - arm, size.height - inset)
        ..lineTo(size.width - inset, size.height - inset)
        ..lineTo(size.width - inset, size.height - inset - arm),
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Subtle warm culinary divider between bakery sections.
class CulinaryDivider extends StatelessWidget {
  final IconData icon;

  const CulinaryDivider({
    super.key,
    this.icon = Icons.bakery_dining_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const Expanded(
            child: Divider(
              color: KitchenColors.warmBorder,
              thickness: 1.1,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Icon(
              icon,
              size: 16,
              color: KitchenColors.roastedCocoa.withValues(alpha: 0.6),
            ),
          ),
          const Expanded(
            child: Divider(
              color: KitchenColors.warmBorder,
              thickness: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}
