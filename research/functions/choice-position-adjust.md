# Position, attributes and tactical priority: 006C711A..006C723B

Ports: `geometry.choice_position_adjust`, `numeric.choice_position_values`.
[Static byte/constant audit](../experiments/choice-position-adjust-audit.json):
81 instructions / 289 bytes match the original EXE, including constants -5
at 0096D410 and +5 at 009688A0. Reproduce with
`python3 tools/choice_audit/position_adjust.py`.

## Box and numeric correction

The candidate's side selects the opposite-end box: side 0 uses selector 1,
side 1 selector 0. The complete existing `position_box_target` port computes
this predicate. If false, neither numeric sequence is evaluated.

If true, load candidate f32 +99, leaving it on the x87 stack beneath the
first calculation. Compute at the selected PC:

1. Multiply candidate +E5 by +C1, round, multiply by -5, round, truncate.
2. Duplicate the preserved original +99, square it, round, multiply by +5,
   round, truncate. Pop the remaining original value.
3. Subtract the first integer from the second. Add the difference to context
   (local 3C / EDI) and numeric adjustment (local 38). Keep local 30 unchanged.

The implementation uses exact dyadic integers in 2^-48 units, rounding each
arithmetic instruction independently at PC24/53/64. Its accepted attributes
are signed zero or finite absolute values 1..5000; all integer results and
their difference fit i32 in this domain. Other float inputs are explicitly
rejected when the numeric branch is reached.

## Tactical correction

After box correction, evaluate the **subject's** `position_end`. If true,
skip all tactical corrections. Otherwise read subject u64 flags:

- If bit 0 is set, use the match-side dword at match+9766+match.side*18E3;
  ignore direct subject flags 10/8/4, including when the dword has no mask.
- Otherwise subject flags 10, 8, 4 select masks 8, 4, 2 respectively, with
  this exact priority. Higher flag bits do not select a branch.

| First selected mask | Context delta (3C) | Base-times-minus-four delta (30) |
| --- | ---: | ---: |
| 8 | -1000 | +1000 |
| 4 | -750 | +500 |
| 2 | +250 | -250 |
| none | 0 | 0 |

Tactical changes do not alter local 38. All additions preserve x86 dword
wrapping. This whole block contains no RNG call; later blocks do.

## Full-caller comparison

CCH8 adds an observer at 006C723B that records locals 3C/30/38. A wrapper at
006C7125 calls the actual box helper and records AL. The checkpoint trampoline
replays the original six-byte CMP. Baseline and observed original calls must
agree on the complete arena, selected candidate, outputs, score, RNG,
x87 control/TOP and diagnostic sentinel.

The replay first computes manager context independently from raw arena inputs,
then this block. It also compares both raw f80 inputs and complete converted
results through the generic ftol check; the specific position check verifies
the low dword, raw arithmetic and ordered pair of reached conversion sites.
No observed predicate, score or numeric argument is supplied to either port.

New fixture IDs 252..299 cover twelve direct-flag/tactic-priority patterns,
subject end predicate true/false, both physical teams and all three PCs.
Each of 24 pattern/end combinations has six reached checkpoints. Numeric
inputs include signs, zeros, endpoints and f32 values adjacent to boundaries.
This is twelve selected attribute triples, not exhaustive float coverage.
Existing fixtures retain the box-false path and the preceding identity matrix.
See the [current regression report](../experiments/choice-caller-acquisition-result.json)
for raw/integer PC sensitivity, actual branch counts and detected mutations.

## Remaining work

006C723B starts a separate tactic-word/attribute-product gate and a real RNG
call at 006C7293. That gate, subsequent scores, complete proposals, full state
closure, dispatcher integration and live equality remain open. This contract
closes only the position/attribute/tactical block above.

Current regression: 900 complete calls and 6,540 checkpoints, zero differences,
identical repeat, all 41 mutations detected. All 24 pattern/end combinations
are reached. Eleven of twelve selected attribute triples have precision-sensitive
raw arithmetic; two have precision-sensitive converted integers.
