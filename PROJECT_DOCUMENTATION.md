# Gauss-Seidel Kitchen — Project Documentation

## 1. Project Overview

**Gauss-Seidel Kitchen** is a Flutter Web application designed to solve systems of linear equations using the Gauss-Seidel iterative numerical method.

The application provides an interactive environment where users can enter a coefficient matrix, a constants vector, and initial approximations. It then performs iterative calculations and presents the results through visualizations, convergence indicators, and an iteration history.

The project combines numerical methods with an accessible kitchen-themed interface to make iterative computation easier to understand.

### 1.1 Project Objectives

- Implement the Gauss-Seidel method from scratch using Dart.
- Solve systems of linear equations in the form of \(Ax=b\).
- Allow users to configure matrix dimensions and numerical parameters.
- Monitor convergence using absolute approximate errors.
- Display iteration progress through charts and tables.
- Provide feedback when a system encounters numerical or convergence problems.
- Demonstrate the application of numerical methods through an interactive web application.

### 1.2 Key Features

- Support for matrix sizes from 2×2 to 5×5.
- Manual input of coefficients, constants, and initial approximations.
- Random generation of strictly diagonally dominant matrices.
- Configurable tolerance and maximum iteration count.
- Iterative Gauss-Seidel computation.
- Absolute approximate error monitoring.
- Convergence visualization.
- Iteration history and individual variable errors.
- Input validation and computation status feedback.

---

## 2. Mathematical Foundation

### 2.1 System of Linear Equations

The application solves systems of linear equations represented in matrix form:

\[
Ax=b
\]

Where:

- \(A\) is the coefficient matrix.
- \(x\) is the vector of unknown variables.
- \(b\) is the vector of constant values.

For an \(n \times n\) system:

\[
\begin{bmatrix}
a_{11} & a_{12} & \cdots & a_{1n}\\
a_{21} & a_{22} & \cdots & a_{2n}\\
\vdots & \vdots & \ddots & \vdots\\
a_{n1} & a_{n2} & \cdots & a_{nn}
\end{bmatrix}
\begin{bmatrix}
x_1\\
x_2\\
\vdots\\
x_n
\end{bmatrix}
=
\begin{bmatrix}
b_1\\
b_2\\
\vdots\\
b_n
\end{bmatrix}
\]

### 2.2 Gauss-Seidel Iterative Method

The Gauss-Seidel method is an iterative numerical technique that approximates the solution of a system of linear equations.

It calculates updated variable values one at a time. Newly calculated values are immediately used in subsequent calculations within the same iteration.

The general iteration formula is:

\[
x_i^{(k)} =
\frac{1}{a_{ii}}
\left(
b_i
-
\sum_{j=1}^{i-1}a_{ij}x_j^{(k)}
-
\sum_{j=i+1}^{n}a_{ij}x_j^{(k-1)}
\right)
\]

Where:

- \(x_i^{(k)}\) is the updated value of variable \(i\).
- \(x_i^{(k-1)}\) is its value from the previous iteration.
- \(a_{ij}\) is the coefficient at row \(i\), column \(j\).
- \(b_i\) is the corresponding constant.
- \(k\) represents the current iteration.

The important characteristic of this method is that updated values are reused immediately rather than waiting for the next iteration.

### 2.3 Initial Approximations

The application allows users to specify an initial approximation for each unknown variable.

These values are represented by:

\[
x^{(0)} =
\begin{bmatrix}
x_1^{(0)}\\
x_2^{(0)}\\
\vdots\\
x_n^{(0)}
\end{bmatrix}
\]

The initial approximation serves as the starting point of the iterative computation.

---

## 3. Convergence and Error Calculation

### 3.1 Absolute Approximate Error

The application measures the change between consecutive approximations using absolute approximate error.

For each variable:

\[
E_{a,i} =
\left|x_i^{(k)}-x_i^{(k-1)}\right|
\]

This measures how much an individual variable changes between iterations.

It is an approximate error indicator, not the exact error relative to the unknown true solution.

### 3.2 Stopping Criterion

The application uses a strict all-variable convergence condition.

The computation is considered converged only when every variable satisfies:

\[
E_{a,i}\leq \varepsilon
\]

Where:

- \(E_{a,i}\) is the absolute approximate error of variable \(i\).
- \(\varepsilon\) is the user-defined tolerance.

The default tolerance is:

\[
\varepsilon=0.0001
\]

All variables must satisfy the condition simultaneously before the computation is considered successful.

### 3.3 Maximum Iterations

The application also uses a configurable maximum iteration count.

The default value is:

\[
k_{\max}=25
\]

If the convergence condition is not satisfied before reaching the maximum iteration count, the computation stops and reports that the solution did not converge within the configured limit.

### 3.4 Diagonal Dominance

The application checks whether the coefficient matrix is strictly diagonally dominant.

A matrix is strictly diagonally dominant by rows when:

\[
|a_{ii}|>\sum_{j\neq i}|a_{ij}|
\]

for every row \(i\).

Strict diagonal dominance is a sufficient condition for convergence of the Gauss-Seidel method under the standard assumptions.

However, it is not a necessary condition. A matrix that is not strictly diagonally dominant may still converge.

The application displays a non-blocking warning when the matrix does not satisfy this condition.

---

## 4. Random Matrix Generation

The application includes a random matrix generation feature called **Whip Up Random Recipe**.

Its purpose is to generate a system that satisfies strict diagonal dominance, providing a suitable starting point for demonstrating the Gauss-Seidel method.

### 4.1 Matrix Generation Rules

The random generator follows these rules:

- Matrix dimensions range from 2×2 to 5×5.
- Off-diagonal coefficients are randomly selected as non-zero integers from -9 to 9.
- Each diagonal coefficient is generated using the sum of the absolute values of the other coefficients in its row, plus a random integer from 2 to 6.
- The diagonal coefficient may be positive or negative.
- Constant vector values are randomly selected from -25 to 25.
- Initial approximations are set to zero.

The diagonal coefficient is generated so that:

\[
|a_{ii}|=\sum_{j\neq i}|a_{ij}|+r
\]

Where \(r\) is a random positive integer between 2 and 6.

This ensures strict diagonal dominance for every generated row.

---

## 5. Solver Implementation

The numerical computation is implemented in Dart in a dedicated solver component.

The solver performs the iterative calculations independently of the user interface. This separation keeps the mathematical logic organized and makes the computation easier to maintain.

The solver is responsible for:

- Processing the coefficient matrix and constants vector.
- Using the initial approximations.
- Calculating updated variable values.
- Computing the absolute approximate error for each variable.
- Checking the convergence condition.
- Stopping when convergence is reached or the maximum iteration count is exceeded.
- Returning computation results and iteration information to the application.
## 6. User Interface Components

The application uses a kitchen-themed interface to present numerical computations in an interactive and understandable way.

The interface is divided into several components, each responsible for a particular part of the application.

### 6.1 Matrix Input Grid

The matrix input grid allows users to enter and modify the coefficient matrix, constants vector, and initial approximations.

Users can select the matrix size and provide numerical values for the system.

The interface preserves existing entries when the matrix dimensions are resized, where applicable.

### 6.2 Oven Settings

The Oven Settings section allows users to configure the numerical parameters used during computation.

These include:

- **Tolerance:** The acceptable maximum absolute approximate error.
- **Maximum Iterations:** The maximum number of iterations the solver can perform.

The default tolerance is 0.0001, and the default maximum iteration count is 25.

### 6.3 Simmering Loader

The Simmering Loader provides visual feedback while the application performs the iterative computation.

It communicates that the system is currently processing the entered values.

### 6.4 Plated Result Card

The Plated Result Card displays the final computation outcome when the solver finishes.

It presents the resulting variable approximations and the computation status.

### 6.5 Simmer Curve Chart

The Simmer Curve visualizes the convergence behavior of the computation.

It plots the maximum absolute approximate error against the iteration number.

The chart also displays the configured tolerance as a reference line, allowing users to observe how the error changes during computation.

### 6.6 Tasting Notes Table

The Tasting Notes table presents the iteration history.

It includes the calculated variable values and their corresponding absolute approximate errors.

This allows users to inspect how each variable changes throughout the iterative process.

### 6.7 Kitchen Alerts

Kitchen Alerts communicate important application states, warnings, and errors.

They provide feedback when the application encounters invalid input, a zero diagonal coefficient, a convergence issue, or a completed computation.

### 6.8 Bakery Decorations and Theme

The application uses custom visual elements and a consistent theme to support its kitchen-inspired design.

Custom decorations and visual effects are separated from the numerical computation logic.

---

## 7. Application Workflow

The application follows a sequence of steps from input preparation to displaying the computation results.

### 7.1 Input Preparation

The user begins by selecting a matrix size and entering the required numerical values.

The required inputs are:

- Coefficient matrix \(A\).
- Constants vector \(b\).
- Initial approximation vector \(x^{(0)}\).
- Tolerance.
- Maximum iteration count.

Alternatively, the user can generate a random matrix using **Whip Up Random Recipe**.

### 7.2 Input Validation

Before computation begins, the application checks the supplied values.

The input must contain valid numerical entries and the matrix dimensions must be consistent with the number of unknown variables.

A zero diagonal coefficient is not permitted because the Gauss-Seidel formula requires division by the diagonal coefficient.

The application also checks diagonal dominance and displays a warning when the matrix does not satisfy the condition.

### 7.3 Starting the Computation

After preparing the inputs, the user selects **Start Simmering**.

The application passes the numerical data and solver settings to the Gauss-Seidel solver.

### 7.4 Iterative Computation

The solver calculates the updated values of the unknown variables.

For each iteration, it:

1. Calculates the updated value of each variable.
2. Uses newly updated values immediately in subsequent calculations.
3. Calculates the absolute approximate error of each variable.
4. Checks whether all variables satisfy the tolerance.
5. Records the iteration information.

The process continues until convergence is reached or the maximum iteration count is exceeded.

### 7.5 Displaying Results

After computation, the application presents the outcome through the result card, convergence chart, and iteration history.

The user can review the calculated values, inspect individual errors, and observe the convergence behavior.

### 7.6 Clearing the Inputs

The **Clear Counter** action allows users to clear the current input values and prepare the interface for another computation.

---

## 8. Computation Status and Error Handling

The application uses kitchen-themed status messages to communicate the state of the computation.

| Status | Description |
|---|---|
| Preheating | The application is ready for computation. |
| Simmering... | The iterative calculation is in progress. |
| Fresh Out of the Oven! | The convergence condition has been satisfied. |
| Overcooked! | The maximum iteration limit was reached without convergence. |
| Kitchen Fire! | A computation error or invalid numerical condition prevented successful execution. |

### 8.1 Zero Diagonal Coefficient

A zero diagonal coefficient makes the Gauss-Seidel calculation invalid because it requires division by that coefficient.

The application stops the computation and reports the issue.

### 8.2 Non-Diagonally Dominant Matrix

When the matrix does not satisfy strict diagonal dominance, the application displays an **Under-Proofed Dough** warning.

This warning does not automatically prevent computation because strict diagonal dominance is sufficient, but not necessary, for convergence.

### 8.3 Non-Convergence

If the maximum iteration count is reached before every variable satisfies the tolerance, the application reports that the computation did not converge within the configured limit.

This does not necessarily mean that the system has no solution. It means that the iterative process did not meet the application's stopping criterion within the available iterations.

---

## 9. Technologies and Dependencies

The application uses the following technologies and packages:

| Technology | Purpose |
|---|---|
| Flutter | Web application framework and user interface development. |
| Dart | Programming language used for the application and numerical solver. |
| Material 3 | User interface design system. |
| fl_chart | Chart visualization for convergence behavior. |
| google_fonts | Typography and font styling. |
| CustomPainter | Custom graphical decorations and visual elements. |

### 9.1 Development Environment

The project can be developed using:

- Flutter SDK 3.27.0 or later.
- Dart SDK 3.6.0 or later.
- Visual Studio Code with Flutter and Dart extensions.
- Google Chrome or Microsoft Edge for web testing.

---

## 10. Project Structure

The project follows a modular structure that separates numerical computation, data, models, themes, and user interface components.

```text
gauss-seidel-kitchen/
│
├── lib/
│   ├── main.dart
│   │
│   ├── data/
│   │   └── sample_recipes.dart
│   │
│   ├── logic/
│   │   └── gauss_seidel_solver.dart
│   │
│   ├── models/
│   │   └── gauss_seidel_models.dart
│   │
│   └── ui/
│       ├── theme/
│       │   └── kitchen_theme.dart
│       │
│       └── widgets/
│           ├── bakery_decorations.dart
│           ├── kitchen_alerts.dart
│           ├── matrix_input_grid.dart
│           ├── plated_result_card.dart
│           ├── simmer_curve_chart.dart
│           ├── simmering_loader.dart
│           └── tasting_notes_table.dart
│
├── screenshots/
│   ├── main-interface.png
│   ├── computation-results.png
│   └── convergence-graph.png
│
├── test/
│   └── gauss_seidel_solver_test.dart
│
├── web/
│   ├── index.html
│   └── manifest.json
│
├── analysis_options.yaml
├── pubspec.yaml
├── pubspec.lock
├── README.md
└── PROJECT_DOCUMENTATION.md
```

### 10.1 Main Application

**main.dart**

The main entry point of the Flutter application. It initializes the application and loads the primary interface.

### 10.2 Data

**sample_recipes.dart**

Contains sample numerical data used by the application.

### 10.3 Logic

**gauss_seidel_solver.dart**

Contains the implementation of the Gauss-Seidel iterative numerical method.

This component handles the mathematical calculations and convergence checking.

### 10.4 Models

**gauss_seidel_models.dart**

Defines the data structures used to represent numerical inputs, computation results, and iteration information.

### 10.5 UI Theme

**kitchen_theme.dart**

Defines the application's visual theme and styling.

### 10.6 UI Widgets

The widgets directory contains reusable interface components:

- **bakery_decorations.dart:** Custom kitchen-themed visual decorations.
- **kitchen_alerts.dart:** Status messages, warnings, and error feedback.
- **matrix_input_grid.dart:** Matrix, constants, and initial approximation inputs.
- **plated_result_card.dart:** Displays the final computation results.
- **simmer_curve_chart.dart:** Visualizes the convergence behavior.
- **simmering_loader.dart:** Displays computation progress.
- **tasting_notes_table.dart:** Displays iteration values and error information.

---

## 11. Development Principles

The project follows these development principles:

- **Separation of Concerns:** Numerical computation is separated from the user interface.
- **Modularity:** Reusable components are organized into dedicated directories.
- **Readability:** Descriptive file names and organized code improve maintainability.
- **Reusability:** UI components and numerical models are structured for reuse.
- **Validation:** Numerical inputs are checked before computation.
- **Visual Feedback:** Application states and computation results are communicated through the interface.

---

## 12. Project Scope and Limitations

Gauss-Seidel Kitchen focuses on demonstrating and applying the Gauss-Seidel iterative method through a browser-based application.

The current application has the following scope:

- Solves square systems of linear equations.
- Supports matrix dimensions from 2×2 to 5×5.
- Uses absolute approximate error as its convergence measure.
- Uses a configurable tolerance and maximum iteration count.
- Checks strict diagonal dominance as a sufficient convergence condition.
- Does not guarantee convergence for every possible input matrix.
- Does not calculate the exact mathematical error against a known solution.

The application is intended for educational and numerical-methods demonstration purposes.

---

## 13. Conclusion

Gauss-Seidel Kitchen demonstrates how a numerical method can be implemented and presented through an interactive web application.

By combining a dedicated Dart solver, configurable numerical inputs, convergence monitoring, and visual result components, the application provides an accessible way to explore the Gauss-Seidel iterative method.

Its modular structure also provides a foundation for future improvements and additional numerical-method features.