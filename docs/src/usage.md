# Usage

`JCGEExamples` provides reference models ported from the literature.

```julia
using JCGEExamples
result = JCGEExamples.StandardCGE.solve()
```

Each model exposes `model`, `baseline`, `solve`, and usually `datadir`.

The [StandardCGE policy optimization example](models/StandardCGEPolicyOptimization.md)
chooses production taxes while maintaining government revenue:

```julia
using JCGEExamples.StandardCGEPolicyOptimization
result = run_example()
result.optimization.best.decisions
```

## Models
See the full list and equation pages in the Models section.
