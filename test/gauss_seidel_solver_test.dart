import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gauss_seidel_kitchen/data/sample_recipes.dart';
import 'package:gauss_seidel_kitchen/logic/gauss_seidel_solver.dart';
import 'package:gauss_seidel_kitchen/models/gauss_seidel_models.dart';

void main() {
  group('GaussSeidelSolver', () {
    test('Case 1 (Classic Sourdough) converges in 4 rounds with all E_a <= 0.0001', () {
      final recipe = SampleRecipes.all[0];
      final result = GaussSeidelSolver.solve(
        GaussSeidelInput(
          size: recipe.size,
          matrixA: recipe.matrixA,
          vectorB: recipe.vectorB,
          initialGuess: recipe.initialGuess,
          tolerance: recipe.tolerance,
          maxIterations: recipe.maxIterations,
        ),
      );

      expect(result.status, SolverStatus.converged);
      expect(result.isDiagonallyDominant, isTrue);
      expect(result.totalIterations, 4);
      expect(result.iterations.last.variableConverged, everyElement(isTrue));
      expect(result.finalSolution[0], closeTo(3.0, 1e-4));
      expect(result.finalSolution[1], closeTo(-2.5, 1e-4));
      expect(result.finalSolution[2], closeTo(7.0, 1e-4));
    });

    test('Case 2 (Cinnamon Brioche) stops only when ALL variables satisfy E_a <= 0.0001', () {
      final recipe = SampleRecipes.all[1];
      final result = GaussSeidelSolver.solve(
        GaussSeidelInput(
          size: recipe.size,
          matrixA: recipe.matrixA,
          vectorB: recipe.vectorB,
          initialGuess: recipe.initialGuess,
          tolerance: recipe.tolerance,
          maxIterations: recipe.maxIterations,
        ),
      );

      expect(result.status, SolverStatus.converged);
      expect(result.totalIterations, 7);
      // At round 6, x3 already passed <= 0.0001 while x1 and x2 did not.
      expect(result.iterations[5].variableConverged[2], isTrue);
      expect(result.iterations[5].variableConverged[0], isFalse);
      expect(result.iterations[5].convergedHere, isFalse);
      // At round 7, all three pass simultaneously.
      expect(result.iterations[6].variableConverged, everyElement(isTrue));
      expect(result.iterations[6].convergedHere, isTrue);
    });

    test('Case 3 (Soufflé Risk) warns and reaches max iterations', () {
      final recipe = SampleRecipes.all[2];
      final result = GaussSeidelSolver.solve(
        GaussSeidelInput(
          size: recipe.size,
          matrixA: recipe.matrixA,
          vectorB: recipe.vectorB,
          initialGuess: recipe.initialGuess,
          tolerance: recipe.tolerance,
          maxIterations: recipe.maxIterations,
        ),
      );

      expect(result.isDiagonallyDominant, isFalse);
      expect(result.hasWarning, isTrue);
      expect(result.status, SolverStatus.maxIterationsReached);
      expect(result.totalIterations, 25);
    });

    test('generateRandomRecipe produces strictly diagonally dominant convergent systems', () {
      final rng = math.Random(42);
      for (final n in [2, 3, 4, 5]) {
        final generated = GaussSeidelSolver.generateRandomRecipe(n, random: rng);
        expect(generated.size, n);
        expect(generated.initialGuess, everyElement(0));

        final matrixDouble = generated.matrixA
            .map((row) => row.map((e) => e.toDouble()).toList())
            .toList();
        expect(GaussSeidelSolver.isDiagonallyDominant(matrixDouble), isTrue);

        for (var i = 0; i < n; i++) {
          var offSum = 0;
          for (var j = 0; j < n; j++) {
            if (i != j) {
              expect(generated.matrixA[i][j], isNot(0));
              expect(generated.matrixA[i][j].abs(), inInclusiveRange(1, 9));
              offSum += generated.matrixA[i][j].abs();
            }
          }
          final diff = generated.matrixA[i][i].abs() - offSum;
          expect(diff, inInclusiveRange(2, 6));
          expect(generated.vectorB[i], inInclusiveRange(-25, 25));
        }

        final result = GaussSeidelSolver.solve(
          GaussSeidelInput(
            size: n,
            matrixA: matrixDouble,
            vectorB: generated.vectorB.map((e) => e.toDouble()).toList(),
            initialGuess: generated.initialGuess.map((e) => e.toDouble()).toList(),
            tolerance: GaussSeidelSolver.defaultTolerance,
            maxIterations: 50,
          ),
        );
        expect(result.status, SolverStatus.converged);
        expect(result.isDiagonallyDominant, isTrue);
      }
    });

    test('Zero diagonal triggers Kitchen Fire error immediately', () {
      final result = GaussSeidelSolver.solve(
        const GaussSeidelInput(
          size: 2,
          matrixA: [
            [4.0, 1.0],
            [2.0, 0.0],
          ],
          vectorB: [5.0, 2.0],
          initialGuess: [0.0, 0.0],
          tolerance: 0.0001,
          maxIterations: 25,
        ),
      );

      expect(result.status, SolverStatus.zeroDiagonalError);
      expect(result.errorMessage, contains('row 2'));
      expect(result.iterations, isEmpty);
    });

    test('Validation catches empty and non-numeric inputs', () {
      final validation = GaussSeidelSolver.validateAndParseInputs(
        size: 2,
        rawMatrixA: [
          ['3', '2x'],
          ['', '4'],
        ],
        rawVectorB: ['5', '6'],
        rawInitialGuess: ['0', '0'],
        rawTolerance: '0.0001',
        rawMaxIterations: '25',
      );

      expect(validation.isValid, isFalse);
      expect(validation.invalidFieldKeys, containsAll(['a_0_1', 'a_1_0']));
    });
  });
}
