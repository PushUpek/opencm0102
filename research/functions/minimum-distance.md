# Next geometry consumer: 006C3950

The 63 verified instructions take ECX=match and four stack arguments: signed
side byte, signed target x/y bytes, and an include-busy byte. The callee pops
16 bytes and returns through ST0. No RNG or match-state writes are present.
[Assembly, decompilation, constants and callers](minimum-distance-static.json).

Scan twenty entries from match `+4796 + side*22D8`, stride `1BE`. Skip negative
signed slots. Read the candidate's tactical word using `00717410 → 006C38C0`;
skip if its **low bit** is set. This is different from `006C3010`'s exact-word-1
tie rule. If include-busy is zero, also skip nonzero candidate busy bytes.
Every nonzero include-busy byte bypasses that busy filter.

For accepted candidates, call `006F09B0(target_x,target_y)` and return zero
immediately for zero distance. Otherwise keep the smallest distance in a
float32 local initialized to `5000.0` (`459C4000`). Thus no eligible entry
returns 5000.0; an eligible entry at the target returns +0.0. The zero return
constant at `00968970` and comparison double at `009689A0` are both zero.
Candidate slot 11 passes the first nonnegative test, but its tactical-word
getter returns zero; a null candidate match pointer also gives word zero.

Verified callers are `00711069` in dispatcher `007109F0`, `006F2E06`,
`006F3415`, `006F34A2` in `006F09F0`, and `00715B5E` in `00714D40`.
This provides a direct dispatcher connection for the next bounded port.

[Original corpus](../experiments/minimum-distance-original-result.json):
2,519,424 cases, zero contract mismatches, identical repeated execution.
Both sides, all 108×108 source/target pairs, PC24/53/64 and include-busy bytes
0/1/255 are covered. Twelve scenarios include no eligible entry, ordinary
distance, words 1/2/3/256/257, busy, a second candidate at target, final entry,
slot 11 and null candidate match. Match bytes and x87 control word are checked
unchanged. All original relative calls execute; three absolute operands are
relocated in private memory. The shared loader patches an unused penalty
fragment. This is not a production Odin port or a live invocation trace.

```sh
python3 tools/penalty_oracle/run_minimum_distance.py
```
