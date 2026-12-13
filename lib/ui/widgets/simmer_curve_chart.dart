/// Visual Convergence Graph ("The Simmer Curve") using fl_chart (decimal E_a).
library;

import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/gauss_seidel_models.dart';
import '../theme/kitchen_theme.dart';
import 'bakery_decorations.dart';

class SimmerCurveChart extends StatelessWidget {
  final GaussSeidelResult result;

  const SimmerCurveChart({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final iterations = result.iterations;
    final tolerance = result.tolerance;

    return RecipeCardContainer(
      badgeLabel: 'Oven Telemetry · Decimal Eₐ Convergence',
      badgeIcon: Icons.show_chart_rounded,
      badgeColor: KitchenColors.terracotta,
      badgeBackground: KitchenColors.terracottaSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.show_chart_rounded,
                    color: KitchenColors.terracotta,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'The Simmer Curve (Error Convergence)',
                    style: KitchenTheme.sectionTitle(size: 20),
                  ),
                ],
              ),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  const _LegendItem(
                    color: KitchenColors.terracotta,
                    label: 'Max Error Eₐ',
                    isDashed: false,
                  ),
                  _LegendItem(
                    color: KitchenColors.sageGreen,
                    label: 'Target Eₐ ≤ $tolerance',
                    isDashed: true,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Hover over points to inspect Max Eₐ and each individual variable error Eₐ,ᵢ.',
            style: KitchenTheme.labelStyle(size: 12.5),
          ),
          const SizedBox(height: 20),
          if (iterations.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No chart data available for this run.',
                style: KitchenTheme.labelStyle(size: 13.5),
              ),
            )
          else
            SizedBox(
              height: 290,
              child: _buildChart(iterations, tolerance),
            ),
        ],
      ),
    );
  }

  Widget _buildChart(List<IterationRecord> iterations, double tolerance) {
    final spots = iterations
        .map((r) => FlSpot(r.iteration.toDouble(), r.maxError))
        .toList();

    final maxErr = iterations
        .map((r) => r.maxError)
        .fold<double>(0.0, math.max);

    final rawMaxY = math.max(maxErr, tolerance * 1.3);
    final maxY = rawMaxY <= 0 ? 1.0 : rawMaxY * 1.12;
    final yInterval = math.max(maxY / 5.0, 0.00001);

    const minX = 1.0;
    final maxX = math.max(2.0, iterations.length.toDouble());
    final xInterval = iterations.length <= 10
        ? 1.0
        : (iterations.length / 6.0).ceilToDouble();

    return LineChart(
      LineChartData(
        minX: minX,
        maxX: maxX,
        minY: 0.0,
        maxY: maxY,
        clipData: const FlClipData.all(),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: yInterval,
          verticalInterval: xInterval,
          getDrawingHorizontalLine: (value) => FlLine(
            color: KitchenColors.warmBorder.withValues(alpha: 0.8),
            strokeWidth: 1,
          ),
          getDrawingVerticalLine: (value) => FlLine(
            color: KitchenColors.warmBorder.withValues(alpha: 0.55),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: const Border(
            left: BorderSide(color: KitchenColors.warmBorder, width: 1.3),
            bottom: BorderSide(color: KitchenColors.warmBorder, width: 1.3),
            top: BorderSide.none,
            right: BorderSide.none,
          ),
        ),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: tolerance,
              color: KitchenColors.sageGreen,
              strokeWidth: 2,
              dashArray: [7, 5],
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.topRight,
                padding: const EdgeInsets.only(right: 6, bottom: 4),
                style: KitchenTheme.monoStyle(
                  size: 11,
                  weight: FontWeight.w700,
                  color: KitchenColors.sageGreen,
                ),
                labelResolver: (line) => 'Target ≤ $tolerance',
              ),
            ),
          ],
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            axisNameWidget: Text(
              'Iteration Round (k)',
              style: KitchenTheme.labelStyle(
                size: 12,
                weight: FontWeight.w700,
              ),
            ),
            axisNameSize: 24,
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: xInterval,
              getTitlesWidget: (value, meta) {
                if (value % 1 != 0) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  space: 6,
                  child: Text(
                    '${value.toInt()}',
                    style: KitchenTheme.monoStyle(
                      size: 11.5,
                      color: KitchenColors.roastedCocoa,
                    ),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            axisNameWidget: Text(
              'Max Error Eₐ',
              style: KitchenTheme.labelStyle(
                size: 12,
                weight: FontWeight.w700,
              ),
            ),
            axisNameSize: 24,
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 66,
              interval: yInterval,
              getTitlesWidget: (value, meta) {
                final absVal = value.abs();
                final String text;
                if (absVal >= 100) {
                  text = value.toStringAsFixed(0);
                } else if (absVal >= 10) {
                  text = value.toStringAsFixed(1);
                } else if (absVal >= 1) {
                  text = value.toStringAsFixed(2);
                } else if (absVal == 0) {
                  text = '0';
                } else {
                  text = value.toStringAsFixed(4);
                }
                return SideTitleWidget(
                  meta: meta,
                  space: 6,
                  child: Text(
                    text,
                    style: KitchenTheme.monoStyle(
                      size: 11,
                      color: KitchenColors.roastedCocoa,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          enabled: true,
          handleBuiltInTouches: true,
          touchTooltipData: LineTouchTooltipData(
            tooltipBorderRadius: BorderRadius.circular(10),
            getTooltipColor: (touchedSpot) => KitchenColors.espresso,
            tooltipPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final index = spot.spotIndex;
                final record = iterations[index];
                final maxErrFormatted =
                    KitchenTheme.formatNumber(record.maxError, decimals: 6);
                final buffer = StringBuffer()
                  ..writeln('Round ${record.iteration}')
                  ..write('Max Eₐ = $maxErrFormatted');
                for (var i = 0; i < record.variableErrors.length; i++) {
                  final mark = record.variableConverged[i] ? ' ✓' : '';
                  final errText = KitchenTheme.formatNumber(
                    record.variableErrors[i],
                    decimals: 6,
                  );
                  buffer.write('\nEₐ,${i + 1} = $errText$mark');
                }
                return LineTooltipItem(
                  buffer.toString(),
                  KitchenTheme.monoStyle(
                    size: 11.5,
                    weight: FontWeight.w600,
                    color: Colors.white,
                  ),
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: false,
            color: KitchenColors.terracotta,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                final record = iterations[index];
                return FlDotCirclePainter(
                  radius: record.convergedHere ? 5.5 : 4.0,
                  color: record.convergedHere
                      ? KitchenColors.sageGreen
                      : KitchenColors.terracotta,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: KitchenColors.terracotta.withValues(alpha: 0.11),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool isDashed;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.isDashed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 3,
          decoration: BoxDecoration(
            color: isDashed ? Colors.transparent : color,
            border: isDashed
                ? Border(
                    bottom: BorderSide(
                      color: color,
                      width: 2.5,
                    ),
                  )
                : null,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: KitchenTheme.labelStyle(
            size: 12,
            weight: FontWeight.w600,
            color: KitchenColors.espresso,
          ),
        ),
      ],
    );
  }
}
