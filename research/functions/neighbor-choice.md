# 006BCE80: complete flags-0 neighbor choice

[Full 566-instruction export](neighbor-choice-static.json),
[oracle/port report](../experiments/neighbor-choice-result.json).
Port: `src/sim/geometry/neighbor_choice.odin`, exact score arithmetic in
`src/sim/numeric/neighbor_score.odin`.

The single `006C6A30` call at `006C72C4` passes literal flags **0**. This
contract covers every reachable path for that value, including both real
RNG calls, early unchanged outputs, no-choice results, tactical restrictions,
ordered cells, nearest-distance scans, scoring and tie behavior. Other flags
reach additional predicates/attributes/RNG and are explicitly outside this
caller-specific oracle; they are not replaced with stubs.

## Inputs and early paths

ECX is match, then subject, output-x pointer, output-y pointer and flags on
stack (RET 10). Normalized inputs retain all 40 roster entries used by the
closure: signed slot/side/x/y, raw busy and null/current-match identity; two
word-tactics tables; 108 ordered cells for each side with signed counts and
11 candidate identities; subject+105/+107; incoming output bytes; RNG state,
verified original table and x87 PC. Distinct output pointers are required.
Subject and used nearest-distance coordinates are pitch-valid. Cell capacity
is 11; duplicate pointers retain their order and count separately.

If subject+107 is zero and +105 is also zero, return AL=0 without writing
output bytes or consuming RNG. Otherwise +107 zero invokes original RNG(6)
at `006BCEEC` then `006BCEF5`; their result difference initializes the score.
Any nonzero +107, including raw 80/FF, skips those draws and uses zero noise.
Upper EAX bits are undefined and outside the return contract.

## Candidate order and eligibility

Visit y from source-y-1 through source-y+1 and, inside each row, x from
source-x-1 through source-x+1, skipping coordinates outside the pitch.
The current cell is included for flags 0. The opposing side is side==0.
A subject tactical word containing both a bit in mask 0030 and a bit in 0880
prevents moves from outside x=2..6 into that central band. The port reads
subject words directly from the passed match table, as the original does;
subject's null match field does not suppress this direct lookup.

For each candidate cell, scan positive signed cell counts. Count entries
with signed slot>=0 and signed busy<2, including negative busy values. If at
least one qualifies, subtract twice the squared count from the noise.
Otherwise find the minimum original distance to an active opposite-roster
entry whose tactical word has **bit 0 clear** (not merely word!=1). Null
match or slots>=11 obtain word zero. Exact zero distance stops that scan;
no eligible entries retain distance 5000. Add the squared minimum distance
to the noise.

Backward candidates subtract double 4.5; equal-y candidates add 0.5; other
forward candidates add 4.0. Non-backward candidates can additionally receive
3.5 for central x at either end region and 3.0 for the original center/stay
conditions. Movement farther outward can subtract three times the source
horizontal distance from x=4. These rules are literal numeric conditions;
no football event meaning is assigned.

## x87 and tie semantics

The score remains extended through the candidate's FMUL/FADD/FSUB/FISUB
sequence, with each operation rounded at PC24/53/64. The previous best is
stored as **f32**, initially 7.5. A new extended score **greater than or equal
to** that f32 best replaces it and stores the score as f32. Consequently a
mathematically equal candidate may compare below a previously rounded-up
best in PC53/64, while PC24 may see a tie and replace it. Comparing only final
coordinates or using a host double accumulator would miss real behavior.

The port uses exact dyadics on a 2^-48 grid. Original f32 distance values
are zero or >=1; their squared values are exactly representable on this grid
before the explicit PC round. The best is explicitly rounded to 24 bits when
stored. Encoding that already rounded value as f32 is exact.

Normal completion writes selected y then x. If nothing reaches 7.5, write
FF/FF and return AL=0. Otherwise return AL=1. This differs from the early
attribute guard, which preserves incoming output bytes.

## Original observation and reproduction

Run `python3 tools/penalty_oracle/run_neighbor_choice.py`.
The private PE executes the entire original flags-0 function and actual
`00714D30`, `00717410 -> 006C38C0`, `006F09B0`, PRNG and CRT generator.
Applicable constant operands are fingerprinted/rebased; the shared loader
also patches an unused penalty fragment outside this closure.

Four observers capture actual execution. Two record original RNG calls and
call the actual original generator. The candidate-entry observer preserves
registers/flags and replays the displaced MOVSX. The score observer saves and
reloads ST0 as an exact 10-byte x87 value, captures the previous f32 best,
then replays the displaced FCOM/FNSTSW. It does not calculate a substitute
score or alter the original comparison. CW/TOP and the full match/tactics
are checked. Both repeat corpora are byte-identical.

**12,288 original cases, zero mismatches**, including:

- 8,256 actual draws, 4,128 at each original call site;
- 80,538 exact f80 score comparisons and 1,801 observed equal-score ties;
- 2,894 inputs with score differences across PC modes while RNG records agree;
- **81 inputs whose selected output differs by PC**;
- 6,021 accepted choices, 2,064 early unchanged outputs, 4,203 completed
  no-choice results with FF/FF;
- fourteen detected mutations: acceptance, coordinates, final RNG state,
  event count/order, f80 score sign, previous f32 best, draw count/bound/result/
  before/after states, and signed busy eligibility.

Cells and roster are explicit synthetic inputs; they need not satisfy the
spatial-index consistency maintained by a real game. No live equality or
complete `006C6A30` equality is claimed. The remaining direct families include
`00713E90`, `00897DC0` and numeric runtime `00945FF0`, their transitive
closures, and full caller integration.

## Continuous dispatcher extension (2026-10-27)

The separate [flags-2 movement branch](neighbor-move-006bce80.md) is now connected
at the actual dispatcher call in the shared root loop. Its reached domain is
compared against original f80 scores at PC24/53/64. This does not expand the
flags-0 corpus above or claim full flags-3/occupancy-RNG coverage.
