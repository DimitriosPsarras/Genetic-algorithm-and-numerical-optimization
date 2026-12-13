# Optimization Techniques in MATLAB

An implementation of a genetic algorithm for nonlinear function approximation, accompanied by three coursework experiments on interval search, unconstrained optimization, and projected gradient descent.

## Genetic algorithm for function approximation

[MATLAB script](genetic-algorithm-function-approximation/src/GeneticAlgorithm.m) · [Report (Greek PDF)](genetic-algorithm-function-approximation/docs/report_project.pdf)

The task is to approximate a static nonlinear function with two inputs and one output. I fit a weighted sum of **10 two-dimensional Gaussian basis functions**, optimizing each Gaussian's center, widths, and weight. The target function generates synthetic input–output samples. The algorithm fits the model using the training samples and reports error on separate validation samples.

- **Implementation** · A custom genetic algorithm with tournament selection, simulated binary crossover (SBX), mutation, and elitism.
- **Experiment** · The configuration selected after experimental trials uses 300 generations and 100 individuals. The script sets the random seed to 42 and uses 15 training samples and 20 separate validation samples.
- **Reported result** · Training MSE **0.000618** and validation MSE **0.032029** at generation 300. The report compares the reference and fitted surfaces, maps where the approximation error is largest, and plots MSE over the generations.

## Supporting exercises

| Exercise | What it compares | Report |
| --- | --- | --- |
| [01 · One-dimensional search](exercises/01-one-dimensional-search/src/) | Dichotomous search, golden-section search, Fibonacci search, and derivative-based bisection. The experiments track how the search interval contracts and how many evaluations are needed at different tolerances. | [PDF](exercises/01-one-dimensional-search/docs/report_01.pdf) |
| [02 · Unconstrained optimization](exercises/02-unconstrained-optimization/src/) | Steepest descent, Newton's method, and Levenberg–Marquardt. The comparison varies the initial point and step-size rule, including fixed steps, golden-section line search, and Armijo backtracking. | [PDF](exercises/02-unconstrained-optimization/docs/report_02.pdf) |
| [03 · Projected gradient descent](exercises/03-projected-gradient-descent/src/) | Gradient descent on a quadratic with several step sizes, followed by projection onto box constraints. The experiments show how the step size affects convergence and how projection changes the iterates. | [PDF](exercises/03-projected-gradient-descent/docs/report_03.pdf) |

## Run the experiments

In MATLAB, set the current folder to the relevant `src/` directory and run the script from there so that its helper functions are on the MATLAB path.

- **Main project** · Run `GeneticAlgorithm.m`. The script generates its datasets and figures. Run it with the supplied settings to use the configuration documented in the report.
- **Exercise 01** · Run the script for the search method you want to inspect. `dichotomous_derivatives.m` uses Symbolic Math Toolbox.
- **Exercise 02** · Run `steepest_descent.m`, `newton_method.m`, or `lavenberg_marquardt_method.m`. Keep `Golden_Section.m` in the same folder for the line-search variants. `thema1.m` is a separate plotting script for a quadratic. This exercise uses Symbolic Math Toolbox.
- **Exercise 03** · Run `topic1.m` for the unconstrained comparison or `topic2.m`–`topic4.m` for the projected cases. This exercise uses Symbolic Math Toolbox.

## Author

**Dimitrios Psarras** · Optimization Techniques, 2025–2026
