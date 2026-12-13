# Gauss-Seidel Kitchen — Let It Simmer

> *"Adjusting one ingredient at a time until the math is fully baked."*

Gauss-Seidel Kitchen is an interactive **Flutter Web application** that solves systems of linear equations using the **Gauss-Seidel Iterative Method**.

Built with Dart, the application implements its own numerical computation engine and provides step-by-step iteration tracking, convergence visualization, matrix diagnostics, and an interactive bakery-inspired interface.

Try Gauss-Seidel Kitchen online:

https://gauss-seidel-kitchen-c2b7a.web.app

The application is deployed using Firebase Hosting and is accessible through a web browser without requiring local installation.
---

## 1. Project Overview

The Gauss-Seidel method is an iterative numerical technique for finding approximate solutions to systems of linear equations.

Gauss-Seidel Kitchen allows users to configure a system of equations, execute the numerical method, monitor the convergence process, and examine the resulting approximations.

### Key Features

- **Numerical Solver:** Implements the Gauss-Seidel algorithm directly in Dart without external linear algebra libraries.
- **Dynamic Matrix Input:** Supports systems ranging from 2 × 2 to 5 × 5.
- **Random Matrix Generator:** Automatically generates strictly diagonally dominant matrices through the "Whip Up Random Recipe" feature.
- **Configurable Initial Values:** Allows users to specify initial approximations for every unknown variable.
- **Adjustable Tolerance:** Supports a configurable stopping tolerance, with a default value of 0.0001.
- **Iteration Tracking:** Displays the updated values and individual approximate errors after every iteration.
- **Convergence Visualization:** Graphically displays error reduction throughout the computation.
- **Matrix Diagnostics:** Detects zero diagonal coefficients and evaluates strict diagonal dominance.
- **Responsive Interface:** Features a custom bakery-inspired design built with Flutter Material 3.

---

## 2. Application Screenshots

### Main Application Interface

![Gauss-Seidel Kitchen Main Interface](screenshots/main-interface.png)

### Computation Results and Iteration History

![Gauss-Seidel Kitchen Computation Results](screenshots/computation-results.png)

### Convergence Visualization

![Gauss-Seidel Kitchen Convergence Graph](screenshots/convergence-graph.png)

---

## 3. Mathematical Formulation

### 3.1 Problem Definition

The application solves systems of linear equations represented in matrix form:

$$Ax=b$$

Where:

- A represents the coefficient matrix.
- x represents the vector of unknown variables.
- b represents the constant vector.
- n represents the number of equations and unknown variables.

### 3.2 Gauss-Seidel Iterative Method

The Gauss-Seidel method calculates unknown variables sequentially, using the most recently updated values within the current iteration.

The general iteration formula is:

$$
x_i^{(k)} =
\frac{1}{a_{ii}}
\left[
b_i
-
\sum_{j=1}^{i-1}a_{ij}x_j^{(k)}
-
\sum_{j=i+1}^{n}a_{ij}x_j^{(k-1)}
\right]
$$

Where:

- \(x_i^{(k)}\) represents the updated value of variable i during iteration k.
- \(x_j^{(k)}\) represents values already updated during the current iteration.
- \(x_j^{(k-1)}\) represents values from the previous iteration that have not yet been updated.
- \(a_{ii}\) represents the diagonal coefficient.
- \(b_i\) represents the corresponding constant value.

### 3.3 Approximate Error Calculation

After completing each iteration, the application calculates the absolute approximate error of every variable.

$$
E_{a,i} =
\left|x_i^{(k)}-x_i^{(k-1)}\right|
$$

This measures the difference between the current and previous approximations of each variable.

### 3.4 Convergence Criterion

The solver evaluates the approximate error of every variable against the specified tolerance.

The convergence condition is:

$$E_{a,i}\leq\varepsilon$$

This condition must be satisfied by every variable simultaneously.

For a system containing n unknown variables:

$$
E_{a,1}\leq\varepsilon,\quad
E_{a,2}\leq\varepsilon,\quad
\ldots,\quad
E_{a,n}\leq\varepsilon
$$

The default tolerance is:

$$\varepsilon=0.0001$$

The computation terminates when all variables satisfy the convergence condition or when the maximum iteration limit is reached.

### 3.5 Strict Diagonal Dominance

The application evaluates whether the coefficient matrix satisfies strict diagonal dominance.

A matrix is strictly diagonally dominant by rows when the absolute value of each diagonal coefficient is greater than the sum of the absolute values of the remaining coefficients in the same row.

Mathematically:

$$
|a_{ii}|>
\sum_{\substack{j=1\\j\neq i}}^{n}|a_{ij}|
$$

This condition must hold for every row.

Strict diagonal dominance is a sufficient condition for convergence of the Gauss-Seidel method. However, a matrix that does not satisfy this condition may still converge.

For this reason, the application displays a stability warning without automatically preventing computation.

---

## 4. Application User Guide

### 4.1 Matrix Configuration

Users can select the desired matrix size:

- 2 × 2
- 3 × 3
- 4 × 4
- 5 × 5

The application dynamically adjusts the coefficient matrix and corresponding constant vector while preserving existing entries when resizing.

### 4.2 Random Matrix Generation

The **Whip Up Random Recipe** feature generates a random, strictly diagonally dominant system.

The generation process follows these rules:

- Off-diagonal coefficients are non-zero random integers between −9 and 9.
- Each diagonal coefficient has an absolute value greater than the sum of the absolute values of the other coefficients in its row.
- The diagonal dominance margin is a random integer between 2 and 6.
- Diagonal coefficients may be positive or negative.
- Constant vector values are random integers between −25 and 25.
- Initial approximations are initialized to zero.

### 4.3 Manual Input and Solver Configuration

Users can manually configure:

- Coefficient matrix A.
- Constant vector b.
- Initial approximation vector x⁽⁰⁾.
- Stopping tolerance, with a default of 0.0001.
- Maximum iteration limit, with a default of 25.

The application provides two primary computation controls:

- **Start Simmering:** Executes the Gauss-Seidel numerical solver.
- **Clear Counter:** Resets the input fields.

### 4.4 Application Status and Diagnostics

The bakery-inspired interface communicates the application's current computation state through its Kitchen Status indicator.

Available statuses include:

| Status | Description |
|---|---|
| Preheating | Application is ready for computation. |
| Simmering... | Numerical computation is in progress. |
| Fresh Out of the Oven! | The convergence criterion has been satisfied. |
| Overcooked! | The solver reaches its maximum iteration limit without satisfying the convergence criterion. |
| Kitchen Fire! | An invalid zero diagonal coefficient prevents computation. |

The application also provides a non-blocking **Under-Proofed Dough** warning when strict diagonal dominance is not satisfied.

### 4.5 Results and Convergence Visualization

After computation, the application presents the results through three main components.

**Plated & Ready!**

Displays the final computed solution vector and the number of completed iterations.

**The Simmer Curve**

An interactive convergence graph displaying the maximum absolute approximate error across successive iterations.

The graph includes:

- Approximate error values for each iteration.
- A target tolerance reference line.
- Interactive hover tooltips containing individual variable errors.

**Tasting Notes**

A scrollable iteration table displaying:

- Iteration number.
- Updated approximation of each variable.
- Individual approximate error for every variable.
- Maximum approximate error for each iteration.
- Visual indicators showing when individual variables satisfy the tolerance.

---

## 5. Project Architecture

The project follows a modular architecture that separates numerical computation, data models, application configuration, and user interface components.

### 5.1 Directory Structure

```text
lib/
├── main.dart
│
├── data/
│   └── sample_recipes.dart
│
├── logic/
│   └── gauss_seidel_solver.dart
│
├── models/
│   └── gauss_seidel_models.dart
│
└── ui/
    ├── theme/
    │   └── kitchen_theme.dart
    │
    └── widgets/
        ├── bakery_decorations.dart
        ├── kitchen_alerts.dart
        ├── matrix_input_grid.dart
        ├── plated_result_card.dart
        ├── simmer_curve_chart.dart
        ├── simmering_loader.dart
        └── tasting_notes_table.dart
```

### 5.2 Component Responsibilities

| Component | Responsibility |
|---|---|
| main.dart | Application entry point and responsive layout shell. |
| sample_recipes.dart | Stores sample numerical data. |
| gauss_seidel_solver.dart | Implements the Gauss-Seidel algorithm and random matrix generation. |
| gauss_seidel_models.dart | Defines solver inputs, iteration records, and computation results. |
| kitchen_theme.dart | Configures the Material 3 theme, color palette, and typography. |
| bakery_decorations.dart | Provides custom bakery-inspired graphics and decorative interface elements. |
| kitchen_alerts.dart | Displays validation messages and matrix diagnostic warnings. |
| matrix_input_grid.dart | Provides dynamic matrix, vector, and solver configuration inputs. |
| plated_result_card.dart | Displays the final computed solution. |
| simmer_curve_chart.dart | Visualizes error convergence across iterations. |
| simmering_loader.dart | Implements the animated computation loading indicator. |
| tasting_notes_table.dart | Displays the detailed iteration history. |

---

## 6. Technologies and Dependencies

The application uses the following technologies and packages:

| Technology | Purpose |
|---|---|
| Flutter | Web application framework and user interface development. |
| Dart | Numerical computation and application logic. |
| Material 3 | User interface components and design system. |
| fl_chart | Interactive convergence graphs. |
| google_fonts | Custom typography. |
| CustomPainter | Custom graphics and animations. |
| Firebase Hosting | Web application deployment and hosting. |
---

## 7. Installation and Setup

### 7.1 Prerequisites

Before running the application locally, ensure that the following software is installed:

- Flutter SDK version 3.27.0 or higher.
- Dart SDK version 3.6.0 or higher.
- Google Chrome or Microsoft Edge.
- Visual Studio Code (optional).
- Flutter and Dart extensions for Visual Studio Code (optional).

### 7.2 Clone the Repository

Clone the project from GitHub:

```bash
git clone https://github.com/jefflapaz/gauss-seidel-kitchen.git
```

Navigate to the project directory:

```bash
cd gauss-seidel-kitchen
```

### 7.3 Install Dependencies

Install the required Flutter packages:

```bash
flutter pub get
```

### 7.4 Analyze the Project

Run Flutter's static analyzer:

```bash
flutter analyze
```

### 7.5 Run the Application

Launch the application in Google Chrome:

```bash
flutter run -d chrome
```

Flutter will compile and launch the application in the selected browser.

---

## 8. Development Principles

The project follows several development principles to maintain code quality and application usability.

- **Separation of Concerns:** Numerical computation is separated from presentation components.
- **Dependency Minimization:** The numerical solver uses native Dart functionality without external linear algebra dependencies.
- **Numerical Transparency:** Iteration values and approximate errors are displayed to help users understand the computation process.
- **Input Validation:** Invalid configurations are identified before numerical execution.
- **Responsive Design:** The interface accommodates different screen sizes.
- **Maintainability:** Models, computation logic, themes, and reusable widgets are organized into separate modules.

---

## 9. Project Scope

Gauss-Seidel Kitchen focuses on the numerical solution of systems of linear equations using the Gauss-Seidel Iterative Method.

The project aims to provide an interactive environment for:

- Solving systems of linear equations.
- Understanding sequential iterative computation.
- Monitoring approximate errors and convergence.
- Exploring matrix properties through diagnostic checks.
- Visualizing numerical results through tables and graphs.

By combining numerical methods with interactive web development, Gauss-Seidel Kitchen makes the Gauss-Seidel algorithm more accessible and easier to explore.

---
10. Deployment

Gauss-Seidel Kitchen is deployed as a Flutter Web application using Firebase Hosting.

Hosting Platform: Firebase Hosting

Live URL: https://gauss-seidel-kitchen-c2b7a.web.app

To generate a production build:

flutter build web --release

To deploy the production build to Firebase Hosting:

firebase deploy --only hosting

The Firebase Hosting configuration uses build/web as the public directory and enables single-page application routing.

## 11. Repository

**GitHub Repository:**

https://github.com/jefflapaz/gauss-seidel-kitchen

