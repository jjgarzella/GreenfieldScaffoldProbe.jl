# Enable DispatchDoctor's return-type-stability checks for THIS test run only.
# Preferences are keyed by the *package under test* (not by DispatchDoctor), and
# must be set BEFORE the package is imported so they are compiled in. In `src/`
# the package wraps its code in `@stable default_mode="disable"`, so downstream
# users pay nothing; here we flip it to a hard error. `codegen_level="min"`
# keeps precompilation cheap (less helpful error messages, same enforcement).
using Preferences: set_preferences!
set_preferences!(
    "GreenfieldScaffoldProbe",
    "dispatch_doctor_mode" => "error",
    "dispatch_doctor_codegen_level" => "min";
    force=true,
)

using Test
using GreenfieldScaffoldProbe

using Aqua
using JET
using ExplicitImports

# Bind the module under test to a short local name. The gate calls below take the
# module as an argument; with a long package name some would run past the
# formatter margin and blue would rewrap them on the first `pre-commit run`,
# turning the freshly scaffolded repo's required pre-commit CI red. Keeping the
# name off those breakable lines makes this file blue-idempotent for any package
# name length (the package name stays only in unbreakable strings above).
M = GreenfieldScaffoldProbe

@testset "GreenfieldScaffoldProbe.jl" begin

    # --- AUTOMATIC tier: hard gates that work on a day-one scaffold ----------

    @testset "Aqua — quality assurance" begin
        # Ambiguities, unbound args, undefined exports, [compat] existence,
        # stale deps, [extras]/[targets] correctness, type piracy, ...
        Aqua.test_all(M)
    end

    @testset "JET — error analysis" begin
        # Abstract-interpretation pass for latent errors. `target_modules`
        # restricts reports to this package (not its dependencies).
        JET.test_package(M; target_modules=(M,))
    end

    @testset "ExplicitImports" begin
        # No umbrella `check()` exists — call the granular checks. Each returns
        # `nothing` on success and throws an informative error on failure.
        @test ExplicitImports.check_no_implicit_imports(M) === nothing
        @test ExplicitImports.check_no_stale_explicit_imports(M) === nothing
        @test ExplicitImports.check_all_explicit_imports_via_owners(M) === nothing
        @test ExplicitImports.check_all_explicit_imports_are_public(M) === nothing
        @test ExplicitImports.check_all_qualified_accesses_via_owners(M) === nothing
        @test ExplicitImports.check_all_qualified_accesses_are_public(M) === nothing
        @test ExplicitImports.check_no_self_qualified_accesses(M) === nothing
    end

    # `Base.Docs.undocumented_names` is a Base function added in Julia 1.11, so
    # version-guard it; on older Julia the gate is simply absent (no extra dep).
    @static if VERSION >= v"1.11"
        @testset "undocumented names" begin
            @test isempty(Base.Docs.undocumented_names(M))
        end
    end

    # --- Your package's own tests --------------------------------------------
    # The DispatchDoctor gate above only fires when a `@stable` function is
    # CALLED, so exercise the real API here as it grows:
    #
    #     @testset "greet" begin
    #         @test greet("world") == "Hello, world!"
    #     end

    # --- TARGETED tier: author-as-you-go scaffolds ---------------------------
    # AllocCheck — allocation-freedom for hot, type-stable kernels. Live-included
    # but inert (no active @testset) so the suite never goes vacuously green.
    include("alloccheck_tests.jl")

    # JET optimization analysis (`@test_opt`) — complementary to the error pass
    # above: it flags runtime dispatch / type instability at specific call
    # sites. Uncomment and target real entry points once they exist:
    #
    #     @testset "JET — optimization analysis" begin
    #         @test_opt greet("world")
    #     end
end
