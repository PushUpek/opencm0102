# Route/distance corrections: 006C7C54..006C7FA1

Ports: `geometry.choice_route_adjust`, `numeric.choice_distance_*`.
[Static audit](../experiments/choice-route-audit.json): 236 instructions /
845 bytes, seven calls and six original floating constants. Reproduce with
`python3 tools/choice_audit/score_blocks.py` and
`python3 tools/penalty_oracle/run_choice_caller.py --mutation-prefix route_`.

The source attack-box flag uses original call coordinates; target attack-box
uses the selected target. Leaving the source attack box subtracts 4000 and
zeros the mutable nearest-opponent distance. Entering the target attack box
instead squares that distance, adds 1 with the original PC rounding and stores
f32. The remaining left/right end-position rules subtract 2000 and zero it
when an end-to-opposite-flank route meets the literal signed coordinate gates.
The exact boundaries at source X 2/6 and target X 2/6 are retained.

When source Y is at/behind target Y in the original side-dependent comparison
and the original candidate record is in its half, subtract 5000 from
context-four and 3000 from each of adjustment/secondary. Candidate half does
not use a moved target or source record position.

A backward target subtracts `(signed backward delta - double(0.5))` from the
mutable distance. FST writes f32, but the sign comparison still uses the x87
value before that store. Negative results convert the stored f32 square times
-500, add its low dword to quality and reset distance to zero. Side 0/1 have
separate actual converters 006C7DF5 / 006C7E64.

For non-backward targets, count active same-match-side records strictly ahead
of the target. A zero count doubles distance and adds 1. Otherwise, an outer
selected target plus original candidate outside its half and candidate bit 34
scales it by double 1.5 and adds 1. Both paths store f32. Busy and role words
do not filter the ahead count.

A nonnegative signed lane subtracts that lane from distance, again with PC
arithmetic, f32 store and extended sign test. A negative result converts its
stored square times -200 and resets distance. Finally, convert the current
stored square times 100 and add it to quality.

Numeric operations use exact signed 2^-24 / 2^-48 dyadics, separate PC rounding
and f32 rounding at every original store. Intermediate values can reach 50
million from the 5000 no-opponent sentinel; the input decoder's bound is
2^26, rather than a pitch-only bound. The resulting converter values remain
inside signed i64 in this bounded domain; consumed i32 additions wrap.

A passive checkpoint at 006C7F9D records the actual computed EBP quality before
its original stack store, distance and three contexts. Its trampoline replays
MOV and relocates the following conditional branch. Native baseline/observer
equality checks unchanged outputs/state/RNG/control. Replay checks all four
actual converter sites, exact raw f80, low dword, reachability and final fields.
No observed intermediate distance/score is a model input.

[Incremental report](../experiments/choice-route-result.json): 2,964 complete
calls, 8,136 surviving candidate checkpoints, zero differences and identical
repeats. All 11 route mutations detected. Conversion masks 8/12/13/9/14/10
reach 7,617/144/48/72/144/111 checkpoints; all four numeric sites are exercised.
This corpus does not enumerate every spatial combination or float value.
Subsequent near/forward/busy scores, complete caller proposal generation and
dispatcher/live integration remain separate milestones.

## Live correction — 2026-10-20

The left-side guard is `sx > 2 && (source_attack || (source_end && sx >= 6)) && target_end && tx < 2`. A false source-end guard jumps to the opposite-flank tests. Live case 14 in the second dispatcher capture exposed the former over-broad condition at source (3,7), target (1,9), side 0. Isolated original-code replay confirms choice score 3096 and scaled frame value 4953. See [continuous live validation](decision-full-live-20261020.md).
