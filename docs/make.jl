using Documenter
using JCGEExamples

makedocs(
    sitename = "JCGEExamples",
    format = Documenter.HTML(
        prettyurls = get(ENV, "CI", "false") == "true",
        mathengine = MathJax(),
        assets = [
        "assets/favicon.ico",
        "assets/logo.css",
        "assets/deepwiki-chat.css",
        "assets/deepwiki-chat.js",
        "assets/logo-theme.js",
    ]
    ),
    pages = [
        "Home" => "index.md",
        "Usage" => "usage.md",
        "Applications" => [
            "Policy optimization" => "applications/StandardCGEPolicyOptimization.md",
        ],
        "API" => "api.md",
        "Models" => "models.md",
        "Model Pages" => [
            "SimpleCGE" => "models/SimpleCGE.md",
            "StandardCGE" => "models/StandardCGE.md",
            "LargeCountryCGE" => "models/LargeCountryCGE.md",
            "TwoCountryCGE" => "models/TwoCountryCGE.md",
            "MonopolyCGE" => "models/MonopolyCGE.md",
            "QuotaCGE" => "models/QuotaCGE.md",
            "ScaleEconomyCGE" => "models/ScaleEconomyCGE.md",
            "DynCGE" => "models/DynCGE.md",
            "CamCGE" => "models/CamCGE.md",
            "CamMGE" => "models/CamMGE.md",
            "CamMCP" => "models/CamMCP.md",
            "KEHOMGE" => "models/KEHOMGE.md",
            "KorCGE" => "models/KorCGE.md",
            "KorMCP" => "models/KorMCP.md",
            "GTAP7" => "models/GTAP7.md",
            "GTAP7MCP" => "models/GTAP7MCP.md",
        ],
        "Citation" => "citation.md"
    ],
)


deploydocs(
    repo = "github.com/equicirco/JCGEExamples.jl",
    versions = ["stable" => "v^", "v#.#", "dev" => "dev"],
)
