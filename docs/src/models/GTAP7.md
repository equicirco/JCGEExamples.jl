# GTAP7

`GTAP7` is an independent, data-driven implementation of the core GTAP
Standard 7 economic structure. The bundled dataset is a small open synthetic
fixture; licensed GTAP data are neither included nor read directly.

```julia
using JCGEExamples.GTAP7

spec = GTAP7.baseline()
result = GTAP7.solve()

shock = GTAP7.scenario(:factor_endowment;
    endowment_region=:EAST,
    endowment_factor=:LABOUR,
    endowment_multiplier=1.10)

trade_cost = GTAP7.scenario(:trade_cost;
    trade_route=:MANUF_EAST_WEST,
    trade_cost_multiplier=1.10)
```

The equality/NLP layer represents regional production, GTAP's non-homothetic
CDE private demand, bilateral Armington sourcing and CET sales allocation,
regional external accounts, transport services, and global saving--investment
allocation. The validated counterfactual layer supports selected regional factor endowments,
productivity, output and direct taxes, private and government preferences,
private saving, and a transport-cost change on one trade route. GTAP-specific
production nests and tariff accounting remain later extensions. The same
compact scope is available as the [GTAP7MCP](GTAP7MCP.md) PATH/MCP formulation.

The synthetic fixture follows the source baseline's perfect-transformation
assumption (`cet_elasticity = Inf`). This uses an exact linear transformation
and equal marginal sales revenues across active destinations. For a finite
CET elasticity ψ, calibration uses the power exponent `1 + 1/ψ` (1.5 when
ψ is two), separately from Armington CES calibration.

Transport follows GTAP's trade-margin structure: services required per unit
shipped are purchased from a global pool, which sources them from regional
transport producers using CES demand. The delivered price is the seller price
plus transport cost. Transport purchases enter regional commodity balances,
so delivery payments equal suppliers' receipts.

The synthetic fixture has two regions and three products: agriculture,
manufacturing, and transport. Four cross-border goods routes each require
0.1 units of transport per unit shipped. Regional suppliers each provide six
units at calibration. `trade_cost_multiplier=1.10` increases that route's
transport requirement by 10%; the delivered price also responds to equilibrium
seller and transport prices. These equations correspond to GTAP's
`xwmgeq`, `xtmgeq`, `xatmgeq`, `ptmgeq`, and `pmcifeq` trade-margin conditions.

## Full GTAP7 model

Use `full_model` with a local, calibrated GTAP Standard 7 parameter export. It
builds a baseline `RunSpec` with separate activities and commodities, the make
matrix, bilateral flows, transport margins, tax accounts, and the GTAP capital
closure. Call `load_full_data(data_dir)` to inspect the parsed parameter tables.
The directory layout and CSV conventions are in the [GTAP7 input formats](https://github.com/equicirco/JCGEExamples.jl/blob/main/models/GTAP7/schema.md).

```julia
using JCGEExamples.GTAP7

spec = GTAP7.full_model(; data_dir="/path/to/gtap-export", residual_region=:NAmerica)
```

Choose `residual_region` from the export's region labels. To include the full
baseline build check, run this from the repository root with an absolute path
to the export.

```sh
JCGE_GTAP7_FULL_DATA_DIR="/path/to/gtap-export" \
JCGE_GTAP7_FULL_RESIDUAL_REGION=NAmerica \
julia --project=. -e 'using Pkg; Pkg.test()'
```

The check compiles the baseline equations and reports their residuals at the
starting values constructed from the export. Reproducing the benchmark requires a separate
equilibrium solve and comparison with the benchmark values.
