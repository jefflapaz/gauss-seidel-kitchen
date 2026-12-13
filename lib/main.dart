/// Gauss-Seidel Kitchen — Flutter Web entry point and responsive layout shell.
library;

import 'package:material_ui/material_ui.dart';

import 'logic/gauss_seidel_solver.dart';
import 'models/gauss_seidel_models.dart';
import 'ui/theme/kitchen_theme.dart';
import 'ui/widgets/bakery_decorations.dart';
import 'ui/widgets/kitchen_alerts.dart';
import 'ui/widgets/matrix_input_grid.dart';
import 'ui/widgets/plated_result_card.dart';
import 'ui/widgets/simmer_curve_chart.dart';
import 'ui/widgets/simmering_loader.dart';
import 'ui/widgets/tasting_notes_table.dart';

void main() {
  runApp(const GaussSeidelKitchenApp());
}

class GaussSeidelKitchenApp extends StatelessWidget {
  const GaussSeidelKitchenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gauss-Seidel Kitchen — Let It Simmer',
      debugShowCheckedModeBanner: false,
      theme: KitchenTheme.buildTheme(),
      home: const KitchenHomePage(),
    );
  }
}

class KitchenHomePage extends StatefulWidget {
  const KitchenHomePage({super.key});

  @override
  State<KitchenHomePage> createState() => _KitchenHomePageState();
}

class _KitchenHomePageState extends State<KitchenHomePage> {
  static const int _maxSupportedSize = 5;

  int _size = 3;
  KitchenStatus _kitchenStatus = KitchenStatus.preheating;
  bool _isSimmering = false;
  int _simmerRunId = 0;
  double _activeTolerance = GaussSeidelSolver.defaultTolerance;

  final GlobalKey _resultsSectionKey = GlobalKey();

  late final List<List<TextEditingController>> _matrixAControllers;
  late final List<TextEditingController> _vectorBControllers;
  late final List<TextEditingController> _initialGuessControllers;
  late final TextEditingController _toleranceController;
  late final TextEditingController _maxIterationsController;

  Set<String> _invalidFieldKeys = {};
  String? _validationError;
  GaussSeidelResult? _result;

  @override
  void initState() {
    super.initState();
    _matrixAControllers = List.generate(
      _maxSupportedSize,
      (_) => List.generate(
        _maxSupportedSize,
        (_) => TextEditingController(text: '0'),
      ),
    );
    _vectorBControllers = List.generate(
      _maxSupportedSize,
      (_) => TextEditingController(text: '0'),
    );
    _initialGuessControllers = List.generate(
      _maxSupportedSize,
      (_) => TextEditingController(text: '0'),
    );
    _toleranceController = TextEditingController(
      text: '${GaussSeidelSolver.defaultTolerance}',
    );
    _maxIterationsController = TextEditingController(
      text: '${GaussSeidelSolver.defaultMaxIterations}',
    );

    // Populate initial counter with a guaranteed-convergent 3x3 recipe.
    _populateRandomRecipe(updateState: false);
  }

  @override
  void dispose() {
    for (final row in _matrixAControllers) {
      for (final ctrl in row) {
        ctrl.dispose();
      }
    }
    for (final ctrl in _vectorBControllers) {
      ctrl.dispose();
    }
    for (final ctrl in _initialGuessControllers) {
      ctrl.dispose();
    }
    _toleranceController.dispose();
    _maxIterationsController.dispose();
    super.dispose();
  }

  void _populateRandomRecipe({bool updateState = true}) {
    final generated = GaussSeidelSolver.generateRandomRecipe(_size);

    void apply() {
      _simmerRunId++;
      _isSimmering = false;
      _invalidFieldKeys = {};
      _validationError = null;
      _result = null;
      _kitchenStatus = KitchenStatus.preheating;

      for (var i = 0; i < _maxSupportedSize; i++) {
        for (var j = 0; j < _maxSupportedSize; j++) {
          if (i < _size && j < _size) {
            _matrixAControllers[i][j].text = '${generated.matrixA[i][j]}';
          } else {
            _matrixAControllers[i][j].text = i == j ? '1' : '0';
          }
        }
        if (i < _size) {
          _vectorBControllers[i].text = '${generated.vectorB[i]}';
          _initialGuessControllers[i].text = '${generated.initialGuess[i]}';
        } else {
          _vectorBControllers[i].text = '0';
          _initialGuessControllers[i].text = '0';
        }
      }
    }

    if (updateState) {
      setState(apply);
    } else {
      apply();
    }
  }

  void _handleSizeChange(int newSize) {
    if (newSize == _size) return;
    setState(() {
      for (var i = 0; i < newSize; i++) {
        for (var j = 0; j < newSize; j++) {
          if (_matrixAControllers[i][j].text.trim().isEmpty) {
            _matrixAControllers[i][j].text = i == j ? '1' : '0';
          }
        }
        if (_vectorBControllers[i].text.trim().isEmpty) {
          _vectorBControllers[i].text = '0';
        }
        if (_initialGuessControllers[i].text.trim().isEmpty) {
          _initialGuessControllers[i].text = '0';
        }
      }
      _size = newSize;
      _simmerRunId++;
      _isSimmering = false;
      _invalidFieldKeys = {};
      _validationError = null;
      _result = null;
      _kitchenStatus = KitchenStatus.preheating;
    });
  }

  void _handleFieldChanged() {
    setState(() {
      _simmerRunId++;
      _isSimmering = false;
      _invalidFieldKeys = {};
      _validationError = null;
      _kitchenStatus = KitchenStatus.preheating;
    });
  }

  void _clearCounter() {
    setState(() {
      _simmerRunId++;
      _isSimmering = false;
      _invalidFieldKeys = {};
      _validationError = null;
      _result = null;
      _kitchenStatus = KitchenStatus.preheating;

      for (var i = 0; i < _maxSupportedSize; i++) {
        for (var j = 0; j < _maxSupportedSize; j++) {
          _matrixAControllers[i][j].clear();
        }
        _vectorBControllers[i].clear();
        _initialGuessControllers[i].text = '0';
      }
      _toleranceController.text = '${GaussSeidelSolver.defaultTolerance}';
      _maxIterationsController.text =
          '${GaussSeidelSolver.defaultMaxIterations}';
    });
  }

  Future<void> _startSimmering() async {
    if (_isSimmering) return;

    final rawA = List.generate(
      _size,
      (i) => List.generate(_size, (j) => _matrixAControllers[i][j].text),
    );
    final rawB = List.generate(_size, (i) => _vectorBControllers[i].text);
    final rawX0 = List.generate(_size, (i) => _initialGuessControllers[i].text);

    final validation = GaussSeidelSolver.validateAndParseInputs(
      size: _size,
      rawMatrixA: rawA,
      rawVectorB: rawB,
      rawInitialGuess: rawX0,
      rawTolerance: _toleranceController.text,
      rawMaxIterations: _maxIterationsController.text,
    );

    if (!validation.isValid || validation.parsedInput == null) {
      setState(() {
        _invalidFieldKeys = validation.invalidFieldKeys;
        _validationError = validation.errorMessage;
        _result = null;
        _isSimmering = false;
        _kitchenStatus = KitchenStatus.kitchenFire;
      });
      return;
    }

    // Compute upfront so zero-diagonal errors halt immediately without stirring.
    final parsedInput = validation.parsedInput!;
    final result = GaussSeidelSolver.solve(parsedInput);
    if (result.status == SolverStatus.zeroDiagonalError) {
      setState(() {
        _invalidFieldKeys = {};
        _validationError = null;
        _result = result;
        _isSimmering = false;
        _kitchenStatus = KitchenStatus.kitchenFire;
      });
      return;
    }

    final runId = ++_simmerRunId;
    setState(() {
      _invalidFieldKeys = {};
      _validationError = null;
      _result = null;
      _isSimmering = true;
      _activeTolerance = parsedInput.tolerance;
      _kitchenStatus = KitchenStatus.simmering;
    });

    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted || runId != _simmerRunId) return;

    final nextStatus = switch (result.status) {
      SolverStatus.converged => KitchenStatus.freshOutOfOven,
      SolverStatus.maxIterationsReached ||
      SolverStatus.diverged =>
        KitchenStatus.overcooked,
      SolverStatus.zeroDiagonalError => KitchenStatus.kitchenFire,
    };

    setState(() {
      _isSimmering = false;
      _result = result;
      _kitchenStatus = nextStatus;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final targetContext = _resultsSectionKey.currentContext;
      if (targetContext != null) {
        Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          alignment: 0.05,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          BakeryAwningHeader(kitchenStatus: _kitchenStatus),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1380),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 1040;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ..._buildAlertBanners(),
                          if (isWide)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 5, child: _buildInputColumn()),
                                const SizedBox(width: 20),
                                Expanded(flex: 7, child: _buildOutputColumn()),
                              ],
                            )
                          else ...[
                            _buildInputColumn(),
                            const SizedBox(height: 20),
                            _buildOutputColumn(),
                          ],
                          const SizedBox(height: 28),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildAlertBanners() {
    final banners = <Widget>[];

    if (_validationError != null) {
      banners.add(
        KitchenAlertBanner(
          severity: KitchenAlertSeverity.error,
          title: 'Prep Check Failed',
          message: _validationError!,
        ),
      );
      banners.add(const SizedBox(height: 16));
      return banners;
    }

    final result = _result;
    if (result == null) return banners;

    if (result.hasWarning) {
      banners.add(
        KitchenAlertBanner(
          severity: KitchenAlertSeverity.warning,
          title: 'Diagonal Dominance Check',
          message: result.warningMessage!,
        ),
      );
      banners.add(const SizedBox(height: 12));
    }

    if (result.hasError) {
      banners.add(
        KitchenAlertBanner(
          severity: KitchenAlertSeverity.error,
          title: result.status == SolverStatus.zeroDiagonalError
              ? 'Zero Diagonal Error'
              : 'Solver Halted',
          message: result.errorMessage!,
        ),
      );
      banners.add(const SizedBox(height: 16));
    } else if (banners.isNotEmpty) {
      banners.add(const SizedBox(height: 4));
    }

    return banners;
  }

  Widget _buildInputColumn() {
    return MatrixInputGrid(
      size: _size,
      matrixAControllers: _matrixAControllers,
      vectorBControllers: _vectorBControllers,
      initialGuessControllers: _initialGuessControllers,
      toleranceController: _toleranceController,
      maxIterationsController: _maxIterationsController,
      invalidFieldKeys: _invalidFieldKeys,
      isSimmering: _isSimmering,
      onSizeChanged: _handleSizeChange,
      onStartSimmering: _startSimmering,
      onWhipUpRandomRecipe: () => _populateRandomRecipe(),
      onClearCounter: _clearCounter,
      onFieldChanged: _handleFieldChanged,
    );
  }

  Widget _buildOutputColumn() {
    final Widget content;

    if (_isSimmering) {
      content = SimmeringLoader(
        key: const ValueKey('simmering_loader'),
        tolerance: _activeTolerance,
      );
    } else if (_result == null) {
      content = RecipeCardContainer(
        key: const ValueKey('empty_counter'),
        badgeLabel: 'Pastry Counter Ready',
        badgeIcon: Icons.bakery_dining_outlined,
        badgeColor: KitchenColors.roastedCocoa,
        badgeBackground: KitchenColors.warmCream,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: KitchenColors.warmCream,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.soup_kitchen_outlined,
                  size: 38,
                  color: KitchenColors.terracotta,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Counter is Ready to Bake!',
                style: KitchenTheme.sectionTitle(size: 20),
              ),
              const SizedBox(height: 6),
              Text(
                'Adjust your ingredients on the left, click "Whip Up Random Recipe" for a fresh strictly diagonally dominant batch, or hit "Start Simmering".',
                textAlign: TextAlign.center,
                style: KitchenTheme.labelStyle(size: 13.5),
              ),
            ],
          ),
        ),
      );
    } else if (_result!.status == SolverStatus.zeroDiagonalError) {
      content = RecipeCardContainer(
        key: const ValueKey('zero_diagonal'),
        badgeLabel: 'Kitchen Fire Alert',
        badgeIcon: Icons.local_fire_department_rounded,
        badgeColor: KitchenColors.chiliRed,
        badgeBackground: KitchenColors.chiliSoft,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
          child: Column(
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                size: 40,
                color: KitchenColors.chiliRed,
              ),
              const SizedBox(height: 12),
              Text(
                'Cannot Simmer With a Zero Diagonal',
                style: KitchenTheme.sectionTitle(size: 19),
              ),
              const SizedBox(height: 6),
              Text(
                'Swap rows or update the shaded diagonal entry so every aᵢᵢ ≠ 0, then try again.',
                textAlign: TextAlign.center,
                style: KitchenTheme.labelStyle(size: 13.5),
              ),
            ],
          ),
        ),
      );
    } else {
      final result = _result!;
      content = Column(
        key: ValueKey('results_${identityHashCode(result)}'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PlatedResultCard(result: result),
          const SizedBox(height: 16),
          SimmerCurveChart(result: result),
          const SizedBox(height: 16),
          TastingNotesTable(result: result),
        ],
      );
    }

    return Container(
      key: _resultsSectionKey,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: content,
      ),
    );
  }
}
