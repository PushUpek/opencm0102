# Exact-word-1 tactic: 006C78E9..006C79D5

Ports: `geometry.choice_tactic_one`, `numeric.choice_tactic_one_score`.
[Static audit](../experiments/choice-tactic-one-audit.json): 64 instructions /
236 bytes, four original calls and the binary64 0.1 constant; the complete
0070DFA0 / 0070DEF0 leaf bodies (17/15 instructions) also match the EXE.
Reproduce with `python3 tools/choice_audit/tactic_one.py` and
`python3 tools/penalty_oracle/run_choice_caller.py`.

## Guard, score and context

Only candidate tactic **exactly 1** enters. Words 0, 3 and 257 skip this block.
Test the source's actual side and signed Y coordinate with `position_half`
(0070DFA0). A false result consumes real `bounded(100000)` at 006C7909,
including its recursive child. A nonzero result jumps directly to the next
candidate at 006C872E, preserving scores/context and bypassing later proposals.
A zero result continues; there is no additional draw for the predicates.

For surviving word-1 candidates, test `position_own_end` (0070DEF0) on the
source. Unless it is true, add
`ftol((-1000*signed source.106)*(nearest_opponent_distance + double(0.1)))`
to quality. Distance is the preceding independently computed nearest opponent
at the selected target, rather than source-to-target distance. Round the FADD
and then FMUL at PC24/53/64. No intermediate double store occurs. Decode the
original double exactly as `1844674407370955264 * 2^-64`; do not replace it
with f32 0.1. Compare raw f80 as well as consumed signed low-dword conversion.

Every surviving word-1 candidate then updates three integer slots, using
signed source attribute `a` and x86 wrapping:

- context-four += -2000 - 5000*a;
- secondary-context += -1000 - 2200*a;
- numeric-adjustment += -1500*a.

The own-end branch skips only the floating score. It still updates all three
slots. The skipped-word and rejected branches preserve prior values. Inputs
come from the prior selector/pressure/position ports, not captured outputs.

## Observation and targeted inputs

The 006C78E9 pressure checkpoint also captures entry RNG/cursor and initial
slots. A passive 006C79D5 checkpoint records normal completion, resulting
slots and exit RNG/cursor. On early rejection the existing real-RNG wrapper
records the exit stream; no final checkpoint is reached and slots retain their
entry values. No helper answers are mocked. Native baseline/observer equality
checks outputs, winner, full arena, RNG and x87 control/TOP.

Replay compares exact draw interval, every root/recursive event, entry stream
against the full reconstructed stream, final stream, checkpoint presence,
conversion presence/raw/integer and all resulting slots. Rejected candidates
must have neither subsequent numeric events nor winner proposals.

Fixture IDs 668..763 add 48 patterns for both physical teams and all three
PCs: words 1/3/257/0, source positions in the half, own end and outside the
half, signed attributes -128/0/1/127, and nearest distances 0/1/sqrt(2)/1000.
The candidate's position and source call arguments remain distinct from the
source record's position. Some non-word-1 patterns may move the selected
target through the existing real neighbor helper.

Twelve targeted calls reach the rare zero-draw continuation using explicit
initial RNG index 17 and bias 9720. With two startup draws and no intervening
index advances, root table index 20 contains 55815, yielding sum 65535; the
child at index 21 has `(9720+45784)%15 == 4`, hence zero correction after
integer division. All values come from the unchanged original random table.
Other out-of-half word-1 patterns reject with a nonzero draw. This is a
constructed input stream, not a forced return value.

The bounded corpus does not enumerate every pitch position, stream or earlier
eligibility path. Scoring beginning at 006C79D5, full independent proposals,
dispatcher integration and live equality remain open.

Regression: **2,292 full calls / 7,932 checkpoints, zero differences**,
identical repeated corpus and all **111 mutations detected**. Branch counts:
6,690 skipped words, 468 early rejections, 24 own-end score skips and 750
floating scores. All 48 new patterns reach six checkpoints each.
[Machine-readable report](../experiments/choice-caller-acquisition-result.json).
