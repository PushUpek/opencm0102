# Crossing and tactical-flag scores: 006C7AAA..006C7C54

Ports: `geometry.choice_cross_adjust`, `numeric.choice_cross_values`.
[Static audit](../experiments/choice-cross-audit.json): 112 instructions /
426 bytes, nine calls and four exact f32 constants. Reproduce with
`python3 tools/choice_audit/score_blocks.py` and
`python3 tools/penalty_oracle/run_choice_caller.py --mutation-prefix cross_`.
Omit the filter for the complete mutation suite. Filtered reports explicitly
state their test group; they do not claim all existing mutations were rerun.

Compose the already ported complete `angle_box_test` (006CB9B0) using the
source's actual side/record coordinates and the independently selected target.
Its result replaces the earlier target-own-box local byte. For a true result,
let B=round(candidate.AD*100), C=round(source.8D*100), a=signed source.106.
Compute the following independent converter inputs, rounding every original
operation at PC24/53/64:

- `round(round(round((B+500)*a)*float(0.1))+C)`;
- `round(round(round((3000-B)*a)*float(0.1))+C)`.

The original coefficient is **f32 0x3DCCCCCD**, rather than double 0.1.
B and C remain on the x87 stack across both conversions. With source tactical
bit **34** (EDX & 4), convert `round(round(source.E1*100)+500)` and add its
integer result to both scores. Then subtract 2000 from context-four, numeric
adjustment and context-score. When the helper is false, these two scores stay
at the zero values initialized earlier and all three context slots retain
their preceding values.

Independently, source low-word flag 0x40 adds 1000 when the original candidate
X is <=2 on match side 0 or >=6 on side 1. Flag 0x100 reverses those boundaries.
Flag 0x80 adds 1000 for candidate X in 2..6 only when the crossing helper is
false. These tests use the original candidate position, not a moved target.
Apply integer additions/subtractions with x86 wrapping. Attribute inputs retain
the existing finite zero / absolute 2^-32..5000 contract.

Fixture IDs 892..987 supply 48 patterns × both teams × three PCs. Eight flag
sets include low 0x04 separately from high bit 34; six source/target layouts
cover accepted and rejected helper paths, central source, strict target-X
boundaries and left/right outer targets. Mixed signed/near-integer attributes
include -5000, +5000, the float below 0.01 and 2^-32. A real opposing player at
the source supplies its occupancy pointer/count, keeping the earlier original
entry guard traversable. The random-table index is normalized modulo 51000
for the enlarged corpus; existing in-range starting indices are unchanged.

A wrapper executes the real helper and records its AL. The passive 006C7C54
checkpoint captures both integer scores, quality and three context slots;
actual numeric hooks retain raw f80 and EDX:EAX. Replay computes the entire
block from preceding ports/arena fields and checks helper, conversion mask,
raw values and final slots. No helper result or converted score is an input.

[Incremental report](../experiments/choice-cross-result.json): 2,964 complete
calls / 8,604 candidate checkpoints, zero differences and identical repeats.
All 16 crossing-group mutations detected. Masks 0/3/7 reach 7,029/216/891
checkpoints; 468 earlier candidate rejections bypass this block. Every new
pattern reaches six checkpoints. Full remaining score/proposal generation,
dispatcher integration and live equality remain open.
