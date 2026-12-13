/// Data models for the Gauss-Seidel Iterative Method solver and UI.
library;

/// Encapsulates validated numerical inputs for a Gauss-Seidel solve run.
class GaussSeidelInput {
  final int size;
  final List<List<double>> matrixA;
  final List<double> vectorB;
  final List<double> initialGuess;
  final double tolerance;
  final int maxIterations;

  const GaussSeidelInput({
    required this.size,
    required this.matrixA,
    required this.vectorB,
    required this.initialGuess,
    required this.tolerance,
    required this.maxIterations,
  });
}

/// Captures the state of a single iteration round k >= 1.
class IterationRecord {
  final int iteration;
  final List<double> values;
  final List<double> variableErrors;
  final List<bool> variableConverged;
  final double maxError;
  final bool convergedHere;

  const IterationRecord({
    required this.iteration,
    required this.values,
    required this.variableErrors,
    required this.variableConverged,
    required this.maxError,
    required this.convergedHere,
  });
}

/// Outcome classification of a Gauss-Seidel execution.
enum SolverStatus {
  converged,
  maxIterationsReached,
  zeroDiagonalError,
  diverged,
}

/// High-level kitchen header status badge state.
enum KitchenStatus {
  preheating,
  simmering,
  freshOutOfOven,
  overcooked,
  kitchenFire,
}

/// Complete output returned by the pure-Dart Gauss-Seidel engine.
class GaussSeidelResult {
  final SolverStatus status;
  final List<IterationRecord> iterations;
  final List<double> finalSolution;
  final bool isDiagonallyDominant;
  final String? errorMessage;
  final String? warningMessage;
  final double tolerance;
  final int maxIterations;

  const GaussSeidelResult({
    required this.status,
    required this.iterations,
    required this.finalSolution,
    required this.isDiagonallyDominant,
    this.errorMessage,
    this.warningMessage,
    required this.tolerance,
    required this.maxIterations,
  });

  bool get isConverged => status == SolverStatus.converged;
  bool get hasWarning => warningMessage != null && warningMessage!.isNotEmpty;
  bool get hasError => errorMessage != null && errorMessage!.isNotEmpty;
  int get totalIterations => iterations.length;
}

/// Validation result for raw string inputs from the kitchen counter UI.
class ValidationResult {
  final bool isValid;
  final String? errorMessage;
  final Set<String> invalidFieldKeys;
  final GaussSeidelInput? parsedInput;

  const ValidationResult({
    required this.isValid,
    this.errorMessage,
    this.invalidFieldKeys = const {},
    this.parsedInput,
  });
}

/// Randomly generated, guaranteed-convergent linear system ("random recipe").
class GeneratedRecipe {
  final int size;
  final List<List<int>> matrixA;
  final List<int> vectorB;
  final List<int> initialGuess;

  const GeneratedRecipe({
    required this.size,
    required this.matrixA,
    required this.vectorB,
    required this.initialGuess,
  });
}

/// Textbook test case ("recipe") used for verification and unit tests.
class SampleRecipe {
  final String id;
  final String title;
  final String badge;
  final String description;
  final int size;
  final List<List<double>> matrixA;
  final List<double> vectorB;
  final List<double> initialGuess;
  final double tolerance;
  final int maxIterations;
  final String expectedNote;

  const SampleRecipe({
    required this.id,
    required this.title,
    required this.badge,
    required this.description,
    required this.size,
    required this.matrixA,
    required this.vectorB,
    required this.initialGuess,
    required this.tolerance,
    required this.maxIterations,
    required this.expectedNote,
  });
}
