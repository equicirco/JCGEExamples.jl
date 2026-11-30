# Usage

`JCGEExamples` provides reference models ported from the literature.

```julia
using JCGEExamples
result = JCGEExamples.StandardCGE.solve()
```

Each model exposes `model`, `baseline`, `solve`, and usually `datadir`.

## Models
See the full list and equation pages in the Models section.

## Optimization applications

The [StandardCGE policy optimization](@ref) application demonstrates an outer
policy search using Differential Evolution with the registered JCGEOptimize
package. It keeps optimization dependencies in a separate example environment.
