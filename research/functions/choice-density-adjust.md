# Weighted opponent density and quality: 006C75DD..006C76C6

Port: `geometry.choice_density_adjust`, composing the existing bounded
`numeric.choice_power_bonus`. The [static audit](../experiments/choice-density-adjust-audit.json)
fingerprints 68 instructions / 233 bytes, four CALL sites and exact constants
0.0/1.5/3.0/100.0. Reproduce with `python3 tools/choice_audit/density_adjust.py`.

## Count and arithmetic

Scan all twenty records on the opposite **match side** at the independently
selected target. Skip negative slots. Resolve each player's guarded tactical
word; null match and out-of-range slot return zero. Skip **exact word 1**,
not every word whose low bit is set. Words 3, 257 and 65535 therefore remain
eligible. Busy byte +2B is not tested in this loop.

For every eligible record, use the original pitch-table f32 distance:

- distance exactly zero adds three to the byte counter;
- otherwise distance <=1.5 adds one;
- larger distance adds nothing.

The twenty-player domain yields count 0..60, so BL never overflows and its
signed extension remains nonnegative. Add `400*(5-count)` to current quality,
retaining x86 dword wrapping. This quality input comes from the complete prior
composed lane step; earlier goal/manager bonuses are retained.

If the target is in the attack box, count<3, and signed lane<1, additionally
call the original power sequence and ftol. Its consumed EAX bonus is 2700/800/
100 for counts 0/1/2. `choice_power_bonus` already has a separate original
numeric oracle for all three PCs. It reproduces the consumed integer, not the
transcendental helper's internal extended-precision residue. This composition
also observes the actual power invocation and converted result; the generic
numeric checker validates original raw f80 against complete EDX:EAX conversion.
No new RNG draw occurs in this block.

## Native observation and independent replay

A passive 006C76C6 checkpoint records signed-extended count and final quality.
The original 006C76B9 converter observer additionally records whether the power
branch was reached and its low-dword result. Its real helper/converter are
executed. The checkpoint trampoline replays the original two MOV instructions.
All observations retain full baseline/observer equality for arena, selected
identity, outputs, score, RNG, x87 control/TOP and diagnostic sentinel.

Replay supplies the raw roster and the target/lane/quality already computed
independently by preceding ports. No observed count, power predicate, bonus or
final quality is a model input. Compare the native count, final quality, reached
power tag, bonus and exact number of caller ftol records for the candidate.

## Targeted coverage and limits

Fixture IDs 444..491 add 24 patterns under both physical teams and PC24/53/64:
counts 0/1/2/3/60, exact-word exclusions, odd-word inclusions, null match,
inactive and out-of-range slots, diagonal distance sqrt(2), distance 2, and
busy=255 records that still count. Source and candidate pointers remain valid.
Each pattern reaches six checkpoints. Additional controls separately disable
power through lane>=1 or an out-of-box target for counts 0..3.

The original table distances 0/1/sqrt(2)/2 bracket the native 1.5 threshold;
there is no pitch-table entry equal to 1.5. The <= relation comes from audited
FCOMP/AH bits; an artificial floating distance is not injected to force it.
These are synthetic finite pitch states, not full state or graph coverage.

The next block at 006C76C6 starts the source's action-direction calculation
and a subsequent conditional RNG penalty. That composition, later scores,
full proposals, dispatcher integration and live equality remain open.

Current regression: 1476 calls / 7,116 density checkpoints, zero differences,
identical repeats; all 70 mutations detected. The three consumed power bonuses
are reached for count 0/1/2 in 2979/12/12 checkpoints. All twenty-four targeted
patterns reach six checkpoints each, including maximum weighted count 60.
