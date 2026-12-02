# StandardCGE policy optimization

This example uses JCGEOptimize to choose the production-tax rates on bread and
milk in [StandardCGE](StandardCGE.md). Differential Evolution from Metaheuristics.jl
searches over policies, while Ipopt solves the equilibrium for each candidate.

## Economic problem

The objective is to maximize household utility while raising at least the
reference government's revenue:

```math
\max_{\tau_{\mathrm{BRD}},\tau_{\mathrm{MLK}}} U\bigl(X^p(\tau)\bigr)
\quad\text{subject to}\quad R(\tau) \geq R_0.
```

Each production-tax rate applies to the producer-price value of output, giving
revenue `tau_z[i] * pz[i] * Z[i]`. Total government revenue also includes direct
tax and tariffs. The reference revenue is 35 in the model's fixed labour-wage
numeraire. The default tax bounds are 0–30% on both goods.

Changing the mix of taxes can increase household utility while maintaining
revenue. The equations, calibration data, direct tax, tariffs, and saving and
trade closures remain those of StandardCGE.

## Usage

The example is included in JCGEExamples and uses its registered dependencies:

```julia
using JCGEExamples.StandardCGEPolicyOptimization
using JCGEOptimize, JCGEOutput

spec = model()
result = run_example()
result.optimization.best.decisions
result.checked
evaluation_rows(result.optimization)
JCGEOutput.tidy(result.best_equilibrium)
```

`model()` returns the inner CGE specification using the bundled StandardCGE
calibration. `problem()` constructs the outer policy optimization, and
`run_example()` runs its Differential Evolution search.

The default search uses a population of 24, seed 11, and at most 400 model
evaluations. `run_example` accepts `population`, `seed`, `max_evaluations`,
`tax_upper`, and `revenue_floor` keywords. The revenue floor defaults to revenue
in the reference equilibrium. The original tax rates are evaluated first.

## Results and validation

With the default settings, the tested search selected production-tax rates of
10.4099% on bread and 2.5128% on milk:

| Outcome | Reference | Selected policy |
|:--|--:|--:|
| Household utility index | 25.508490 | 25.522341 |
| Government revenue | 35.000000 | 35.051539 |

Each candidate requires a successful Ipopt termination, a feasible primal
status, and equation and constraint residuals at most `1e-6`. The revenue
constraint allows `1e-6` in its original units. The selected policy is solved
again independently and checked before its equilibrium is collected through
JCGEOutput. The largest residual at the selected policy was `2.42e-12`.

These checks are included in the package tests. A finite heuristic search
provides a feasible improvement within the declared bounds and does not
guarantee a global optimum.

## API

```@autodocs
Modules = [JCGEExamples.StandardCGEPolicyOptimization]
Order = [:function]
```
