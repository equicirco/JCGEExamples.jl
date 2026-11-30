include("StandardCGEPolicyOptimization.jl")
using .StandardCGEPolicyOptimization

function progress(record)
    if record.id == 1 || record.id % 50 == 0
        println("Candidate ", record.id, ": status=", record.status,
            ", feasible=", record.feasible)
        flush(stdout)
    end
end

result = run_example(; callback = progress)
println("Reference utility: ", result.baseline.utility)
println("Required government revenue: ", result.revenue_floor)
println("Selected production taxes: ", result.optimization.best.decisions)
println("Selected utility: ", result.checked.utility)
println("Selected government revenue: ", result.checked.revenue)
println("Model evaluations: ", length(result.optimization.evaluations))
println("Search termination: ", result.optimization.stop_reason)
println("Maximum equilibrium residual at the selected policy: ", result.checked.max_residual)
