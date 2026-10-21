# Candidate goal/tactical correction: 006C6EF0..006C6FC6

`geometry.choice_goal_adjust` independently computes the initial scores and the
next goal correction. It calls the existing complete `goal_predicate` port;
no observed predicate or score is supplied to it.

The candidate's `position_half` skips the entire correction. Otherwise the
original evaluates `006CB780(match, candidate)`. The tactical flags queried at
006C6F2A/006C6F75/006C6F9F belong to **match+F582, the subject**, not the
candidate. The tested flag is EDX bit 0, or bit 32 of the full u64 return.

| Goal result | Bit 32 clear | Bit 32 set |
| --- | ---: | ---: |
| 0 | 0 | 500 |
| 1 | 2000 | 4000 |
| 2 | 4000 | 8000 |

Subtract this amount from the bound score and add it to the quality score,
with x86 dword wrapping. This block performs no floating arithmetic or RNG;
the goal helper has its previously verified finite pitch/angle domain.

The CCH5 full-caller oracle records whether the goal helper was called and its
actual AL result, followed by both scores at 006C6FC6. The latter passive
observer preserves flags/registers and replays the original six-byte MOV.
The return observer invokes the actual original helper. Every observed full
call is compared against an uninstrumented baseline, including arena, outputs,
selected identity, RNG, x87 control/TOP and diagnostic sentinel.

The replay reconstructs candidate geometry, blocked cell, current angle and
subject flags from the recorded arena. Module angle words are explicit
synthetic fixture inputs: index i has ((i+406)*17)%360. Equal-point lookup uses
the recorded match+8ED8 word. These values are not a live-process capture.

The expanded matrix has 220 fixtures under PC24/53/64. Added fixtures set
opposite subject/candidate bit-32 values, isolate goal outcomes and retain
both teams. Some added configurations terminate before candidate scoring;
coverage assertions count reached checkpoints, not planned fixture labels.
All six goal-result/subject-bit combinations and the half-skip path must occur.
See the [report](../experiments/choice-caller-acquisition-result.json) for counts
and detected output/input mutations.

Manager/context, neighbor and action score blocks, complete proposal generation,
full-state closure, dispatcher integration and live equality remain open.
