/// Step-by-Step Iteration Table ("Tasting Notes") showing x_i and E_{a,i}.
library;

import 'package:material_ui/material_ui.dart';

import '../../models/gauss_seidel_models.dart';
import '../theme/kitchen_theme.dart';
import 'bakery_decorations.dart';

class TastingNotesTable extends StatefulWidget {
  final GaussSeidelResult result;

  const TastingNotesTable({super.key, required this.result});

  @override
  State<TastingNotesTable> createState() => _TastingNotesTableState();
}

class _TastingNotesTableState extends State<TastingNotesTable> {
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iterations = widget.result.iterations;
    final n = widget.result.finalSolution.length;

    return RecipeCardContainer(
      badgeLabel: 'Batch Ledger · All Eₐ,ᵢ ≤ ${widget.result.tolerance}',
      badgeIcon: Icons.receipt_long_rounded,
      badgeColor: KitchenColors.terracotta,
      badgeBackground: KitchenColors.terracottaSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.receipt_long_rounded,
                color: KitchenColors.terracotta,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tasting Notes (Step-by-Step Iterations)',
                  style: KitchenTheme.sectionTitle(size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Individual absolute change Eₐ,ᵢ = |xᵢ⁽ᵏ⁾ − xᵢ⁽ᵏ⁻¹⁾|. A green check marks variables with Eₐ,ᵢ ≤ ${widget.result.tolerance}.',
            style: KitchenTheme.labelStyle(size: 12.5),
          ),
          const SizedBox(height: 14),
          if (iterations.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No iterations recorded for this run.',
                style: KitchenTheme.labelStyle(size: 13.5),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: KitchenColors.warmBorder),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 400),
                  child: Scrollbar(
                    controller: _verticalController,
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      controller: _verticalController,
                      scrollDirection: Axis.vertical,
                      child: Scrollbar(
                        controller: _horizontalController,
                        thumbVisibility: true,
                        notificationPredicate: (notif) => notif.depth == 1,
                        child: SingleChildScrollView(
                          controller: _horizontalController,
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(
                              KitchenColors.parchmentTint,
                            ),
                            dataRowMinHeight: 42,
                            dataRowMaxHeight: 46,
                            columnSpacing: 22,
                            horizontalMargin: 16,
                            columns: [
                              DataColumn(
                                label: Text(
                                  'Round (k)',
                                  style: KitchenTheme.labelStyle(
                                    size: 12.5,
                                    weight: FontWeight.w700,
                                    color: KitchenColors.espresso,
                                  ),
                                ),
                              ),
                              for (var i = 0; i < n; i++) ...[
                                DataColumn(
                                  numeric: true,
                                  label: Text(
                                    'x${_subscript(i + 1)}',
                                    style: KitchenTheme.monoStyle(
                                      size: 12.5,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                DataColumn(
                                  numeric: true,
                                  label: Text(
                                    'Eₐ,${_subscript(i + 1)}',
                                    style: KitchenTheme.monoStyle(
                                      size: 12.5,
                                      weight: FontWeight.w700,
                                      color: KitchenColors.terracotta,
                                    ),
                                  ),
                                ),
                              ],
                              DataColumn(
                                numeric: true,
                                label: Text(
                                  'Max Eₐ',
                                  style: KitchenTheme.labelStyle(
                                    size: 12.5,
                                    weight: FontWeight.w700,
                                    color: KitchenColors.terracotta,
                                  ),
                                ),
                              ),
                            ],
                            rows: iterations.map((record) {
                              final isConvergedRow = record.convergedHere;
                              return DataRow(
                                color: WidgetStateProperty.all(
                                  isConvergedRow
                                      ? KitchenColors.sageSoft
                                      : Colors.transparent,
                                ),
                                cells: [
                                  DataCell(
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '${record.iteration}',
                                          style: KitchenTheme.monoStyle(
                                            size: 12.5,
                                            weight: isConvergedRow
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: isConvergedRow
                                                ? KitchenColors.sageGreen
                                                : KitchenColors.espresso,
                                          ),
                                        ),
                                        if (isConvergedRow) ...[
                                          const SizedBox(width: 6),
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            size: 16,
                                            color: KitchenColors.sageGreen,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  for (var i = 0; i < n; i++) ...[
                                    DataCell(
                                      Text(
                                        KitchenTheme.formatNumber(
                                          record.values[i],
                                          decimals: 6,
                                        ),
                                        style: KitchenTheme.monoStyle(
                                          size: 12.5,
                                          weight: isConvergedRow
                                              ? FontWeight.w700
                                              : FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (record.variableConverged[i]) ...[
                                            const Icon(
                                              Icons.check_circle_outline_rounded,
                                              size: 14,
                                              color: KitchenColors.sageGreen,
                                            ),
                                            const SizedBox(width: 4),
                                          ],
                                          Text(
                                            KitchenTheme.formatNumber(
                                              record.variableErrors[i],
                                              decimals: 6,
                                            ),
                                            style: KitchenTheme.monoStyle(
                                              size: 12.5,
                                              weight: record.variableConverged[i]
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: record.variableConverged[i]
                                                  ? KitchenColors.sageGreen
                                                  : KitchenColors.roastedCocoa,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  DataCell(
                                    Text(
                                      KitchenTheme.formatNumber(
                                        record.maxError,
                                        decimals: 6,
                                      ),
                                      style: KitchenTheme.monoStyle(
                                        size: 12.5,
                                        weight: FontWeight.w700,
                                        color: isConvergedRow
                                            ? KitchenColors.sageGreen
                                            : KitchenColors.terracotta,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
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
