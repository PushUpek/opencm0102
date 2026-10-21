# Composed neighbor step: 006C72C4..006C740D

Port: `geometry.choice_neighbor_step`, using the existing complete applicable
`neighbor_choice_zero` port. The [continuation byte audit](../experiments/choice-neighbor-step-audit.json)
fingerprints 96 instructions / 324 bytes after the helper return and the zero
constant. Reproduce with `python3 tools/choice_audit/neighbor_step.py`.

The caller supplies the independently computed gate and the actual Odin PRNG
state after its draw. The helper receives the reconstructed role state, raw
cell counts and ordered physical player identities, attributes +105/+107,
precision and the same RNG table. Its selection, noise draws, raw score
arithmetic, equality behavior and final RNG state are computed by the port.
Captured helper results or output coordinates are never model inputs.

## Caller behavior after the helper

If the gate skips the helper, or the helper rejects, select the candidate's
original coordinates, clear moved, preserve initial nearest-opponent distance
and quality after the manager block.

If accepted, clamp the returned signed-byte coordinates to x=0..8/y=0..11.
If they equal the candidate's coordinates, keep moved clear and preserve the
old distance and quality. If different, set moved and recompute nearest
opponent distance at the new target, using the **opposite match side**, active
slots and tactical bit-0 exclusion. Zero distance short-circuits; absent eligible
opponents preserve the 5000 sentinel. Distance is the original pitch-table f32.

Only after an accepted actual movement, candidate tactical bit 40 adds
`50 * signed(candidate+104) * signed(candidate+105)` to quality. The predicate
uses the candidate's match/slot guard. No such bonus occurs on an accepted
unchanged coordinate or rejection. Dword additions retain x86 wrapping.

The composed helper returns its independently computed after-state and draw
trace. Replay compares each reached 006BCEEC/006BCEF5 root, bound, result,
precision-dependent behavior and before/after state. The preceding gate's
computed after-state must equal the helper's observed entry-state; the
caller's complete ordered RNG replay also proves continuity across all roots.

## Observations and dead input bytes

The original helper writes output bytes on its ordinary path, even on an
unsuccessful search. One early guard (+105=0 and +107=0) returns false while
preserving incoming output bytes. These caller stack bytes are dead on that
path, because the caller falls back to the original candidate coordinates.

The observer proves preservation against the actual incoming bytes natively,
then records canonical zero input/output for that early guard. On all other
paths the incoming bytes are ignored and outputs are written by the helper,
so replay uses zero inputs and compares actual written outputs. This avoids
using uninitialized caller-stack bytes or observed output values as model
inputs. Before/after RNG and return value are always compared when called.
No game memory or return value is changed by this canonicalization; only the
recorded representation of proven-dead bytes is normalized.

A passive checkpoint at 006C740D records packed target x/y/moved, nearest
f32 distance and quality. Its trampoline replays the two original MOVs.
Baseline and observed full calls agree on outputs, chosen candidate, score,
entire arena, RNG, x87 control/TOP and diagnostic sentinel.

## Targeted fixture coverage and limits

Fixture IDs 348..379 add sixteen patterns, both physical teams and three PCs.
They isolate helper rejection by the early guard, noise draws, accepted no
movement, movement into a cell with zero opponent distance, and tactical-bit-40
quality corrections with positive and negative signed products. Every pattern
must reach six checkpoints. Blocked cells intentionally contain duplicate valid
player pointers; busy-byte mutation verifies that these cell entries are
consumed, not replaced by inferred occupancy.

The role-state decoder now includes each player's actual busy byte +2B. Cell
membership is decoded from the original arena pointers and counts, retaining
order and duplicate identities. No helper output, nearest-distance answer or
score proposal is supplied to the composed model.

This remains a bounded synthetic pitch/record domain. Valid helper outputs are
already on the pitch, so out-of-pitch clamp branches are not dynamically forced.
Later scoring from 006C740D, full proposals, full-state closure, dispatcher
integration and live equality remain open.

Current regression: 1140 complete calls, 6,780 checkpoints, zero differences
and identical repeats. All 56 mutations are detected. The corpus has 4,674
skipped helper calls, 348 rejections, 39 accepted unchanged cells and 1,719
actual movements. All sixteen new patterns reach six checkpoints each.
