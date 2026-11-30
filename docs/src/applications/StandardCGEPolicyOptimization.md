# StandardCGE policy optimization

This application uses JCGEOptimize to choose the two production-tax rates in the
existing StandardCGE model. Differential Evolution from Metaheuristics.jl searches
over policies, while Ipopt
solves the equilibrium for each candidate. The StandardCGE equations, calibration
data, direct tax, tariffs, and saving and trade closures are retained.

## Economic problem

The objective is to maximize the representative household's utility while raising
at least the reference government's revenue:

```math
\max_{\tau_{\mathrm{BRD}},\tau_{\mathrm{MLK}}} U\bigl(X^p(\tau)\bigr)
\quad\text{subject to}\quad R(\tau) \geq R_0.
```

The decision variables are the ad valorem production-tax rates on bread and milk.
Each rate applies to the producer-price value of output, so its revenue is
`tau_z[i] * pz[i] * Z[i]`. A candidate changes these rates consistently in the
government and production-destination equations.

Total revenue includes direct tax, production taxes, and tariffs. The reference
SAM gives revenue of 35, and the default revenue floor is computed from the
reference equilibrium. Revenue uses the model's fixed labour-wage numeraire.
The illustrative search bounds are 0–30% for both production taxes. Both bounds
and the required revenue can be configured.

The reference tax rates are evaluated first. The optimizer can therefore retain
the original policy when the search finds no improvement.

## Example environment

This application uses its own environment for the optimization and solver
dependencies. From the JCGEExamples repository root:

```sh
julia examples/StandardCGEPolicyOptimization/setup.jl
julia --project=examples/StandardCGEPolicyOptimization examples/StandardCGEPolicyOptimization/run.jl
```

The setup uses the current JCGEExamples checkout. JCGEOptimize 0.1.0 or newer,
JCGERuntime 0.1.7 or newer, and the other dependencies are loaded from the
registry. No local JCGEOptimize checkout is required. The generated local
manifest is ignored; optimization dependencies stay in the example environment.

## Results and validation

The default search uses Differential Evolution with a population of 24, seed 11,
and a hard limit of 400 model evaluations. Objective scaling affects the search's numerical
representation; reported utility remains in the original model units.

Each candidate must have a successful Ipopt termination and feasible primal
status. Both registered equation residuals and violations of the actual JuMP
constraints must be at most `1e-6`. The revenue constraint allows `1e-6` in its
original units. Numerically invalid candidates remain in the evaluation history
and are excluded from the reported optimum.

The selected policy is solved again independently and checked against the revenue
requirement. Its equilibrium is collected through JCGEOutput; the outer search
history is available through `JCGEOptimize.evaluation_rows`.

With the settings above, the tested search selected production-tax rates of
12.1247% on bread and 1.1699% on milk:

| Outcome | Reference | Selected policy |
|:--|--:|--:|
| Household utility index | 25.508490 | 25.519580 |
| Government revenue | 35.000000 | 35.058479 |

The largest equilibrium residual at the selected policy was `1.85e-13`.

To work with the returned objects:

```julia
include("examples/StandardCGEPolicyOptimization/StandardCGEPolicyOptimization.jl")
using .StandardCGEPolicyOptimization
using JCGEOptimize, JCGEOutput

result = run_example()
result.optimization.best.decisions
result.checked
evaluation_rows(result.optimization)
JCGEOutput.tidy(result.best_equilibrium)
```

Run the solver-backed application checks with:

```sh
julia --project=examples/StandardCGEPolicyOptimization examples/StandardCGEPolicyOptimization/test/runtests.jl
```

This example illustrates constrained policy optimization. The selected policy
is a feasible improvement within the declared search bounds; a finite heuristic
search does not guarantee a global optimum.

