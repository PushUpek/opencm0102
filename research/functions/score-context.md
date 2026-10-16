# 006CE310: score-context bytes

This complete helper takes ECX=match and seven stack arguments: side byte,
five distinct byte-output pointers and a mode byte. It pops 28 bytes and
returns **AL only**. Upper EAX bits are not a meaningful difference result:
the final SUB uses registers whose upper bits are unrelated pointer fragments.
All five output bytes are initialized. The function does not change the match,
fixture, clock or PRNG. [Assembly](decision-continuation-static.json).

At dispatcher `007110E2`, mode is zero and side is subject+27. Relative to ESP
at `007110BB`, the five outputs are +4A, +4B, +6F, +6D, +6E. These addresses
account for every intervening PUSH; they are not five consecutive locals.

First output means requested-side score, second opposite-side score. Side zero
keeps home/away order; any nonzero byte swaps it. Match +F5BD/+F5F3 contribute
raw score bytes. Fixture pointer is at match+4792. Signed fixture type +30
passes through `004B0850`: signed remainder 10 below 1000, otherwise zero.
Remainder 3 sets output five. It is not a score mutation.

Fixture byte +4B == FF disables further aggregation. Otherwise add +4B/+4C
to home/away with byte wrapping, set output four to one, and compare the
**signed aggregated bytes**, with a one-point mode adjustment for nonzero mode.
The adjustment applies to home for side zero, away for other sides. At a tie,
flag 4 disables output three; flag 4000 also disables it when signed match
+8ED4 <=990. The remaining comparison uses **unsigned original away score**
plus the adjustment, against **signed fixture +4B**: less for side zero,
greater for nonzero side. This mixed signedness is deliberate in the port.
If output three is set, return AL=1, else return the low byte of output1-output2.

[Measurement](../experiments/score-context-result.json): 262,144 original
cases, identical repeated corpus, 1,572,864 matching byte comparisons.
All signed fixture types, current score-byte pairs and previous score-byte
pairs are enumerated in separate groups, followed by generated complete
inputs. Six output mutations are detected. Output three is set in 16,646 cases.
All match/fixture bytes and three raw private PE PRNG globals are checked
unchanged per call. Distinct output pointers are the bounded API contract;
arbitrary aliasing is not claimed. No live helper or extended-step validation
is included in this result. The shared loader patches an unused penalty span.

```sh
python3 tools/penalty_oracle/run_score_context.py
```
