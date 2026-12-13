/// Matrix Input Grid & Prep Controls ("Dry & Wet Ingredients" & "Oven Settings").
library;

import 'package:material_ui/material_ui.dart';

import '../theme/kitchen_theme.dart';
import 'bakery_decorations.dart';

class MatrixInputGrid extends StatelessWidget {
  final int size;
  final List<List<TextEditingController>> matrixAControllers;
  final List<TextEditingController> vectorBControllers;
  final List<TextEditingController> initialGuessControllers;
  final TextEditingController toleranceController;
  final TextEditingController maxIterationsController;
  final Set<String> invalidFieldKeys;
  final bool isSimmering;
  final ValueChanged<int> onSizeChanged;
  final VoidCallback onStartSimmering;
  final VoidCallback onWhipUpRandomRecipe;
  final VoidCallback onClearCounter;
  final VoidCallback onFieldChanged;

  const MatrixInputGrid({
    super.key,
    required this.size,
    required this.matrixAControllers,
    required this.vectorBControllers,
    required this.initialGuessControllers,
    required this.toleranceController,
    required this.maxIterationsController,
    required this.invalidFieldKeys,
    this.isSimmering = false,
    required this.onSizeChanged,
    required this.onStartSimmering,
    required this.onWhipUpRandomRecipe,
    required this.onClearCounter,
    required this.onFieldChanged,
  });

  @override
  Widget build(BuildContext context) {
    final displayTol = toleranceController.text.trim().isEmpty
        ? '0.0001'
        : toleranceController.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Recipe Card 1: Batch Size + Dry & Wet Ingredients (A & b)
        RecipeCardContainer(
          badgeLabel: 'Dry & Wet Ingredients (A & b)',
          badgeIcon: Icons.egg_alt_outlined,
          badgeColor: KitchenColors.terracotta,
          badgeBackground: KitchenColors.terracottaSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 12,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.grid_on_rounded,
                            color: KitchenColors.terracotta,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'The Ingredients (A & b)',
                            style: KitchenTheme.sectionTitle(size: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Enter coefficients aᵢⱼ and right-hand constants bᵢ for Ax = b.',
                        style: KitchenTheme.labelStyle(size: 12.5),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Batch Size (n × n)',
                        style: KitchenTheme.labelStyle(
                          size: 12,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(value: 2, label: Text('2×2')),
                          ButtonSegment(value: 3, label: Text('3×3')),
                          ButtonSegment(value: 4, label: Text('4×4')),
                          ButtonSegment(value: 5, label: Text('5×5')),
                        ],
                        selected: {size},
                        showSelectedIcon: false,
                        style: ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          backgroundColor:
                              WidgetStateProperty.resolveWith((states) {
                            if (states.contains(WidgetState.selected)) {
                              return KitchenColors.terracotta;
                            }
                            return KitchenColors.warmCream;
                          }),
                          foregroundColor:
                              WidgetStateProperty.resolveWith((states) {
                            if (states.contains(WidgetState.selected)) {
                              return Colors.white;
                            }
                            return KitchenColors.espresso;
                          }),
                        ),
                        onSelectionChanged: (newSet) {
                          onSizeChanged(newSet.first);
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: 34),
                        for (var j = 0; j < size; j++)
                          Container(
                            width: 84,
                            margin: const EdgeInsets.only(right: 8),
                            alignment: Alignment.center,
                            child: Text(
                              'x${_subscript(j + 1)}',
                              style: KitchenTheme.monoStyle(
                                size: 12.5,
                                weight: FontWeight.w700,
                                color: KitchenColors.roastedCocoa,
                              ),
                            ),
                          ),
                        const SizedBox(width: 24),
                        Container(
                          width: 88,
                          alignment: Alignment.center,
                          child: Text(
                            'b',
                            style: KitchenTheme.monoStyle(
                              size: 13,
                              weight: FontWeight.w700,
                              color: KitchenColors.terracotta,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (var i = 0; i < size; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 34,
                              child: Text(
                                'R${i + 1}',
                                style: KitchenTheme.monoStyle(
                                  size: 12,
                                  weight: FontWeight.w600,
                                  color: KitchenColors.roastedCocoa,
                                ),
                              ),
                            ),
                            for (var j = 0; j < size; j++)
                              Container(
                                width: 84,
                                margin: const EdgeInsets.only(right: 8),
                                child: _NumericCell(
                                  controller: matrixAControllers[i][j],
                                  isDiagonal: i == j,
                                  isInvalid:
                                      invalidFieldKeys.contains('a_${i}_$j'),
                                  hintText: i == j ? 'a${i + 1}${j + 1}*' : '0',
                                  onChanged: onFieldChanged,
                                ),
                              ),
                            SizedBox(
                              width: 24,
                              child: Center(
                                child: Text(
                                  '=',
                                  style: KitchenTheme.monoStyle(
                                    size: 15,
                                    weight: FontWeight.w700,
                                    color: KitchenColors.roastedCocoa,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 88,
                              child: _NumericCell(
                                controller: vectorBControllers[i],
                                isAccentB: true,
                                isInvalid: invalidFieldKeys.contains('b_$i'),
                                hintText: 'b${i + 1}',
                                onChanged: onFieldChanged,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '* Shaded diagonal cells (aᵢᵢ) must be non-zero.',
                style: KitchenTheme.labelStyle(
                  size: 11.5,
                  color: KitchenColors.roastedCocoa,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Recipe Card 2: Oven Settings & Prep Threshold
        RecipeCardContainer(
          badgeLabel: 'Oven Settings (Tolerance ≤ $displayTol)',
          badgeIcon: Icons.microwave_outlined,
          badgeColor: KitchenColors.sageGreen,
          badgeBackground: KitchenColors.sageSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.tune_rounded,
                    color: KitchenColors.sageGreen,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Prep & Taste Threshold',
                    style: KitchenTheme.sectionTitle(size: 19),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Initial Guesses x⁽⁰⁾',
                style: KitchenTheme.labelStyle(
                  size: 12.5,
                  weight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(size, (i) {
                  return SizedBox(
                    width: 112,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'x${_subscript(i + 1)}⁽⁰⁾',
                          style: KitchenTheme.monoStyle(
                            size: 11.5,
                            weight: FontWeight.w600,
                            color: KitchenColors.roastedCocoa,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _NumericCell(
                          controller: initialGuessControllers[i],
                          isInvalid: invalidFieldKeys.contains('x0_$i'),
                          hintText: '0',
                          onChanged: onFieldChanged,
                        ),
                      ],
                    ),
                  );
                }),
              ),
              const CulinaryDivider(icon: Icons.timer_outlined),
              Wrap(
                spacing: 16,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 210,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Stopping Tolerance (Eₐ ≤)',
                          style: KitchenTheme.labelStyle(
                            size: 12.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _NumericCell(
                          controller: toleranceController,
                          isInvalid: invalidFieldKeys.contains('tolerance'),
                          hintText: '0.0001',
                          onChanged: onFieldChanged,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 170,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Max Iterations',
                          style: KitchenTheme.labelStyle(
                            size: 12.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _NumericCell(
                          controller: maxIterationsController,
                          isInvalid: invalidFieldKeys.contains('maxIter'),
                          hintText: '25',
                          onChanged: onFieldChanged,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ElevatedButton.icon(
                    onPressed: isSimmering ? null : onStartSimmering,
                    icon: const Icon(Icons.soup_kitchen_rounded, size: 20),
                    label: Text(isSimmering ? 'Simmering...' : 'Start Simmering'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: onWhipUpRandomRecipe,
                    icon: const Icon(Icons.shuffle_rounded, size: 19),
                    label: const Text('Whip Up Random Recipe'),
                    style: FilledButton.styleFrom(
                      backgroundColor: KitchenColors.sageSoft,
                      foregroundColor: KitchenColors.sageGreen,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: KitchenColors.sageGreen.withValues(alpha: 0.35),
                        ),
                      ),
                      textStyle: KitchenTheme.labelStyle(
                        size: 14,
                        weight: FontWeight.w700,
                        color: KitchenColors.sageGreen,
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: onClearCounter,
                    icon: const Icon(Icons.cleaning_services_outlined, size: 18),
                    label: const Text('Clear Counter'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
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

class _NumericCell extends StatelessWidget {
  final TextEditingController controller;
  final bool isDiagonal;
  final bool isAccentB;
  final bool isInvalid;
  final String hintText;
  final VoidCallback onChanged;

  const _NumericCell({
    required this.controller,
    this.isDiagonal = false,
    this.isAccentB = false,
    required this.isInvalid,
    required this.hintText,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    Color fillColor = KitchenColors.warmCream.withValues(alpha: 0.55);
    if (isInvalid) {
      fillColor = KitchenColors.chiliSoft;
    } else if (isDiagonal) {
      fillColor = KitchenColors.terracottaSoft.withValues(alpha: 0.7);
    } else if (isAccentB) {
      fillColor = KitchenColors.parchmentTint;
    }

    final borderSide = isInvalid
        ? const BorderSide(color: KitchenColors.chiliRed, width: 1.8)
        : const BorderSide(color: KitchenColors.warmBorder, width: 1.1);

    return TextField(
      controller: controller,
      onChanged: (_) => onChanged(),
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      textAlign: TextAlign.center,
      style: KitchenTheme.monoStyle(
        size: 13.5,
        weight: isDiagonal ? FontWeight.w700 : FontWeight.w500,
        color: isInvalid ? KitchenColors.chiliRed : KitchenColors.espresso,
      ),
      decoration: InputDecoration(
        isDense: true,
        hintText: hintText,
        hintStyle: KitchenTheme.monoStyle(
          size: 12.5,
          color: KitchenColors.roastedCocoa.withValues(alpha: 0.5),
        ),
        filled: true,
        fillColor: fillColor,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: borderSide,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: isInvalid ? KitchenColors.chiliRed : KitchenColors.terracotta,
            width: 1.8,
          ),
        ),
      ),
    );
  }
}
