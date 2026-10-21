# Selector 52/55 score: 006C771E..006C77FF

Ports: `geometry.choice_selector_adjust`, `numeric.choice_selector_score`.
The [static audit](../experiments/choice-selector-adjust-audit.json) fingerprints
52 instructions / 225 bytes, the real goal-distance/ftol calls, six f32
constants and the exact double threshold 3.0. Reproduce with
`python3 tools/choice_audit/selector_adjust.py`.

Selectors other than signed-byte 52/55 skip this complete block. These selectors
use the independently computed attack-box predicate, source-to-target distance,
weighted opponent count, candidate fields and quality after action adjustment.

## Branches and original arithmetic order

If the selected target is in the attack box, compute
`4000 - original_candidate_goal_distance*1000 + candidate.AD*100`.
Goal distance belongs to the original candidate position and side, not the
possibly moved target. The existing complete `goal_distance_bits` port supplies
the original pitch-table f32 value. Count and source-to-target distance do not
block this branch.

Otherwise require **source-to-target distance strictly less than 3**. With count
zero, compute `candidate.9D*100 + candidate.99*50 + candidate.8D*50 + 3000`.
With count 1/2 use the same ordered products/sums plus 2000. Count>=3 skips
conversion and leaves quality unchanged.

Round each multiplication, subtraction and addition separately at x87
PC24/53/64. The two FADDP instructions in the attribute sum cannot be regrouped.
The port uses exact signed dyadics in 2^-64 units; the accepted field domain is
signed zero or finite absolute magnitude 2^-32..5000. Only reached operands
are validated. Actual ftol truncates once at the end, then its low-dword result
is added to quality with x86 wrapping. No RNG call occurs in this block.

## Original comparison and observations

The original 006C77F6 converter wrapper records reached/bonus along with the
existing raw f80 event and complete EDX:EAX result. A passive checkpoint at
006C77FF records resulting quality. Its trampoline replays the original FLD
and FCOMP, including the fingerprinted rebased constant operand. Baseline/
observer equality covers the whole arena, outputs, selected identity, score,
RNG, x87 control/TOP and diagnostic sentinel.

Replay composes the geometry and arithmetic from independently computed target,
lane, count and prior quality, plus raw candidate records. It checks actual
conversion presence/count, integer bonus, exact raw f80 input and final quality.
Captured score/goal-distance/predicate values are not inputs to the port.
The generic converter check separately validates original raw f80 against
complete EDX:EAX, retaining signed conversion semantics.

## Targeted coverage and remaining scope

Fixture IDs 524..571 add 24 patterns under both physical teams and all three
PCs: attack-box scoring, ordinary zero/one/two/three opponent counts, source
argument distances 2/sqrt(8)/3/sqrt(10), integer/near-integer/mixed-sign fields
and both selectors 52/55. Every pattern must reach six checkpoints. Source
facing is set to its candidate direction so selector 52 passes its earlier
angle guard; selector 55 bypasses that guard. These are fixture inputs, not
mocked helper answers or a new port of caller candidate eligibility.

The f32 immediately below 0.01, multiplied by 100 and added near integer 3000,
produces precision-sensitive raw and consumed integer scores. Additional field
sets include cancellation, -5000/+5000 and 2^-32. Coverage assertions require
both raw and integer PC sensitivity. The count>=3 and distance==3 exclusions
are reached separately. Existing moved-target fixtures retain the original
candidate/selected-target distinction in goal-distance scoring.

This bounded corpus does not enumerate every float, selector or earlier
eligibility combination. Later scores beginning at 006C77FF, full proposals,
full-state closure, dispatcher integration and live equality remain open.

Current regression: 1716 full calls / 7,356 checkpoints, zero differences and
identical repeats. All 88 mutations detected. Eighteen new fixture input sets
have precision-sensitive raw f80, ten have precision-sensitive integer bonuses.
All twenty-four new patterns reach six checkpoints each.
