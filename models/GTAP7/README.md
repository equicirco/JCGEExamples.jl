# GTAP7

Independent, data-driven implementation of the core structure of the GTAP
Standard 7 model. It is being developed directly from the published GTAP
theory and documentation, with no dependency on another implementation.

The current layer includes regional production, GTAP's non-homothetic CDE
private demand, differentiated bilateral sourcing and sales, regional external
accounts, a global transport-service pool, and a global saving--investment
closure. It solves as an equality/NLP system with Ipopt. Declared
counterfactuals cover regional factor endowments,
productivity, output and direct taxes, private and government preferences,
private saving, and the delivery cost of one bilateral trade route. The bundled
two-region/three-product data (agriculture, manufacturing, and transport) are
synthetic and test calibration, closure, and scenario execution.

The fixture retains perfect transformation (`cet_elasticity = Inf`) from the
source baseline. Finite elasticities are supported with the CET power exponent
`1 + 1/ψ`, so elasticity two gives exponent 1.5. These sales-allocation
parameters are calibrated separately from the Armington CES parameters.

```julia
shock = scenario(:factor_endowment;
    endowment_region=:EAST,
    endowment_factor=:LABOUR,
    endowment_multiplier=1.10)

trade_cost = scenario(:trade_cost;
    trade_route=:MANUF_EAST_WEST,
    trade_cost_multiplier=1.10)
```

`trade_cost` multiplies the transport services required per unit shipped on
the selected route. Delivered prices equal seller prices plus those services'
cost. Following GTAP's trade-margin equations, a global pool purchases the
services from regional producers using CES sourcing. Every delivery payment
therefore finances production and enters the commodity accounts.

GTAP data are licensed and are not included. See [schema.md](schema.md) for
the normalized input tables expected from a user-supplied licensed aggregation.

Reference: Hertel, T. W. (ed.), *Global Trade Analysis: Modeling and
Applications*, Cambridge University Press, 1997.
