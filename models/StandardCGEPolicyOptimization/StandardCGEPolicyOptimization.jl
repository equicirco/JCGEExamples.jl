"""
`JCGEExamples.StandardCGEPolicyOptimization` demonstrates constrained
production-tax optimization around the StandardCGE model using Differential Evolution.
"""
module StandardCGEPolicyOptimization

import ..StandardCGE
using JCGEOptimize
using JCGEOutput
using JCGERuntime
using JuMP
import Ipopt
import Metaheuristics

export model, tax_spec, evaluate_policy, problem, run_example

const GOODS = (:BRD, :MLK)
const TAX_NAMES = (:tax_bread, :tax_milk)
const INNER_OPTIMIZER = JuMP.optimizer_with_attributes(Ipopt.Optimizer,
    "print_level" => 0, "sb" => "yes", "tol" => 1e-9)

"""
    model() -> RunSpec

Build the inner CGE specification using the bundled StandardCGE calibration.
`problem()` constructs the outer policy optimization around this specification.
"""
model() = StandardCGE.model(; sam_path = joinpath(StandardCGE.datadir(), "sam_2_2.csv"))

"""Copy the reference specification and set production taxes in every affected block."""
function tax_spec(reference, decisions)
    spec = deepcopy(reference)
    for block in spec.model.blocks
        if block.name in (:government, :transformation)
            taxes = block.params.tau_z
            for (good, name) in zip(GOODS, TAX_NAMES)
                taxes.data[taxes.index[good]] = Float64(getproperty(decisions, name))
            end
        end
    end
    return spec
end

"""Solve one candidate with Ipopt and return compact, independently checked outcomes."""
function evaluate_policy(reference, decisions; residual_tolerance = 1e-6, retain_run = false)
    run = JCGERuntime.run!(tax_spec(reference, decisions); optimizer = INNER_OPTIMIZER,
        tol = residual_tolerance)
    model = run.context.model
    status = JuMP.termination_status(model)
    solved = status in (JuMP.MOI.OPTIMAL, JuMP.MOI.LOCALLY_SOLVED) &&
        JuMP.primal_status(model) == JuMP.MOI.FEASIBLE_POINT
    if !solved
        outcome = (valid = false, termination = string(status), max_residual = Inf,
            utility = NaN, revenue = NaN, bread = NaN, milk = NaN)
        return retain_run ? (outcome = outcome, run = run) : outcome
    end
    # Check the built JuMP constraints as well as the registered runtime residuals.
    violations = JuMP.primal_feasibility_report(model; atol = 0.0)
    residual = max(run.summary.max_abs, maximum(values(violations); init = 0.0))
    value_of(name) = JuMP.value(run.context.variables[name])
    revenue = value_of(:Td) + sum(value_of(Symbol(:Tz_, good)) +
        value_of(Symbol(:Tm_, good)) for good in GOODS)
    outcome = (valid = isfinite(residual) && residual <= residual_tolerance,
        termination = string(status), max_residual = residual,
        utility = JuMP.objective_value(model), revenue = revenue,
        bread = value_of(:Xp_BRD), milk = value_of(:Xp_MLK))
    return retain_run ? (outcome = outcome, run = run) : outcome
end

"""
Create a production-tax optimization around the existing StandardCGE model.
The revenue floor defaults to reference revenue; other inputs and closures use
the original model. Tax bounds are illustrative and configurable.
"""
function problem(; revenue_floor = nothing, tax_upper = 0.30,
    residual_tolerance = 1e-6, revenue_tolerance = 1e-6)
    reference = model()
    government = only(block for block in reference.model.blocks if block.name == :government)
    initial = NamedTuple{TAX_NAMES}(Tuple(government.params.tau_z[good] for good in GOODS))
    baseline = evaluate_policy(reference, initial; residual_tolerance)
    baseline.valid || error("StandardCGE reference did not satisfy the numerical acceptance criteria")
    floor = revenue_floor === nothing ? baseline.revenue : Float64(revenue_floor)
    isfinite(floor) && floor > 0 || throw(ArgumentError("Revenue floor must be finite and positive"))
    decisions = [DecisionVariable(name; lower = 0.0, upper = tax_upper,
        initial = initial[name]) for name in TAX_NAMES]
    outer = OptimizationProblem(decisions,
        d -> evaluate_policy(reference, d; residual_tolerance);
        objectives = [Objective(:household_utility, o -> o.utility;
            sense = :max, scale = baseline.utility)],
        constraints = [OutcomeConstraint(:government_revenue, o -> o.revenue;
            lower = floor, upper = Inf, tolerance = revenue_tolerance, scale = floor)],
        isvalid = o -> o.valid)
    return (problem = outer, reference = reference, baseline = baseline,
        initial = initial, revenue_floor = floor, residual_tolerance = residual_tolerance)
end

"""
Run Differential Evolution and independently verify the selected policy.
The returned `best_equilibrium` uses JCGEOutput's existing Results representation;
`evaluation_rows` exports the optimization history as a plain table.
"""
function run_example(; population = 24, seed = 11, max_evaluations = 400,
    callback = record -> nothing, kwargs...)
    population >= 4 || throw(ArgumentError("Differential Evolution requires a population of at least four"))
    setup = problem(; kwargs...)
    backend = MetaheuristicsBackend(options -> Metaheuristics.DE(N = population, options = options);
        seed = seed, max_evaluations = max_evaluations)
    result = optimize(setup.problem, backend; callback)
    result.best === nothing && error("Search found no feasible policy; inspect its evaluation records")
    checked = evaluate_policy(setup.reference, result.best.decisions;
        residual_tolerance = setup.residual_tolerance, retain_run = true)
    checked.outcome.valid || error("The selected policy failed its independent repeat solve")
    checked.outcome.revenue >= setup.revenue_floor - only(setup.problem.constraints).tolerance ||
        error("The selected policy failed the repeated revenue check")
    best_equilibrium = JCGEOutput.collect_results(checked.run;
        metadata = Dict{Symbol,Any}(:example => "StandardCGE policy optimization",
            :seed => seed, :taxes => result.best.decisions))
    return (optimization = result, baseline = setup.baseline,
        revenue_floor = setup.revenue_floor, checked = checked.outcome,
        best_equilibrium = best_equilibrium)
end

end # module
