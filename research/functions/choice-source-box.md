# Source/target-box corrections: 006C79D5..006C7AAA

Ports: `geometry.choice_box_adjust`, `numeric.choice_box_values`.
[Static audit](../experiments/choice-source-box-audit.json): 52 instructions /
213 bytes, four original calls and constants double 2 / float -20000.
Reproduce: `python3 tools/choice_audit/score_blocks.py` and
`python3 tools/penalty_oracle/run_choice_caller.py`.

For candidates surviving the preceding tactic-one guard:

- Subtract 1000 when the source's direct signed-slot lookup is exact word 1.
  This lookup does not test the source match pointer.
- Source-own-box is computed from the original **call arguments**, with the
  match side. If true, nearest opponent at selected target is strictly below
  2, the source helper returns exact word 1 and the candidate's **record**
  position is in its half, subtract another 2000.
- If the selected target is in the own box and source-own-box is true,
  convert `signed source.106 * distance * distance * -20000`, rounding each
  multiplication at PC24/53/64, and add its low dword.
- If the selected target is in the own box, independently convert
  `(32*signed source.106+200)*distance` and subtract its low dword. This also
  runs after the preceding quadratic conversion; it is not an alternative.

Use x86 wrapping for quality updates. Decode pitch/sentinel f32 distances on
2^-24, retaining the original order with a 2^-48 square. The quadratic and
linear raw f80 values are compared on the existing 2^-64 representation.
Neither source-to-target distance nor the source record's own-box predicate
can replace these inputs. Rejected candidates must not reach the checkpoint.

Fixture IDs 764..891 add 64 patterns, each under both teams and three PCs:
source words 0/1/257/3, source argument x=0/4 at the same signed end Y, selected
target inside/outside own box, signed source attributes -128/0/1/127, and
nearest distances 0/1/sqrt(2)/2. Source record Y deliberately differs from
call Y. The threshold equality 2 skips the near penalty. All source match
pointers remain valid: the later 007163C0 read dereferences this pointer without
a null check, so a null source pointer is outside this full-caller domain.
Opponent null-match cases already have a separate bounded role-word domain.

The native observer wraps the two real conversions and passively captures
quality at 006C7AAA. Replay checks reachability, exact conversion mask,
raw numeric values, consumed integers and final quality from independent
preceding ports. No already computed score is a port input. Native baseline /
observer equality and repeat checks still cover the entire caller.

Subsequent crossing/flag scores at 006C7AAA, full independent proposals and
dispatcher/live integration remain open at this milestone.

Regression: **2,676 full calls / 8,316 checkpoints, zero differences**,
identical repeat and **121 mutations detected**. All 64 new patterns reach
six checkpoints each. Masks 0/2/3 reach 6,468/111/1,269 checkpoints; 468 earlier
rejections bypass this block.
