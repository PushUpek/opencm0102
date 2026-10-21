# Tactic-dependent gate: 00711370..00711442

`geometry.decision_tactic_gate` independently ports the 71 instructions / 210
bytes fingerprinted in [static audit](../experiments/decision-tactic-gate-audit.json).
It begins with the ZF result of the preceding `TEST AH,4`, represented by the
explicit opponent tactic dword in the model.

If bit 0x400 is absent, preserve frame, BL and RNG. Otherwise load source+106
into BL and draw original RNG(5) at 0071137E **before** testing source coordinates.
Signed source+106 must exceed the draw. Both end boxes suppress adjustment:
signed X 2..6 with Y 0..1 or 10..11, independently of source side. Outside them,
only side 0/Y>=6 or side 1/Y<6 continues. Coordinates and attribute use signed
byte comparisons, including negative/out-of-pitch sentinel values.

On success, with signed score at frame+30, store low-dword `4000-score` at
frame+14 and `2000-trunc(score/2)` at frame+44. Preserve all other frame bytes.
No player or match record is written. BL remains the raw attribute byte even
if later predicates reject. The next boundary is before 00711442, where x87
scoring begins.

[Dynamic report](../experiments/decision-tactic-gate-result.json): 27,648 cases
under PC24/53/64; 18,432 actual RNG calls, 4,167 adjusted cases, 9,216 skipped
by tactic flag, 6,912 signed-negative attribute cases. Zero differences,
identical repeat, all ten mutation tests detected. Original native baseline
and observer compare full frame, BL and RNG; player bytes and CW/TOP are
preserved. Odin compares every frame byte and every RNG bound/result/state.
The matrix includes both sides, X=-1..10, Y=-2..13, signed attributes and
score INT_MIN/INT_MAX/odd negatives. It is bounded synthetic verification.

This gate is independently tested, not yet part of the previous continuous
007110BB..00711370 integration or a live invocation trace. Native runner reuses
the fingerprinted relocation inventory and real original RNG in a private PE;
applicable helpers are not mocked and the running game is untouched.

## Next scoring boundary and dependency

A second static inventory covers 00711442..007116A7: 161 instructions / 613 bytes,
all matched against the original EXE. Inputs include match+8EA9, source signed
attributes 106/109/10B, floats 99/A9, word29, frame distance18/corridor27/mode2BC.
Direct calls are four RNG sites, five ftol sites and the shot-score helper
00700BD0.

The helper takes ECX=source, action byte at frame+88 and commentary short at
frame+64; caller consumes signed AX, not full EAX. It can change the action,
commentary and source+39, and consumes further RNG. Its decompilation is saved
in `shot-score-decompile.json`; it is not a closed port. It depends on opponent
lookup 006CE110, keeper-role predicate 006C38C0, angle gate 006F9F90, RNG, ftol
and power 00945FF0, among other diagnostic paths. No captured helper result
may replace it in a claimed independent full scoring port.

Next work: compose this gate with the previous dispatcher oracle; then port
00711442..007116A7 in bounded pieces while closing 00700BD0 separately. Keep
live capture as an independent open gate.
