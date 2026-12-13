/// Final Output Card ("Plated & Ready!") with decorative oven timer & bakery seal.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../models/gauss_seidel_models.dart';
import '../theme/kitchen_theme.dart';
import 'bakery_decorations.dart';

class PlatedResultCard extends StatelessWidget {
  final GaussSeidelResult result;

  const PlatedResultCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final isConverged = result.isConverged;
    final lastError =
        result.iterations.isNotEmpty ? result.iterations.last.maxError : null;

    final badgeColor =
        isConverged ? KitchenColors.sageGreen : KitchenColors.honeyMustard;
    final badgeBg =
        isConverged ? KitchenColors.sageSoft : KitchenColors.honeySoft;
    final statusText = switch (result.status) {
      SolverStatus.converged => 'Freshly Baked (All Eₐ,ᵢ ≤ ${result.tolerance})',
      SolverStatus.maxIterationsReached => 'Max iterations reached',
      SolverStatus.diverged => 'Diverged before completion',
      SolverStatus.zeroDiagonalError => 'Halted (Zero Diagonal)',
    };

    return RecipeCardContainer(
      badgeLabel: isConverged
          ? 'Baked in ${result.totalIterations} Simmer Rounds'
          : 'Kitchen Tasting Summary',
      badgeIcon:
          isConverged ? Icons.verified_outlined : Icons.hourglass_bottom_rounded,
      badgeColor:
          isConverged ? KitchenColors.sageGreen : const Color(0xFF9F640F),
      badgeBackground: badgeBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 14,
            runSpacing: 12,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isConverged
                        ? Icons.restaurant_rounded
                        : Icons.hourglass_bottom_rounded,
                    color: isConverged
                        ? KitchenColors.sageGreen
                        : KitchenColors.terracotta,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isConverged ? 'Plated & Ready!' : 'Latest Kitchen Tasting',
                    style: KitchenTheme.sectionTitle(size: 21),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: badgeColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  statusText,
                  style: KitchenTheme.labelStyle(
                    size: 12,
                    weight: FontWeight.w700,
                    color: isConverged
                        ? KitchenColors.sageGreen
                        : const Color(0xFF9F640F),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Oven Timer / Bakery Seal + Summary Stats
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _OvenTimerSeal(
                rounds: result.totalIterations,
                maxRounds: result.maxIterations,
                isConverged: isConverged,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _StatChip(
                      label: 'Simmer Rounds',
                      value: '${result.totalIterations} / ${result.maxIterations}',
                    ),
                    if (lastError != null)
                      _StatChip(
                        label: 'Final Max Eₐ',
                        value: KitchenTheme.formatNumber(lastError, decimals: 6),
                      ),
                    _StatChip(
                      label: 'Target Eₐ',
                      value: '≤ ${result.tolerance}',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const CulinaryDivider(icon: Icons.bakery_dining_rounded),
          Text(
            isConverged
                ? 'Final Seasoned Solution Vector (x):'
                : 'Last Recorded Estimates (not converged):',
            style: KitchenTheme.labelStyle(
              size: 13,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: List.generate(result.finalSolution.length, (i) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isConverged
                      ? KitchenColors.sageSoft.withValues(alpha: 0.75)
                      : KitchenColors.warmCream,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isConverged
                        ? KitchenColors.sageGreen.withValues(alpha: 0.35)
                        : KitchenColors.warmBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'x${_subscript(i + 1)}',
                      style: KitchenTheme.labelStyle(
                        size: 12,
                        weight: FontWeight.w700,
                        color: isConverged
                            ? KitchenColors.sageGreen
                            : KitchenColors.roastedCocoa,
                      ),
                    ),
                    const SizedBox(height: 2),
                    SelectableText(
                      KitchenTheme.formatNumber(
                        result.finalSolution[i],
                        decimals: 6,
                      ),
                      style: KitchenTheme.monoStyle(
                        size: 16,
                        weight: FontWeight.w700,
                        color: KitchenColors.espresso,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  static String _subscript(int index) {
    const subs = ['₀', '₁', '₂', '₃', '₄', '₅', '₆', '₇', '₈', '₉'];
    return index
        .toString()
        .split('')
        .map((ch) => subs[int.parse(ch)])
        .join();
  }
}

class _OvenTimerSeal extends StatelessWidget {
  final int rounds;
  final int maxRounds;
  final bool isConverged;

  const _OvenTimerSeal({
    required this.rounds,
    required this.maxRounds,
    required this.isConverged,
  });

  @override
  Widget build(BuildContext context) {
    final progress = maxRounds > 0 ? (rounds / maxRounds).clamp(0.0, 1.0) : 0.0;
    final accent =
        isConverged ? KitchenColors.sageGreen : KitchenColors.terracotta;
    final bg =
        isConverged ? KitchenColors.sageSoft : KitchenColors.terracottaSoft;

    return SizedBox(
      width: 82,
      height: 82,
      child: CustomPaint(
        painter: _OvenDialPainter(
          progress: progress,
          activeColor: accent,
          trackColor: KitchenColors.warmBorder,
        ),
        child: Center(
          child: Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: bg,
              shape: BoxShape.circle,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.timer_outlined, size: 15, color: accent),
                Text(
                  '$rounds',
                  style: KitchenTheme.monoStyle(
                    size: 16,
                    weight: FontWeight.w700,
                    color: KitchenColors.espresso,
                  ),
                ),
                Text(
                  rounds == 1 ? 'round' : 'rounds',
                  style: KitchenTheme.labelStyle(
                    size: 9.5,
                    weight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OvenDialPainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;

  _OvenDialPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 4;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _OvenDialPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor;
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: KitchenColors.warmCream,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: KitchenColors.warmBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: KitchenTheme.labelStyle(size: 12.5),
          ),
          Text(
            value,
            style: KitchenTheme.monoStyle(
              size: 12.5,
              weight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
