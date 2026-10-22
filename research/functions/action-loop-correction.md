# 006CFE10: one loop iteration before threshold selection

`geometry.action_loop_correction` independently ports `006D0221..006D038F`
for a present current player, side 0 or 1. It takes caller-provided factor and
severity locals and stops before any RNG. It is the next isolated component
of the normal flag-zero / first-null selection loop; it is not yet composed
with risk, event selection or registration.

The raw input has two 446-byte player snapshots, their identity tokens,
match+F582's designated token, two signed command words, factors, severity
bytes and x87 precision. Equal nonzero player tokens require equal snapshots.
The current token must be nonzero; the partner can be null. Only the current
factor and severity can change. No player field or RNG state changes here.

## Designated-player correction

When current==match+F582 and the partner is present, the original reads the
**partner's command** and field+D9. It computes `(partner.D9 * coefficient) *
current.factor`, rounding after each multiplication at PC24/53/64, then
stores f32. Coefficients are the original **binary64** constants:

| Partner command | Coefficient | Severity effect |
| --- | --- | --- |
| 1 | 1/28 | unchanged |
| 12 | 1/11 | unchanged |
| 19, 33, 45, 46 | 0.1 | unchanged |
| 21 | 1/15 | unchanged |
| 34 | 0.125 | signed severity * binary64 1.1, __ftol, low byte |
| 41 | 0.125 | unchanged |
| 42 | 0.02 | unchanged |
| 43 | 0.0625 | unchanged |
| 44 | 5/9 | double low byte, wrapping |
| 47 | 10/21 | double low byte, wrapping |
| all other signed words | 0.2 | unchanged |

The command lookup sign-extends the original word and accepts only 1..47;
upper 16 caller argument bits do not participate. The table's values above
are descriptive fractions; the port uses exact observed binary64 bit patterns.
For command 34, __ftol truncates a signed result before low-byte wrapping.
The unchanged partner severity is not the operand of that calculation.

## Own command 5

Regardless of the designated-player test, own command 5 additionally computes
`(f32(10) / max(own.field79, binary64(2))) * stored_factor` and stores f32.
The first correction's mandatory f32 store occurs **before** this second
multiplication. Equality at 2 takes the floor branch; unordered quiet NaN also
selects 2. The original division is rounded at the active PC. Negative and
signed-zero factors are retained, including negative-zero f32 results.

Reached finite inputs are signed zero or magnitude 2^-32..32768. The first
correction can produce factors outside that input range; the port decodes its
known finite f32 store directly for the second correction. Subnormal,
infinite and reached NaN factors/D9 are excluded. Quiet NaN is supported for
reached own79 because the original explicitly floors unordered comparisons.
Ignored factors/fields may contain arbitrary bits, including NaN.

## Evidence and next boundary

Run `PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_action_loop_correction.py`.
A private original x86 frame initializes the two locals/player/command arrays
and enters `006D0221`. Original dispatch tables, x87 arithmetic and __ftol
execute; a private stop at `006D038F` captures both factors/severities and
unwinds the frame. No game entrypoint or original EXE modification occurs.
The whole 64KiB arena stays byte-identical; ESP/nonvolatile registers/CW/TOP/SEH
are checked. A second full acquisition must be byte-identical.

Independent Odin replay reconstructs raw player fields and checks all four
output locals, including the untouched side. Fixtures cover both current
indices, all 256 input severity bytes, all 47 mapped commands, default signed
word cases and ignored high argument bits, eight identity/designation shapes,
negative zero, both adjacent f32 values around the own79 floor and quiet NaN.
49152 cases have zero differences: 18432 partner corrections, 17532 own
command-5 corrections and 1674 severity changes. 664 precision triplets differ
in their original output; 3552 results preserve negative zero. Both
acquisitions are identical and all nine targeted output/ABI-fixture mutations
are detected. Only one corpus is retained.

The [result](../experiments/action-loop-correction-result.json) contains exact
counts, precision-sensitive witnesses, source hashes and detected mutations.
The [audit](../experiments/action-loop-correction-audit.json) independently
decodes 83 original instructions and checks 28 relocations, 12 binary64
constants, the complete command table and stack/x87 balance at the boundary.

The next work is threshold/dispatch after `006D038F`, special own command 5,
match+8EA9, partner-dependent event calls and continuation into the next side.
This isolated result does not advance the existing continuous risk boundary
for the flag-zero / first-null loop.
