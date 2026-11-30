using Test
using JCGEOptimize
using JCGEOutput

include(joinpath(@__DIR__, "..", "StandardCGEPolicyOptimization.jl"))
using .StandardCGEPolicyOptimization

@testset "StandardCGE policy optimization" begin
    setup = problem()
    @test setup.baseline.valid
    @test isapprox(setup.baseline.revenue, 35.0; atol = 1e-6)
    candidate = tax_spec(setup.reference, (tax_bread = 0.12, tax_milk = 0.08))
    for block in candidate.model.blocks
        if block.name in (:government, :transformation)
            @test block.params.tau_z[:BRD] == 0.12
            @test block.params.tau_z[:MLK] == 0.08
        end
    end
    original = only(block for block in setup.reference.model.blocks if block.name == :government)
    @test original.params.tau_z[:BRD] == setup.initial.tax_bread

    # Exercise actual equilibrium solves with the full default example settings.
    function progress(record)
        if record.id % 100 == 0
            println("Evaluated candidate ", record.id, "; feasible = ", record.feasible)
            flush(stdout)
        end
    end
    result = run_example(; callback = progress)
    best = result.optimization.best
    @test best.feasible && result.checked.valid
    @test all(0.0 <= value <= 0.30 for value in values(best.decisions))
    @test result.checked.revenue >= result.revenue_floor - 1e-6
    @test result.checked.utility >= result.baseline.utility - 1e-7
    @test result.checked.max_residual <= 1e-6
    @test isapprox(result.checked.utility, only(best.objectives); atol = 1e-7)
    @test length(result.optimization.evaluations) <= 400
    @test first(result.optimization.evaluations).decisions == setup.initial
    @test getfield.(result.optimization.evaluations, :id) == collect(1:length(result.optimization.evaluations))
    @test occursin("DE", result.optimization.metadata.algorithm)
    @test length(evaluation_rows(result.optimization)) == length(result.optimization.evaluations)
    @test !isempty(JCGEOutput.tidy(result.best_equilibrium))
    @test all(record.outcome.max_residual <= 1e-6
        for record in result.optimization.evaluations if record.status == :valid)

    println("Reference utility = ", result.baseline.utility)
    println("Best taxes = ", best.decisions)
    println("Best utility = ", result.checked.utility)
    println("Revenue = ", result.checked.revenue,
        "; maximum equilibrium residual = ", result.checked.max_residual)
end

