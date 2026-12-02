# JCGEExamples Changelog
All notable changes to this project will be documented in this file.
Releases use semantic versioning as in 'MAJOR.MINOR.PATCH'.

## Change entries
Added: For new features that have been added.
Changed: For changes in existing functionality.
Deprecated: For once-stable features removed in upcoming releases.
Removed: For features removed in this release.
Fixed: For any bug fixes.
Security: For vulnerabilities.

## [0.2.2] - 2026-11-30
### Added
- StandardCGEPolicyOptimization: constrained production-tax optimization using
  Differential Evolution through JCGEOptimize, with documentation and solver-backed tests.
- Document the full GTAP7 input format and add an optional baseline build
  check for a local calibrated export.

### Fixed
- Use the bundled StandardCGE calibration for that example's no-argument calls,
  while preserving explicitly supplied SAM files and tables.
- Give the policy-optimization example its own exported `model()` entry point.
- Require JCGERuntime 0.1.7 for JuMP expression-sum compatibility.
- Correct compact GTAP7 CET calibration and retain perfect transformation in
  the source baseline. Require JCGEBlocks 0.1.8 for the corrected generic CET blocks.
- Account for GTAP7 delivery costs through explicit transport services and
  credit regional suppliers for freight paid by buyers outside the model.
- Pass scenario arguments correctly in the optional GTAP7 solver tests.
- Use the selected KEHOMGE starting prices to reproduce three distinct solutions.

## [0.2.1] - 2026-09-22
### Added
- GTAP7MCP: a PATH/MCP companion to the compact GTAP7 example, sharing its synthetic fixture and declared counterfactuals.

## [0.2.0] - 2026-09-21
### Added
- GTAP7: an independent, data-driven implementation of the core GTAP Standard 7 multi-region structure, using a normalized input contract and an open synthetic fixture.
- Declared GTAP7 counterfactuals for regional factor endowments, productivity, output and direct taxes, private and government demand preferences, private saving, and bilateral delivery costs.
- GTAP7 documentation, input-schema documentation, and construction and solver-backed scenario tests.

## [0.1.0] - 2026-01-22
### Added
- Project layout for JCGE example submodules and model resources.
- Example model suite: StandardCGE, SimpleCGE, LargeCountryCGE, TwoCountryCGE, MonopolyCGE, QuotaCGE, ScaleEconomyCGE, DynCGE.
- Cameroon models: CamCGE (CGE), CamMGE (MPSGE), CamMCP (MCP).
- KEHOMGE multiple-equilibria model and Korea CGE/MCP variants.
- Model equation dumps and documentation pages per model.
- CI workflows for core tests, solver tests, and solution comparison.
