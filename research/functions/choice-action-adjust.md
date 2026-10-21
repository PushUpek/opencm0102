# Source action direction and conditional RNG: 006C76C6..006C771E

Port: `geometry.choice_action_adjust`, composing the existing complete
`action_direction` and actual bounded RNG ports. The [byte audit](../experiments/choice-action-adjust-audit.json)
fingerprints 28 instructions / 88 bytes and both original CALL sites.
Reproduce with `python3 tools/choice_audit/action_adjust.py`.

## Exact caller arguments and outputs

The action helper is invoked on **match+F582 (the source)**, with action 5D,
the caller's source x/y arguments, independently chosen target x/y, target
f32 distance and a separate short output at caller-local 1A. The helper always
clears that short before its branches. Current angle comes from source+19A,
field from source+E5, raw state from source+2C, and signed attributes +30/+3B
from the record reached by source+6D. These are not candidate attributes.

The complete helper port computes its wrapped angle, PC-sensitive threshold,
raw returned byte and signed short. The selected module angle word is an
explicit synthetic fixture input: index `dy+24*dx` has ((index+406)*17)%360.
Equal source/target arguments use recorded match+8ED8 instead. This is not a
live angle-table capture. The full-caller fixtures retain the supplied table's
bounded index domain -203..203.

## Conditional penalty

Compare the returned byte with source+2C exactly. Equality skips RNG, including
raw states 128/255. The output short does not select this branch: a nonzero
short can accompany a skipped penalty, or a zero short can accompany a draw.

Only a different return byte calls RNG at 006C770C with
`400 * signed(source+2D)`. Do not clamp negative or zero bounds. Subtract the
actual generated result from current quality with x86 dword wrapping. Negative
results can therefore increase quality. The prior quality is computed by the
full density composition, not supplied from a native result.

The port uses the same actual RNG stream and PC as preceding blocks. Its
ordered draw trace must exactly equal the native stage interval; captured
bounds or results are never inputs to the calculation.

## Observations and replay

A wrapper at 006C76F4 invokes actual original 00713E90, checks source/action
ABI identity and records packed source/target byte coordinates, argument f32
bits and returned byte/short. A passive 006C771E checkpoint records RNG
state/cursor and quality. Entry RNG/cursor is captured at 006C76C6.
The checkpoint trampoline replays the original selector MOV.

Replay validates the entire chain: composed target/distance and density quality,
raw source/auxiliary records, actual helper argument bytes, independent return
and short, penalty presence/bound/result, trace interval and final RNG/quality.
Entry RNG equals the preceding lane's computed after-state (density draws no
RNG), and also matches the complete caller's replay at the recorded root-event
boundary. Full baseline/observer equality still covers arena, outputs, selected
identity, final score, RNG, x87 control/TOP and diagnostic sentinel.

Fixture IDs 492..523 add sixteen patterns under both physical teams and all
three PCs: clockwise/anticlockwise/unchanged directions, states 0/1/2/128/255,
signed auxiliary attributes, zero short with a penalty, nonzero short without
a penalty, bounds -51200/-400/0/400/50800 and E5 fields 0/100/5000/-5000.
Every pattern must reach six checkpoints. Large or negative thresholds retain
the original branch priority and narrowing semantics.

This is bounded synthetic coverage, not every angle/float/record combination.
The helper's separate standalone oracle supplies broader action-word coverage;
full-caller argument equality and composition are established here. Later
selector-specific candidate scores start at 006C771E. Full proposals, full-state
closure, dispatcher and live equality remain open.

Current regression: 1572 full calls / 7,212 action checkpoints, zero differences
and identical repeats. All 81 mutations detected. The penalty is called 3300
times and skipped 3912 times; all sixteen targeted patterns reach six
checkpoints each. Raw action values 0/1/2/128/255 are reached.
