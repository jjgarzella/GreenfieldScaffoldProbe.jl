using GreenfieldScaffoldProbe
using Documenter

# Bind the module to a short local name. The `setdocmeta!` / `deploydocs` calls
# below would otherwise run past the formatter margin for a long package name,
# and blue would rewrap them on the first `pre-commit run` — making the freshly
# scaffolded repo's required pre-commit CI red. Keeping the package name off
# those breakable call lines (it stays only in unbreakable strings) makes this
# file blue-idempotent regardless of how long the package name is.
M = GreenfieldScaffoldProbe

# `setdocmeta!` runs every `jldoctest` block in this module's DOCSTRINGS with the
# package already imported, so those examples need no explicit `using` line
# (doctests in standalone pages like index.md set up their own imports). Doctests
# are gated on (`doctest = true` below) — a failing example fails the docs build.
setup = :(using GreenfieldScaffoldProbe)
DocMeta.setdocmeta!(M, :DocTestSetup, setup; recursive=true)

makedocs(;
    modules=[M],
    authors="GreenfieldScaffoldProbe contributors",
    sitename="GreenfieldScaffoldProbe.jl",
    format=Documenter.HTML(;
        canonical="https://jjgarzella.github.io/GreenfieldScaffoldProbe.jl",
        edit_link="main",
        assets=String[],
    ),
    pages=["Home" => "index.md"],
    doctest=true,
)

# Best-effort: with no deploy credentials configured, deploydocs is a no-op, so
# the docs build stays green on a fresh clone (see Documentation.yml). The repo
# URL is bound first so the call line stays short (see the note above `M`).
repo = "github.com/jjgarzella/GreenfieldScaffoldProbe.jl"
deploydocs(; repo, devbranch="main")
