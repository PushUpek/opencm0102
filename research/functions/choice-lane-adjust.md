# Byte lane, quality and target geometry: 006C740D..006C75DD

Port: `geometry.choice_lane_adjust`. The [static audit](../experiments/choice-lane-adjust-audit.json)
fingerprints 150 instructions / 464 bytes, the two RNG call sites and the pitch
lookup table. Reproduce with `python3 tools/choice_audit/lane_adjust.py`.

## Byte lane and ordered RNG

For candidate side 1, start with `match+B0 - candidate.y + 1`; for side 0 use
`candidate.y - match+AF + 1`. Arithmetic wraps after each byte operation; the
subsequent comparisons interpret the result as signed i8.

If the signed lane is greater than -2, the **opposite candidate side's** tactic
dword has bit 400, and subject byte +106 is nonzero, call original RNG site
006C7474 with bound 50. Increment the byte lane if signed candidate +107 is
less than the returned draw. The increment can itself wrap to a negative byte.

Then selector 54 overrides the lane with -4. This skips the second draw but
must preserve any first draw already performed. For every other selector, a
negative lane skips the remaining arithmetic and RNG. A nonnegative lane is
squared; retain only its low byte, increment that byte, then sign-extend it
as factor. Call RNG at 006C74B8 with bound `10*factor + 10`, even if byte wrapping
made that bound negative.

If signed candidate +107 is less than this second draw, subtract
`(400*signed(subject+10B) + 500) * factor * factor` from quality. Preserve each
x86 dword wrap. A negative source attribute can make this a quality increase.
The final lane remains the signed, transformed byte (or selector-forced -4).

Both calls use the existing Odin bounded RNG, with current precision and the
same stream as the preceding composed neighbor. No supplied draw result is an
input. Native observations are compared against the port's ordered trace,
including bounds, results and complete before/after states.

## Target geometry

Classify the independently selected target against the match-side attack box
and opposite box with existing positional predicates. Compute absolute source
argument/target coordinate differences. If dx<=8 and dy<=11, copy the original
pitch-table f32 bits; otherwise use the original 1000.0f sentinel (447A0000).
This uses the caller's source x/y arguments, not the source player's coordinates.
There is no new FP arithmetic or conversion beyond the table load/store.

## Observation and continuity

The existing 006C740D checkpoint now records the stage's entry RNG state and
current count of RNG trace records. A passive 006C75DD observer records final
RNG state/count, packed lane/box flags, quality and target distance. The latter
trampoline replays its original six-byte MOV. Full baseline/observer checks
still compare arena, outputs, selected identity, score, RNG, x87 control/TOP
and diagnostic sentinel; no original game file is modified.

Replay computes quality and target from the complete preceding composed blocks,
then supplies raw match bytes, attributes and selector to this port. The entry
RNG snapshot is validated against the full ordered replay from the case's
initial state at exactly the recorded trace cursor. Every stage checkpoint must
match a root-event boundary, including boundaries shared by multiple candidates
and the end of the call. The stage's interval must equal its independently
computed draw trace exactly; extra, missing or reordered calls are rejected.

## Coverage and limits

Fixture IDs 380..443 add 32 patterns, both physical teams and PC24/53/64:
initial byte lanes include -128/-3/-2/-1/0/1/2/3/10/11/12/15/16/31/126/127,
selectors 54/55, signed +107 extremes, signed source +10B, enabled/disabled
opponent masks and nonzero/zero source +106. Every pattern reaches six
checkpoints. Existing fixtures retain all four actual call-order paths.

Current regression: 1332 complete calls / 6,972 stage checkpoints, zero
differences, identical repeats; all 64 mutations detected. Trace paths occur
210 times with no draw, 3168 with first only, 36 with second only and 3558 with
both. Source coordinates remain in the bounded pitch fixture domain; the
out-of-range 1000.0f sentinel is implemented from the audited branch and is
not claimed as targeted native coverage. This is not exhaustive byte/selector/
PRNG-state coverage.

Later opponent-density and scoring logic starts at 006C75DD and remains open,
as do full proposal generation, full-state closure, dispatcher and live equality.
