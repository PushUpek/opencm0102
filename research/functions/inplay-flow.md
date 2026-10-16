# Initial map of in-play control flow

Build: `cm0102.exe`, SHA-256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Date: 2026-10-16. Static exports: [inplay-flow-static.json](inplay-flow-static.json).
Semantic labels below are descriptive hypotheses unless explicitly tied to a live observation.

## Refresh boundaries observed during play

`006FAD40` calls the complete refresh caller at `006FCB08`; the live return
address is `006FCB0D`, `update=false`. This was observed after Kick Off and
before the GUI paused at minute 5. The trace does not identify the complete
high-level action or its precise minute; do not label it a particular pass/shot.

`006BBB60(match, side)` resets side counter `match+AF+side` and signed word
`match+1CE+2*side`, traverses up to 20 player objects, accumulates positional
and source effects, then invokes `006EECB0(true)` for every nonnegative slot.
The call instruction is `006BBE1B`; return `006BBE20` matches the live trace.
After Edu -> Ljungberg, all 11 Arsenal slots were captured. After swapping
Vieira/Bergkamp positions, the bounded tracer captured slots 0..9; slot 10
lies beyond its configured limit and is not claimed as measured.

The setup loop also performs RNG calls before the complete caller. Consequently
the final PRNG state of one captured caller need not equal the entry state of
the next. The checker validates transitions within each captured caller and
does not silently interpret gaps as missing draws within it.

## Control chain supported statically

`006B98C0(match, budget)` contains a match-state loop, processes active-player
queues, invokes `007103E0` at `006BA3A4`, updates internal time counters, and
branches on the period helper `006BD930`. It also calls `006F6C00` and
`006C9CD0` on pending-event conditions.

`007103E0(player)` reads the generated helper bytes, including `+104`, `+107`
and `+10D`, as well as `+4D` and match pointer fields. Its loop invokes
`007109F0(0)` at `00710654`; it contains several early-return conditions.
Those byte consumers connect the validated preparation layer to action control.

`007109F0(player, mode)` dispatches on `match+8EB2` and player state, calls
`006FA490`, `006FA250`, `006F09F0` and `00702050`, among other helpers.
`006FA490` and `006FA250` both lead to `006FAD40`. These are large, dependent
action paths, not isolated algorithms ready for a faithful port.

`006BE710` is a separate alternating-side state machine with five initial
attempts and score-dependent termination. It also calls `007109F0`, but is
not evidence that it is the normal match clock. A shootout interpretation
remains a hypothesis here.

## Clock fields and limits of interpretation

The main state loop increments signed word `match+8ED0`; word `+8ED2` is an
intermediate counter which is reset when the former advances. `006BD930`
compares `+8ED0` against signed byte `+8EB7` plus the period boundary `+8ED4`.
Boundary constants are 495, 990, 1155 and 1320: respectively 45, 90, 105 and
120 multiplied by 11. The **11 internal units per match minute** scale is now
confirmed in two dividing consumers and GUI observations, as documented in
[match-clock.md](match-clock.md); it is not a wall-clock scheduling contract.
The actual `+8ED0/+8ED2/+8ED4` values in the paused minute-5 snapshot are
59/0/495, consistent with that scale but insufficient to prove the scheduler.
GUI timer callbacks, pause scheduling and all writers of these fields remain
to be mapped and traced before porting the clock as a complete subsystem.

## First bounded port candidate

The initial geometry dependency `006F09B0` reads signed bytes
`player+102/+103`, subtracts two signed-byte target coordinates, narrows the
absolute deltas back to signed bytes, and returns a float32 table entry at
`00A15E44 + 4*(dy*9+dx)` through x87. It has no RNG or state writes.
It is called by `007103E0`, `007109F0`, `006FA490` and other action selectors.

Its 20 instructions and 108 exact table entries have now been checked and
ported: 34,992 original/Odin comparisons, zero differences. The API restricts
coordinates to the verified pitch domain; see [pitch-distance.md](pitch-distance.md).

The `006C3010` selection predicate called directly from `006B98C0` is now
ported with 839,808 original/Odin comparisons and zero mismatches. Its contract,
dependencies and evidence are documented in [nearest-candidate.md](nearest-candidate.md).
The consumer `006C3950` is also ported: dispatcher `007109F0` calls it at
`00711069`; `006F09F0` calls it at `006F2E06`, `006F3415`, `006F34A2`, and
`00714D40` at `00715B5E`. It finds a minimum distance with candidate tactical
low-bit and busy filtering. Its 2,519,424 original cases match Odin, as do
40 bounded live calls from `00711069` with include-busy=1;
see [minimum-distance.md](minimum-distance.md).

The first compound preparation span is `00711046..00711095`, ending before
`00711096`: opposite-side minimum distance followed by `006C3A00`'s weighted
nearby count. Its complete bounded graph has no RNG or persistent match writes.
909,792 original cases match both port outputs; a strict trace v1 compares
234 representative records and detects the first divergence. This is query
preparation, not action execution; the next `006CE110`/`006CE310` calls and
parent guards remain outside scope. See [spatial-preparation.md](spatial-preparation.md).
Two measured period boundaries are in [period-boundaries.md](period-boundaries.md),
and one full entry-time caller replay is in [entry-caller-replay.md](entry-caller-replay.md).

This document selects the next implementation slice; it does not claim a
ported action dispatcher, complete clock, or full-match trace.
