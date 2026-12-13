# Gauss-Seidel Kitchen — *Let It Simmer*

> *"Adjusting one ingredient at a time until the math is fully baked."*

A complete **Flutter Web** application written in **Dart** that solves $n \times n$ systems of linear equations ($Ax = b$) from scratch using the **Gauss-Seidel Iterative Method**, wrapped in a cozy artisan bakery interface.

---

## 1. Project Overview

### Mathematical Method & Stopping Rule
The **Gauss-Seidel Method** is an iterative technique for solving a square system of $n$ linear equations $Ax = b$. Starting from an initial guess $x^{(0)}$, each unknown $x_i$ is updated sequentially using the **most recently computed values** within the same iteration round $k$:

$$x_i^{(k)} = \frac{1}{a_{ii}} \left( b_i - \sum_{j=1}^{i-1} a_{ij} x_j^{(k)} - \sum_{j=i+1}^{n} a_{ij} x_j^{(k-1)} \right)$$

After all $n$ variables are updated in round $k$, the solver computes the **pure decimal absolute change** $E_{a,i}$ for each individual variable:

$$E_{a, i} = \left| x_i^{(k)} - x_i^{(k-1)} \right|$$

**All-Variables Stopping Rule:** Iteration stops **only when every variable $i = 1 \dots n$ simultaneously satisfies**:

$$E_{a, i} \le \text{tolerance} \quad (\text{default } 0.0001)$$

on the same iteration round, or when `maxIterations` is reached.

### Clean Architecture
Mathematical logic is strictly decoupled from Flutter UI widgets:

```text
lib/
├── main.dart                          # Material 3 theme & responsive bakery layout shell
├── models/
│   └── gauss_seidel_models.dart       # Data classes: inputs, records, status, generator
├── logic/
│   └── gauss_seidel_solver.dart       # Pure Dart math engine & random generator (zero UI imports)
├── data/
│   └── sample_recipes.dart            # Reference benchmark data used by unit tests
└── ui/
    ├── theme/
    │   └── kitchen_theme.dart         # Warm Cream / Terracotta / Sage theme & formatters
    └── widgets/
        ├── bakery_decorations.dart    # Scalloped awning header, status pill, recipe-card frames
        ├── kitchen_alerts.dart        # Error & diagonal dominance warning banners
        ├── matrix_input_grid.dart     # Dynamic 2x2..5x5 grid, Oven Settings, Whip Up Random Recipe
        ├── plated_result_card.dart    # "Plated & Ready!" solution card + Oven Timer seal
        ├── simmer_curve_chart.dart    # fl_chart decimal E_a convergence curve
        └── tasting_notes_table.dart   # Scrollable DataTable showing x_i and individual E_{a,i}
```

---

## 2. Installation & Setup Guide (VS Code + Flutter Web)

### Prerequisites
- **Flutter SDK** (`>= 3.27.0`, Dart `>= 3.6.0`) with web support enabled.
- **Google Chrome** or **Microsoft Edge**.
- **VS Code** with the official **Flutter** and **Dart** extensions installed.

### Setup & Run Commands
Open the project folder in VS Code, open an integrated terminal, and run:

```bash
flutter pub get
flutter analyze
flutter run -d chrome
```

To run the pure-Dart solver unit tests:

```bash
flutter test
```

---

## 3. User Guide

1. **Choose Batch Size ($n \times n$):** Select `2×2`, `3×3`, `4×4`, or `5×5` under **Dry & Wet Ingredients ($A$ & $b$)**. Existing entries are preserved when resizing.
2. **Whip Up Random Recipe:** Click **Whip Up Random Recipe** next to **Start Simmering** and **Clear Counter** to generate a random, strictly diagonally dominant $n \times n$ system guaranteed to converge:
   - Off-diagonal entries $a_{ij}$ ($i \neq j$) are non-zero random integers in `[-9, 9] \ {0}`.
   - Diagonal entries satisfy $|a_{ii}| = \sum_{j \neq i} |a_{ij}| + \text{randomInt}(2, 6)$ (randomly positive or negative).
   - Constant vector $b$ is filled with random integers in `[-25, 25]`, and initial guesses $x^{(0)}$ are set to `0`.
3. **Oven Settings & Manual Input:**
   - Enter custom coefficients $A$, constants $b$, initial guesses $x^{(0)}$, **Stopping Tolerance ($E_a \le$)** (default `0.0001`), and **Max Iterations** (default `25`).
   - Click **Start Simmering** to bake the solution, or **Clear Counter** to reset all fields.
4. **Bakery Status, Alerts & Visuals:**
   - **Bakery Awning Header:** Displays the live **Kitchen Status** (*Preheating*, *Simmering...*, *Fresh Out of the Oven!*, *Overcooked!*, or *Kitchen Fire!*).
   - **Kitchen Fire! (Error):** Halts immediately if any $a_{ii} = 0$.
   - **Under-Proofed Dough (Warning):** Non-blocking amber alert when strict diagonal dominance fails.
   - **Plated & Ready! & Oven Timer:** Shows the decorative Simmer Rounds dial alongside the final solution vector $x$.
   - **The Simmer Curve:** Plots decimal $\max(E_{a,i})$ vs. iteration round $k$ with a dashed target line at `tolerance` (`0.0001`), plus hover tooltips detailing every $E_{a,i}$.
   - **Tasting Notes:** Scrollable table showing each $x_i$, each individual $E_{a,i}$ (with green checks as soon as $E_{a,i} \le \text{tolerance}$), and $\max(E_a)$.

---

## 4. Pre-Defense Test Case Sheet (All-Variables $E_{a,i} \le 0.0001$ Reference)

### Test Case 1: Classic Sourdough ($3 \times 3$ Textbook Standard)
* **System:**
  $$\begin{bmatrix} 3 & -0.1 & -0.2 \\ 0.1 & 7 & -0.3 \\ 0.3 & -0.2 & 10 \end{bmatrix} \begin{bmatrix} x_1 \\ x_2 \\ x_3 \end{bmatrix} = \begin{bmatrix} 7.85 \\ -19.3 \\ 71.4 \end{bmatrix}$$
* **Initial Guess:** $x^{(0)} = [0, 0, 0]^T$ | **Tolerance:** `0.0001` | **Max Iter:** `25`
* **Diagonal Dominance:** Strictly diagonally dominant ($3 > 0.3$, $7 > 0.4$, $10 > 0.5$).
* **Exact Analytical Solution:** $x_1 = 3.0,\; x_2 = -2.5,\; x_3 = 7.0$
* **Step-by-Step Expected Iterations:**

| Round ($k$) | $x_1$ | $E_{a,1}$ | $x_2$ | $E_{a,2}$ | $x_3$ | $E_{a,3}$ | Max $E_a$ |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **1** | `2.616667` | `2.616667` | `-2.794524` | `2.794524` | `7.005610` | `7.005610` | `7.005610` |
| **2** | `2.990557` | `0.373890` | `-2.499625` | `0.294899` | `7.000291` | `0.005319` | `0.373890` |
| **3** | `3.000032` | `0.009475` | `-2.499988` | `0.000363` | `6.999999` | `0.000292` | `0.009475` |
| **4 (Converged)** | **`3.000000`** | **`0.000032 ✓`** | **`-2.500000`** | **`0.000012 ✓`** | **`7.000000`** | **`0.000001 ✓`** | **`0.000032`** |

---

### Test Case 2: Cinnamon Brioche ($3 \times 3$ All-Variables Stopping Proof)
* **System:**
  $$\begin{bmatrix} 10 & 2 & -1 \\ -3 & -6 & 2 \\ 1 & 1 & 5 \end{bmatrix} \begin{bmatrix} x_1 \\ x_2 \\ x_3 \end{bmatrix} = \begin{bmatrix} 27 \\ -61.5 \\ -21.5 \end{bmatrix}$$
* **Initial Guess:** $x^{(0)} = [0, 0, 0]^T$ | **Tolerance:** `0.0001` | **Max Iter:** `25`
* **Diagonal Dominance:** Strictly diagonally dominant ($10 > 3$, $|-6| > 5$, $5 > 2$).
* **Exact Analytical Solution:** $x_1 = 0.5,\; x_2 = 8.0,\; x_3 = -6.0$
* **Step-by-Step Expected Iterations:** *(Note how at round 6, $E_{a,3} = 0.000081 \le 0.0001$ passes, yet iteration continues to round 7 until all three pass simultaneously.)*

| Round ($k$) | $x_1$ | $E_{a,1}$ | $x_2$ | $E_{a,2}$ | $x_3$ | $E_{a,3}$ | Max $E_a$ |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **1** | `2.700000` | `2.700000` | `8.900000` | `8.900000` | `-6.620000` | `6.620000` | `8.900000` |
| **2** | `0.258000` | `2.442000` | `7.914333` | `0.985667` | `-5.934467` | `0.685533` | `2.442000` |
| **3** | `0.523687` | `0.265687` | `8.010001` | `0.095668` | `-6.006738` | `0.072271` | `0.265687` |
| **4** | `0.497326` | `0.026361` | `7.999091` | `0.010910` | `-5.999283` | `0.007454` | `0.026361` |
| **5** | `0.500253` | `0.002927` | `8.000112` | `0.001021` | `-6.000073` | `0.000790` | `0.002927` |
| **6** | `0.499970` | `0.000283` | `7.999990` | `0.000122` | `-5.999992` | `0.000081 ✓` | `0.000283` |
| **7 (Converged)** | **`0.500003`** | **`0.000032 ✓`** | **`8.000001`** | **`0.000011 ✓`** | **`-6.000001`** | **`0.000009 ✓`** | **`0.000032`** |

---

### Test Case 3: Soufflé Risk (Non-Diagonally Dominant Divergence Test)
* **System:**
  $$\begin{bmatrix} 1 & 5 & 2 \\ 4 & 1 & 3 \\ 2 & 3 & 1 \end{bmatrix} \begin{bmatrix} x_1 \\ x_2 \\ x_3 \end{bmatrix} = \begin{bmatrix} 12 \\ 11 \\ 10 \end{bmatrix}$$
* **Initial Guess:** $x^{(0)} = [0, 0, 0]^T$ | **Tolerance:** `0.0001` | **Max Iter:** `25`
* **Diagonal Dominance:** **Fails** ($1 < 7$, $1 < 7$, $1 < 5$) — triggers the **Under-Proofed Dough** warning.
* **Exact Analytical Solution:** $x_1 = \frac{45}{22} \approx 2.045455,\; x_2 = \frac{41}{22} \approx 1.863636,\; x_3 = \frac{7}{22} \approx 0.318182$
* **Outcome:** Diverges across 25 rounds (values grow to $\sim 10^{19}$) and halts with **Overcooked!**.
