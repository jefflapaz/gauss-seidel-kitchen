/// Pure Dart implementation of the Gauss-Seidel Iterative Method.
///
/// This module intentionally contains zero Flutter/UI dependencies so that
/// the mathematical engine remains cleanly testable and decoupled.
library;

import 'dart:math' as math;

import '../models/gauss_seidel_models.dart';

class GaussSeidelSolver {
  const GaussSeidelSolver._();

  static const double defaultTolerance = 0.0001;
  static const int defaultMaxIterations = 25;

  /// Generates a random, strictly diagonally dominant n x n system
  /// guaranteed to converge with Gauss-Seidel.
  static GeneratedRecipe generateRandomRecipe(
    int size, {
    math.Random? random,
  }) {
    final rng = random ?? math.Random();
    final matrixA = List<List<int>>.generate(
      size,
      (_) => List<int>.filled(size, 0),
    );
    final vectorB = List<int>.filled(size, 0);
    final initialGuess = List<int>.filled(size, 0);

    for (var i = 0; i < size; i++) {
      var offDiagonalAbsSum = 0;

      for (var j = 0; j < size; j++) {
        if (i == j) continue;
        // Non-zero integer in [-9, 9] \ {0}.
        final magnitude = rng.nextInt(9) + 1;
        final val = rng.nextBool() ? magnitude : -magnitude;
        matrixA[i][j] = val;
        offDiagonalAbsSum += magnitude;
      }

      // Guarantee strict diagonal dominance: |a_ii| = sum(|a_ij|) + rand(2..6).
      final margin = 2 + rng.nextInt(5);
      final diagMagnitude = offDiagonalAbsSum + margin;
      matrixA[i][i] = rng.nextBool() ? diagMagnitude : -diagMagnitude;

      // Clean integer constant in [-25, 25].
      vectorB[i] = rng.nextInt(51) - 25;
    }

    return GeneratedRecipe(
      size: size,
      matrixA: matrixA,
      vectorB: vectorB,
      initialGuess: initialGuess,
    );
  }

  /// Validates and parses raw UI text inputs into a [GaussSeidelInput].
  ///
  /// Returns a [ValidationResult] containing the set of invalid field keys
  /// (e.g. `a_0_1`, `b_2`, `x0_0`, `tolerance`, `maxIter`) so the UI can
  /// highlight individual cells on error.
  static ValidationResult validateAndParseInputs({
    required int size,
    required List<List<String>> rawMatrixA,
    required List<String> rawVectorB,
    required List<String> rawInitialGuess,
    required String rawTolerance,
    required String rawMaxIterations,
  }) {
    final invalidKeys = <String>{};

    final matrixA = List<List<double>>.generate(
      size,
      (_) => List<double>.filled(size, 0.0),
    );
    final vectorB = List<double>.filled(size, 0.0);
    final initialGuess = List<double>.filled(size, 0.0);

    for (var i = 0; i < size; i++) {
      for (var j = 0; j < size; j++) {
        final raw = rawMatrixA[i][j].trim();
        final parsed = double.tryParse(raw);
        if (raw.isEmpty || parsed == null || !parsed.isFinite) {
          invalidKeys.add('a_${i}_$j');
        } else {
          matrixA[i][j] = parsed;
        }
      }

      final rawB = rawVectorB[i].trim();
      final parsedB = double.tryParse(rawB);
      if (rawB.isEmpty || parsedB == null || !parsedB.isFinite) {
        invalidKeys.add('b_$i');
      } else {
        vectorB[i] = parsedB;
      }

      final rawX0 = rawInitialGuess[i].trim();
      final parsedX0 = double.tryParse(rawX0);
      if (rawX0.isEmpty || parsedX0 == null || !parsedX0.isFinite) {
        invalidKeys.add('x0_$i');
      } else {
        initialGuess[i] = parsedX0;
      }
    }

    final trimmedTol = rawTolerance.trim();
    final parsedTol = double.tryParse(trimmedTol);
    if (trimmedTol.isEmpty ||
        parsedTol == null ||
        !parsedTol.isFinite ||
        parsedTol <= 0) {
      invalidKeys.add('tolerance');
    }

    final trimmedMaxIter = rawMaxIterations.trim();
    final parsedMaxIter = int.tryParse(trimmedMaxIter);
    if (trimmedMaxIter.isEmpty ||
        parsedMaxIter == null ||
        parsedMaxIter < 1 ||
        parsedMaxIter > 500) {
      invalidKeys.add('maxIter');
    }

    if (invalidKeys.isNotEmpty) {
      return ValidationResult(
        isValid: false,
        errorMessage:
            'Missing or invalid ingredient! Please enter valid numbers in all fields.',
        invalidFieldKeys: invalidKeys,
      );
    }

    return ValidationResult(
      isValid: true,
      parsedInput: GaussSeidelInput(
        size: size,
        matrixA: matrixA,
        vectorB: vectorB,
        initialGuess: initialGuess,
        tolerance: parsedTol!,
        maxIterations: parsedMaxIter!,
      ),
    );
  }

  /// Checks strict diagonal dominance:
  /// |a_ii| >= sum_{j != i} |a_ij| for all rows, with strict inequality
  /// |a_ii| > sum_{j != i} |a_ij| for at least one row.
  static bool isDiagonallyDominant(List<List<double>> matrixA) {
    final n = matrixA.length;
    var hasStrictRow = false;

    for (var i = 0; i < n; i++) {
      final diag = matrixA[i][i].abs();
      var offDiagSum = 0.0;
      for (var j = 0; j < n; j++) {
        if (j != i) {
          offDiagSum += matrixA[i][j].abs();
        }
      }
      if (diag < offDiagSum) {
        return false;
      }
      if (diag > offDiagSum) {
        hasStrictRow = true;
      }
    }

    return hasStrictRow;
  }

  /// Executes the Gauss-Seidel iterative algorithm from scratch using
  /// pure decimal absolute change E_{a,i} = |x_i^(k) - x_i^(k-1)| and
  /// stopping only when ALL variables satisfy E_{a,i} <= tolerance.
  static GaussSeidelResult solve(GaussSeidelInput input) {
    final n = input.size;
    final a = input.matrixA;
    final b = input.vectorB;

    // 1. Zero-diagonal check (1-based row index in user-facing error).
    for (var i = 0; i < n; i++) {
      if (a[i][i] == 0.0) {
        return GaussSeidelResult(
          status: SolverStatus.zeroDiagonalError,
          iterations: const [],
          finalSolution: List<double>.from(input.initialGuess),
          isDiagonallyDominant: false,
          errorMessage:
              'Kitchen Fire! Zero found on the main diagonal at row ${i + 1}—cannot divide by zero.',
          tolerance: input.tolerance,
          maxIterations: input.maxIterations,
        );
      }
    }

    // 2. Diagonal dominance check (non-blocking warning).
    final dominant = isDiagonallyDominant(a);
    final warning = dominant
        ? null
        : 'Under-Proofed Dough: This matrix is not strictly diagonally dominant. '
            'Convergence is not guaranteed—your math might overflow!';

    // 3. Gauss-Seidel sequential iteration loop.
    final currentX = List<double>.from(input.initialGuess);
    final records = <IterationRecord>[];

    for (var k = 1; k <= input.maxIterations; k++) {
      final prevX = List<double>.from(currentX);

      for (var i = 0; i < n; i++) {
        var sumBefore = 0.0;
        for (var j = 0; j < i; j++) {
          sumBefore += a[i][j] * currentX[j];
        }

        var sumAfter = 0.0;
        for (var j = i + 1; j < n; j++) {
          sumAfter += a[i][j] * prevX[j];
        }

        final updated = (b[i] - sumBefore - sumAfter) / a[i][i];

        if (!updated.isFinite) {
          return GaussSeidelResult(
            status: SolverStatus.diverged,
            iterations: records,
            finalSolution: prevX,
            isDiagonallyDominant: dominant,
            warningMessage: warning,
            errorMessage:
                'Boiled Over! Values diverged to infinity or NaN at round $k—cannot continue simmering.',
            tolerance: input.tolerance,
            maxIterations: input.maxIterations,
          );
        }

        currentX[i] = updated;
      }

      // 4. Compute pure decimal absolute change E_{a,i} = |x_i^(k) - x_i^(k-1)|.
      final variableErrors = List<double>.filled(n, 0.0);
      final variableConverged = List<bool>.filled(n, false);
      var maxErr = 0.0;
      var allConverged = true;

      for (var i = 0; i < n; i++) {
        final err = (currentX[i] - prevX[i]).abs();

        if (!err.isFinite) {
          return GaussSeidelResult(
            status: SolverStatus.diverged,
            iterations: records,
            finalSolution: prevX,
            isDiagonallyDominant: dominant,
            warningMessage: warning,
            errorMessage:
                'Boiled Over! Error calculation overflowed at round $k.',
            tolerance: input.tolerance,
            maxIterations: input.maxIterations,
          );
        }

        final passed = err <= input.tolerance;
        variableErrors[i] = err;
        variableConverged[i] = passed;
        if (!passed) {
          allConverged = false;
        }
        maxErr = math.max(maxErr, err);
      }

      // 5. Stopping criterion: ALL variables must satisfy E_{a,i} <= tolerance.
      records.add(
        IterationRecord(
          iteration: k,
          values: List<double>.from(currentX),
          variableErrors: variableErrors,
          variableConverged: variableConverged,
          maxError: maxErr,
          convergedHere: allConverged,
        ),
      );

      if (allConverged) {
        return GaussSeidelResult(
          status: SolverStatus.converged,
          iterations: records,
          finalSolution: List<double>.from(currentX),
          isDiagonallyDominant: dominant,
          warningMessage: warning,
          tolerance: input.tolerance,
          maxIterations: input.maxIterations,
        );
      }
    }

    // Max iterations reached without all variables satisfying tolerance.
    return GaussSeidelResult(
      status: SolverStatus.maxIterationsReached,
      iterations: records,
      finalSolution: List<double>.from(currentX),
      isDiagonallyDominant: dominant,
      warningMessage: warning,
      errorMessage:
          'Overcooked! Reached maximum iterations before hitting your taste tolerance.',
      tolerance: input.tolerance,
      maxIterations: input.maxIterations,
    );
  }
}
