# Minimum-distance query: 006C3950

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

## Completed Odin port and bounded live check

`Distance_Candidate` supplies signed slot/x/y, busy byte and already resolved
unsigned tactical word. `minimum_candidate_distance` takes twenty ordered
candidates, signed target coordinates and the original include-busy byte.
It has no pointer traversal, RNG or writes. The caller selects the side and
resolves applicable tactical words using the original getter semantics.
Coordinate rejection occurs only for geometry actually read: a fully filtered
set returns 5000 even for out-of-pitch target bytes; a zero-distance early
return does not inspect later geometry. Rejections are a bounded API policy,
not claimed original results for invalid coordinates.

[Port report](../experiments/minimum-distance-port-result.json): 2,519,424
float32-bit comparisons, zero differences, 982 rejected coordinate cases,
five skipped-read cases and a detected output mutation.

[Live report](../experiments/minimum-live-01-result.json): forty calls from
`00711069` (return `0071106E`) during Blackburn–Arsenal, 18 August 2001,
second-half clock 790..826. Side 1 has 25 calls, side 0 has 15; every call
uses include-busy=1. Eighty x87 samples are `027F`, and PRNG is identical at
each entry/exit. All forty exact results agree with Odin; a bit mutation is
detected. Twenty-seven results are zero; the rest are finite nonzero distances.
No live sentinel-5000 or other-caller/flag coverage is claimed. Six instruction
sites are independently checked restored after detach.

The tracer retains eighty register bytes, status/TOP and control word. Its
controlled fixture verifies two return sites and known float32 values
0/5000/1.41/13.6 at TOP 6 and 7. In this Wine, registers occupy physical slots;
the checker selects TOP and rejects values other than exact zero/normal
float32. TagWord is retained but not used to infer value. Live return TOP
was 7. Software breakpoints alter timing.

The game later finished Blackburn 1–2 Arsenal outside the helper trace and
remains on Full Time. The match result is not a port validation. The compound
substep is described separately in [spatial-preparation.md](spatial-preparation.md).

```sh
python3 tools/penalty_oracle/check_minimum_distance.py
python3 tools/runtime_probe/check_minimum_trace.py --label minimum-live-01 --gui minimum-tactics-return.png minimum-observing.png
```
