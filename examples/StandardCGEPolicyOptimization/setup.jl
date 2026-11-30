using Pkg

const EXAMPLE_DIR = @__DIR__
const EXAMPLES_DIR = dirname(dirname(EXAMPLE_DIR))

Pkg.activate(EXAMPLE_DIR)
Pkg.develop(PackageSpec(path = EXAMPLES_DIR))
Pkg.instantiate()
