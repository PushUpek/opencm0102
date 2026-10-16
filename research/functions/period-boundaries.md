# Observed period transitions

Target and process: the hash-verified isolated `cm0102.exe`, Arsenal–Liverpool,
Charity Shield, 12 August 2001. The original EXE files were unchanged.

`trace_period.c` records primary-thread calls from `006BD930` to the immediate
return at `006B9EED`, with nested bounded RNG and refresh-caller entries.
It is armed near each boundary; intervening ordinary game actions are outside
the trace. The controlled fixture verifies three entry/exit pairs, twelve RNG
entries, three refresh entries, detach and successful child completion.

| Observation | Half-time | End of regulation |
| --- | --- | --- |
| Completed helper calls | 77 | 53 |
| Final entry tick / boundary / added units | 536 / 495 / 40 | 1019 / 990 / 28 |
| Final return AL | 1 | 4 |
| Exit tick / boundary / added units | 495 / 990 / 0 | 1019 / 0 / 28 |
| Exit event / series bytes | 8 / 0 | 8 / 4 |
| Nested bounded RNG entries | 0 | 3 |
| Nested refresh-caller entries | 0 | 0 |
| x87 samples, all `027F` | 154 | 109 |

Both final calls enter one unit beyond `boundary + signed added`. Preceding
calls return zero. The half-time call resets the tick to 495 and establishes
the 990 boundary. The GUI then shows Half Time, 45, 0–0.

The second-half final call leaves tick 1019, clears the boundary, and selects
series byte 4. Its three observed RNG bounds are 7, 7, 5, returning to
`006CE7D7`, `006CE7F1`, `006CE80B`. Model-predicted results are 0, 3, 4;
all observed pre-states and the final state match. The GUI stops at minute 90
on Arsenal Penalty Takers. This match proceeds directly to penalties; an
extra-time transition was not observed.

The entry/exit records establish the sequence of helper invocations and their
net state changes, not the order of individual stores within each invocation.
The added-time byte can change between helper calls; these traces do not
attribute all of its producers. Neither absence of RNG at half-time nor absence
of refresh inside these helpers applies to the surrounding pause/resume code.
Software breakpoints affect timing. Only the primary thread is measured.

Reports: [half-time](../experiments/period-half-01-result.json),
[regulation end](../experiments/period-full-02-result.json),
[fixture](../experiments/period-tracer-self-test.json).
All four original instruction bytes were independently reread after each
detach, and each saved RNG table matches the previously established hash.
The unarmed `period-full-01` attempt was cleanly detached at an injury pause
before collecting boundary calls; it is not evidence of a period transition.

Recheck saved evidence:

```sh
python3 tools/runtime_probe/check_period_trace.py --label period-half-01 --gui period-half-state.png
python3 tools/runtime_probe/check_period_trace.py --label period-full-02 --gui period-full-state.png
```
