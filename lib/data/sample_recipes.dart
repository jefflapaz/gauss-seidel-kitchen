/// Built-in textbook reference systems used for documentation and unit tests.
library;

import '../models/gauss_seidel_models.dart';

class SampleRecipes {
  const SampleRecipes._();

  static const List<SampleRecipe> all = [
    SampleRecipe(
      id: 'classic_sourdough',
      title: 'Classic Sourdough',
      badge: '3×3 Standard',
      description:
          'Chapra & Canale textbook benchmark. Strictly diagonally dominant with steady convergence.',
      size: 3,
      matrixA: [
        [3.0, -0.1, -0.2],
        [0.1, 7.0, -0.3],
        [0.3, -0.2, 10.0],
      ],
      vectorB: [7.85, -19.3, 71.4],
      initialGuess: [0.0, 0.0, 0.0],
      tolerance: 0.0001,
      maxIterations: 25,
      expectedNote: 'Expected: x₁ = 3.0, x₂ = -2.5, x₃ = 7.0',
    ),
    SampleRecipe(
      id: 'cinnamon_brioche',
      title: 'Cinnamon Brioche',
      badge: '3×3 Fast Converger',
      description:
          'Strongly diagonally dominant 3×3 system demonstrating crisp convergence to 0.0001 tolerance.',
      size: 3,
      matrixA: [
        [10.0, 2.0, -1.0],
        [-3.0, -6.0, 2.0],
        [1.0, 1.0, 5.0],
      ],
      vectorB: [27.0, -61.5, -21.5],
      initialGuess: [0.0, 0.0, 0.0],
      tolerance: 0.0001,
      maxIterations: 25,
      expectedNote: 'Expected: x₁ = 0.5, x₂ = 8.0, x₃ = -6.0',
    ),
    SampleRecipe(
      id: 'souffle_risk',
      title: 'Soufflé Risk',
      badge: 'Non-Dominant',
      description:
          'Non-diagonally dominant matrix that triggers the Under-Proofed Dough warning and demonstrates divergence.',
      size: 3,
      matrixA: [
        [1.0, 5.0, 2.0],
        [4.0, 1.0, 3.0],
        [2.0, 3.0, 1.0],
      ],
      vectorB: [12.0, 11.0, 10.0],
      initialGuess: [0.0, 0.0, 0.0],
      tolerance: 0.0001,
      maxIterations: 25,
      expectedNote: 'Triggers diagonal dominance warning & diverges',
    ),
  ];
}
