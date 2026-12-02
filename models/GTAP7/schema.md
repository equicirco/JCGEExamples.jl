# GTAP7 input formats

`GTAP7` does not distribute GTAP data or GTAP source code. The bundled
`data/synthetic` directory is an open, internally balanced fixture used only
for package tests. A user holding an appropriately licensed GTAP aggregation
can create the same portable tables in another directory and pass it through
`data_dir`.

## Compact example tables

- `sets.csv`: `set,item`, with `region`, `product`, and `factor` members.
- `sam_<REGION>.csv`: one square regional SAM per `region`, with the product
  and factor labels listed in `sets.csv`, and the accounts `IDT`, `TRF`,
  `HOH`, `GOV`, `INV`, and `EXT`.
  `EXT` contains the region's transactions with other regions and ROW.
  Exports of transport services to the global pool are included in the
  transport commodity's `EXT` column. They are then identified separately
  by `margin_supply.csv` when forming composite demand.
- `trade.csv`: `id,product,origin,destination,value,delivery_wedge`.
  `value` is the producer-side base value of the route and `delivery_wedge`
  is the calibrated delivered/seller price ratio at unit seller and transport
  prices. It must equal one plus the route's transport requirements from
  `margins.csv`. Positive bilateral flows exhaust regional output; their
  delivered expenditure exhausts regional composite demand, including
  purchases by the transport pool.
  Use `ROW` for the external origin of imports or the external destination of
  exports. The external balance values goods flows at seller prices and
  credits the regional transport suppliers with receipts for freight on
  exports to `ROW`.
- `margins.csv`: `route,mode,coefficient`. Each mode is an existing produced
  commodity. The coefficient is the quantity of that transport service
  required per unit shipped. Omitted route/mode combinations require none.
- `margin_supply.csv`: `mode,region,value,elasticity`. Supply values at unit
  prices identify regional suppliers of each global transport service; their
  sum must equal all routes' calibrated requirements. Regional CES supply
  shares are calculated from these values. A positive sourcing elasticity
  is supplied for each mode, consistently across its suppliers. The exact
  unit-elastic limit is supported. Both margin files may be omitted when
  all delivery wedges equal one.
- `elasticities.csv`:
  `product,region,armington_elasticity,cet_elasticity,subpar,incpar`.
  `subpar` and `incpar` are GTAP's CDE substitution and expansion parameters
  for private demand. All four behavioural parameters must be strictly positive.
  `cet_elasticity` also accepts `Inf` for perfect transformation, as in the
  source baseline. A finite CET elasticity ψ maps to the power exponent
  `1 + 1/ψ`; `Inf` maps to the exact linear case with exponent one.

The first implementation uses a one-to-one product/activity correspondence.
The fixture has two regions and three products, including transport. Regional
SAMs are balanced with transport receipts and CIF-valued goods purchases.
Armington calibration uses delivered benchmark prices; transport-pool
purchases are added to the SAM's ordinary composite demand exactly once.
`trade_cost_multiplier` scales physical transport requirements on a selected
route with positive margins, following GTAP's trade-cost specification.

## Full-model parameter export

`load_full_data(data_dir)` reads an already calibrated GTAP Standard 7 export.
`full_model(; data_dir, residual_region=:NAmerica)` uses it to build the baseline
model. Use a region from the export for `residual_region`.

- `sets.csv` has columns `set,item`. Include nonempty sets for regions (`r`),
  commodities (`i`), activities (`a`), factors (`f`), mobile factors (`mf`),
  sector-specific factors (`sf`), transport modes (`m`), and transport-margin
  commodities (`marg`). Labels are case sensitive. Both factor subsets use
  members of `f`.
- Include the directories `benchmark/`, `elasticities/`, `taxes/`, `shares/`,
  `calibrated/`, `shifts/`, and `derived/`, each with CSV tables. These groups
  hold benchmark values, behavioral parameters, tax rates, calibrated shares,
  calibrated coefficients, technology shifts, and derived model inputs such as
  normalization factors, activity flags, and demand shares, respectively.
  Keep the complete set of parameter tables from the calibrated export.
- Each parameter goes in `<group>/<parameter>.csv`, with one row per index
  tuple and columns `index_1,index_2,...,value`. Number indices consecutively
  from one and keep each parameter's index order. A scalar uses only `value`.
  Values are numeric, and `Inf` is supported for perfect transformation.
- `benchmark/makb.csv` uses region, activity, and commodity as its indices.
  Every activity and commodity must appear in a positive make entry. If an
  activity–commodity pair is positive in any region, it must be positive in all
  regions. For example,
  `benchmark/vxsb.csv` uses exporter, commodity, importer, and
  `benchmark/vtwr.csv` adds transport mode as the fourth index.

The full export keeps activities and commodities separate and supplies the
calibration inputs used by the equations, including separate bilateral, tax,
and transport data. `full_model` builds a `RunSpec` from these inputs.

## Data boundary

The GTAP database is licensed. This package therefore contains neither GTAP
database extracts nor a reader for distribution formats. Dataset conversion is
deliberately separated from this model example; a future general importer can
be added only after the normalized contract has been exercised with licensed
data.
