# 006FA1E0, 006F4650 and complete 006CB780

[Instruction exports](choice-dependencies-static.json),
[original comparison report](../experiments/goal-predicate-result.json).
Port: `src/sim/geometry/goal_predicate.odin`.

The explicit domain uses pitch coordinates x=0..8,y=0..11, sides 0/1,
40 normalized roster entries, signed slots, tactical words, null/current-match
pointer identities, the selected runtime angle-table word and PC24/53/64.
It does not reconstruct angle-table initialization. The output is literal
AL=0/1/2; no football action identity is assigned to these three values.

## Helpers and shared comparison

`006FA1E0` takes subject in ECX and returns the exact f32 distance-table value
in ST0, to point (4,11) for side 0 and (4,0) otherwise. The port retains its
bits. Synthetic non-pitch addresses that the unchecked original could read
are outside the port domain.

`006F4650` returns AL=1 immediately when x is in 3..5 and y is at that target
end line. Otherwise it calls the **original** `006F9F90` with that point,
mode 0, two zero float arguments and null output. The actual constants make
the x87 threshold, corridor and RNG branches unreachable in this wrapper.
This is a caller-specific closure; the previously completed full angle gate
still has separate coverage for those other branches.

The port reuses `angle_passes`, the literal signed-short comparison extracted
from the validated full angle gate. The full original angle oracle was rerun
after extraction: all 98,304 cases still match, with the same 22,710 real RNG
calls and 283 precision-sensitive inputs. This refactor did not alter the
original RNG implementation or previous step APIs.

## Combined predicate 006CB780

ECX is match; stack argument is subject; RET 4. Its exact decision order is:

1. If `0070DFA0` is true, return 0.
2. Resolve the subject's cell and read its opposite-side count byte at
   `M+215E+(y+12*x)*5A+58+(side==0)`. **Every nonzero byte** returns 0,
   including negative signed counts. This differs from the corridor scans.
3. Obtain original goal-distance, add double 0.5 and store f32. If
   `006F4650` is false, load that f32, add double 1.0 and store f32 again.
4. Scan all 20 opposite-side roster entries. Skip signed slot<0 and exact
   tactical word==1. Any eligible distance **<=** threshold returns 0.
5. Scan all 20 same-side roster entries with the same filter. Any eligible
   distance strictly **<** threshold returns 2. Subject is not excluded.
6. Return 1 if neither scan returned.

The word filter is an exact 16-bit comparison, not bit 0; words 257 and 65535
are eligible. Original `00717410 -> 006C38C0` returns zero for null match
or out-of-range slots, making those active entries eligible. Candidate side
selects its tactical table even when its side differs from its roster array.
The port reuses the verified tactical-word primitive with these guards.

Each addition stores f32 before later comparison. In the verified distance
range, the exact sum of a f32 table value and 0.5/1.0 needs fewer than 53
significant bits: PC53/64 round only at the f32 store, while PC24 already
rounds to that same f32 value. Thus explicit f32 operations reproduce all
three original PC cases here. No such simplification is applied to the
separate precision-sensitive full angle threshold.

## Oracle and evidence

Run `python3 tools/penalty_oracle/run_goal_predicate.py`.
The private PE executes all three original functions and their complete
applicable calls: `0070DFA0`, `006F9F90` with the literal restricted arguments,
`00717410`, `006C38C0`, `006F09B0`. No predicate or tactical lookup is replaced.
A fingerprinted observer at `006CB7FA` records the actual stored threshold,
restoring the displaced MOV/XOR instructions and their register/flag effects.
The shared loader also patches an unused penalty fragment outside the closure.

**98,304 configurations, 294,912 function outputs and 196,608 threshold/tag
comparisons, zero differences**, identical repeat. Result counts:

| AL | Observations |
| --- | ---: |
| 0 | 76,128 |
| 1 | 10,149 |
| 2 | 12,027 |

Threshold observation executed 37,488 times. The normalized fixtures cover
both sides and pitch positions; signed slots including negative, 11 and 127;
null/current-match pointers; inactive/active subject; empty/opponent/own scans;
exact versus bit-only tactical filtering; nonzero negative block bytes;
selected-angle boundaries 74/75/76 and short extremes. Heading/table words
are explicit input samples, not an exhaustive enumeration of all word pairs.
All three PC modes produce identical outputs in this domain, as predicted.

Seven mutations detect distance, facing, combined result, threshold tag/bits,
block byte and selected angle word. Native checks preserve the entire 64 KiB
match, external tactical words, RNG globals and x87 CW/TOP. No RNG path is
reachable in this particular closure, as established by its literal arguments.
This is synthetic helper evidence, not live or full candidate-choice equality.

The subsequent [forward guards](forward-guards.md) and [record lookup](record-lookup.md)
now have complete standalone oracle/ports. Next are the larger neighboring
evaluation `006BCE80` and action/external-record/numeric helpers. The complete
`006C6A30` oracle and its caller integration remain open.
