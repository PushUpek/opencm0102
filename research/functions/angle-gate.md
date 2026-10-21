# 006F9F90: angle gate, x87 threshold, corridor output and actual RNG

[Instruction export](angle-gate-static.json),
[complete oracle/port report](../experiments/angle-gate-result.json),
[separate corridor report](../experiments/angle-corridor-result.json).

The port in `src/sim/geometry/angle_gate.odin` covers the entire function in
an explicit domain: pitch endpoints x=0..8,y=0..11, subject side equals match
side 0/1, nonaliasing optional output byte, normalized ordered cells, verified
RNG table/state and PC24/53/64. Numeric inputs on executed arithmetic paths
are signed f32 zero or magnitudes 2^-32..5000. The selected runtime angle-table
word is supplied explicitly; reconstruction of angle-table initialization is
outside this input contract. Current/selected angles preserve i16 bits and
short arithmetic, including synthetic values outside ordinary angle ranges.

## Data and control flow

The original selects a word at `B67C30 + 2*(signed dy + 24*signed dx)`.
Equal current player angle +19A returns success immediately: no threshold,
no output store and no RNG. Mode 0 otherwise chooses threshold 75. Every
nonzero mode calls original `006CB9B0` and executes the threshold arithmetic.

`006CB9B0` returns AL from side, signed source/target coordinates and, on its
last branch, the existing distance lookup compared strictly against 1.5.
The port's predicate is checked against the actual native AL, rather than
only the eventual clamped threshold (which could hide a wrong predicate).

Let attribute be signed player+10B, a/b the two f32 arguments, and d the exact
original distance-table f32. The native sequence is:

```
left = trunc(attribute*4 + a*10 + 60)  // predicate true
left = trunc(attribute*5 + a*10 + 40)  // predicate false
right = trunc((d-b)*20 - 50)
threshold = clamp(signed_low_word(left-right), 30, 135)
```

Each FMUL/FADD/FSUB rounds separately at the selected x87 PC; `__ftol` forces
truncation and restores CW. The fixed dyadic port uses exact f32 bits on a
2^-64 scale, preserves the actual operation order and never substitutes host
float64 arithmetic. Predicate/threshold calculations are skipped on paths
that do not execute them, retaining unused NaN/Inf fixture bits.

The original computes an absolute angle difference, tests its low signed
word against 180, optionally subtracts the full value from 360, then compares
low signed words strictly against the threshold. Preserve that sequence;
do not replace it with mathematical modulo for synthetic i16 extremes.

If the gate passes and output is present, original `006CBC00` writes its
byte count. The count is sign-extended **before squaring** into the RNG bound.
Original RNG at `006FA116` executes even for bound zero. Signed attribute
less than the RNG result rejects; the output byte has already been written.
Absent output skips both corridor and RNG. Otherwise incoming output bytes
are preserved, including equal-angle and rejected-angle paths.

## 006CBC00 -> 006CD330 mode 2

This raster is distinct from `006CC070`. Its horizontal and vertical paths
exclude the reordered final endpoint; equal points visit no cells. Diagonal
paths include both endpoints. The same major-axis/error rules otherwise
apply. All four original calls set the final mode byte of `006CD330` to 2.
That mode counts signed busy<=1 and signed slot>=0 with signed cell counts,
ordered duplicate pointers and byte accumulation. Other modes call
`006F5C30` and may clear fields; they are unreachable here and are not ported.
The cell predicate can reuse the verified normalized count primitive, while
the traversal remains a separate implementation.

Standalone original comparison: 839,808 cases across every pair of pitch
points, both sides, 12 cell patterns and three PC modes; no differences,
identical repeat, five detected mutations. There are 864 byte results >=128.
Original match bytes, RNG globals and x87 CW/TOP remain unchanged.

## Full original comparison and observation

Run `python3 tools/penalty_oracle/run_angle_gate.py`.
The private PE executes the entire original `006F9F90`, its original predicate,
side getter, raster/cell helper, ftol and RNG/CRT generator. Applicable absolute
operands are fingerprinted/rebased. Observers capture the actual predicate AL,
actual DI threshold and actual RNG argument/result/state. The two small
instruction observers replay the displaced instructions; the RNG observer
calls the actual original generator. These are observations, not substituted
predicates or fabricated draws. The shared loader patches an unused penalty
fragment, outside this closure.

**98,304 cases, zero differences**, identical repeat. Measured coverage:

- 22,710 actual RNG calls; 3,318 have bound zero.
- Nine signed-negative corridor counts; maximum observed bound 15,376.
- 87,315 observed thresholds and 399 true predicate results.
- 283 input cases produce precision-dependent outputs across PC modes.
- 40,902 accepted results; byte outputs, preserved values and all RNG fields
  are compared, including unused zero draw slots.
- Ten mutations cover acceptance, output byte, threshold, final state,
  predicate AL, draw count, bound, result and before/after draw states.

Native checks preserve the full 64 KiB match and x87 CW/TOP per invocation.
Mode 0, nonzero modes 1/255, optional output, equal angles, threshold boundaries,
byte overflow, short extremes, distance values, table wrap and unused NaN/Inf
are included. No live equality, full `006C6A30` equality, or angle-table
initialization equality is claimed. The subsequent shared chain
`006CB780 -> 006FA1E0 / 006F4650` now has its own complete bounded-domain
[oracle and port](goal-predicate.md), reusing the literal angle comparison.

## Source side in the composed caller

The optional `box_side` / `has_box_side` input separates the source record side
used by 006CB9B0 from match side used by corridor logic. The full caller supplies
it explicitly; existing callers retain the default match-side behavior.
