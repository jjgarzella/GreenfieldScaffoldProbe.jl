# AllocCheck — TARGETED-tier scaffold (allocation-freedom for hot kernels).
#
# This file is live-`include`d by runtests.jl, but everything below is
# COMMENTED OUT on purpose. A greenfield package has no hot kernels to guard
# yet, and an active-but-empty `@testset` would report VACUOUSLY GREEN — so the
# scaffold stays inert until there are real checks to write. Author them here as
# concrete-typed entry points appear, then uncomment.
#
# AllocCheck proves a function performs ZERO heap allocations for a given,
# fully-concrete set of argument types — the one failure mode that type
# stability (DispatchDoctor / JET) cannot catch: code that is type-stable yet
# still allocates. That distinction is what earns it a separate gate for the
# finite-field / GPU hot paths this pack targets.
#
# Pattern:
#
#     using AllocCheck
#
#     @testset "AllocCheck — no allocations" begin
#         # `@check_allocs` wraps the real, concretely-typed kernel; the wrapped
#         # function throws `AllocCheckFailure` at call time if its body allocates.
#         @check_allocs check_add(a, b) = a + b
#         @test check_add(1.0, 2.0) == 3.0                        # scalar: must not allocate
#         @test_throws AllocCheckFailure check_add([1.0], [2.0])  # array: expected to trip
#     end
