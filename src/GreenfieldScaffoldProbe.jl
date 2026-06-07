"""
    GreenfieldScaffoldProbe

One-line description of `GreenfieldScaffoldProbe` — replace this docstring with the
package's real purpose. The module docstring matters: the test suite gates on
`Base.Docs.undocumented_names`, so every exported name (and this module) must
be documented.
"""
module GreenfieldScaffoldProbe

using DispatchDoctor: @stable

export greet

# DispatchDoctor wraps every function defined inside this block with a
# return-type-stability check. `default_mode="disable"` makes that a no-op for
# downstream users (zero overhead); `test/runtests.jl` flips it to `"error"`
# via Preferences for the test run only, turning instabilities into hard
# failures. Keep package code inside this block so the check covers it.
@stable default_mode = "disable" begin
    """
        greet(who) -> String

    Return a friendly greeting addressed to `who`.

    Placeholder API for the freshly scaffolded package — replace it with the
    real surface. It is return-type stable on purpose so the DispatchDoctor
    gate passes out of the box.
    """
    greet(who::AbstractString) = "Hello, " * who * "!"
end # @stable

end # module GreenfieldScaffoldProbe
