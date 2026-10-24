# Active type81: series A1–A10 — 2026-10-23

`records.notify_reaction_81_active` implements active reaction81 for present
player/source61/club, player+35 low6bits=5 and globalAD9C6C=null. It executes
the active flag, morale, manager relation and attribute branches. This is a
bounded port, not a completed category12/expiry/queue implementation.

Reproduce:
`PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_reaction_active.py`.
[Machine report](../experiments/notify-reaction-active-result.json).

## Ten substeps

| Step | Checked behavior |
| --- | --- |
| A1 | Flag20000: ordered RNG(source+5B),RNG(25), greater-than comparison and actual player method |
| A2 | Flag20 with its separate RNG sites and actual method |
| A3 | Flag40 with its separate RNG sites and actual method |
| A4 | Combined flags, method order and first-match cleanup of schedule pairs |
| A5 | Signed player+44 plus15 clamped to[-100,100], including no removed flag |
| A6 | Real manager membership/removal/insertion helpers and nested RNG(3) |
| A7 | Signed source61+B threshold7250 and subtraction5 from the RNG bound |
| A8 | All four RNG(4) attribute variants and signed byte limits1/20 |
| A9 | Source61==player, so a later source61+44 decrement changes the same morale byte |
| A10 | More than8 draws per call, complete long trace and cursor refill at multiple sites |

Every substep has1024 independent native fixtures. The game entrypoint
is not invoked. All execution uses a privately mapped original EXE.

## Reference corpus

| Step | Cases | Draws | Removed flags |
| --- | ---: | ---: | ---: |
| A1 | 1024 | 6670 | 259 |
| A2 | 1024 | 6681 | 257 |
| A3 | 1024 | 6658 | 247 |
| A4 | 1024 | 10769 | 761 |
| A5 | 1024 | 4615 | 0 |
| A6 | 1024 | 10327 | 2763 |
| A7 | 1024 | 4629 | 0 |
| A8 | 1024 | 4804 | 0 |
| A9 | 1024 | 10741 | 759 |
| A10 | 1024 | 10296 | 2900 |

10240 cases,76190 draws and7946 original flag removals match the independent
Odin port. Repeat is identical; observed/unobserved originals agree. All5397 controlled
mutations are detected, including trace records beyond the old8-record limit.
The longest call has12 draws; refill occurs at11 distinct sites. Static audit
covers279 player-helper instructions and19 relocations, plus the existing
parent/resolver/relation inventories. Fresh checker regressions against existing
original corpora: preceding ten-step batch10240/0, distinct-club reaction7680/0,
continuous parent/alternate2624/0. Records package and diff checks pass.

## Flag helper closure and its explicit guard

The native harness calls original008674E0 with each selected mask. It clears
the mask, calls original00867240 with the old flags, then calls00549D60.
The reached00867240 path derives source from the actual global source table,
executes004CF5A0, writes the actual resolved player pointer to00AE1080 and
returns early because resolved player+35 low6bits equal5. The eight-row source
and player tables use consistent IDs/backreferences; lookup results are not
supplied by a success stub. Buffers outside the selected source/player rows
are checked unchanged.

The complete static bytes of00867240,008674E0 and00549D60 are inventoried and
independently checked, but this does **not** port the full00867240 graph.
Its paths past the type5 guard can recalculate player/club state and remain
open. Unexpected entry into deeper helpers866F60/8C5450/4D9460 is fatal in
the native harness. Those helpers do not return canned success values.

00549D60 reads the source's stride79 mapping row. A mask matching row+37
clears row+27 and row+37 toFFFFFFFF, then returns. Otherwise a mask matching
row+4B clears row+3B and row+4B. When both mask slots match, only the first
pair is cleared; duplicate masks are explicitly covered. Unrelated flags,
rows and bytes are preserved.

## Reaction semantics

For masks20000,20,40, the original and port test the current flags in that
order. If RNG(signed source+5B)>RNG(25), the method removes the flag. If no
flag was removed, another RNG(signed source+5B) decides whether to improve
player+44. Any nonzero result, including a negative result, improves that
signed byte by15 and clamps it to[-100,100].

A removed flag selects message reaction2 and the existing positive relation
helpers when a direct manager exists. Merely improving morale leaves
reaction0 and does not call these relation helpers. Effect is1 on every
admitted path in this bounded domain. The AD9C6C-dependent00419840 event path
is excluded by the explicit null-context fixture, not replaced with a result.

The final RNG bound is signed(source+5B)+signed(source+59), minus5 only when
signed16(source61+B)>7250. High-bit words32768/65535 must therefore not receive
the correction. If that draw is less than RNG(20), RNG(4) selects:

- 0: increment signed source+57 if<20; decrement source+5D and source61+44
 if signed value>1; decrement source+59 if signed value>1.
- 1: increment source+57 if<20 and decrement source+59 if>1.
- 2/3: decrement source+5D and source61+44 if>1; source+59 is unchanged.

When source61 points at the player, the decrement reads the morale value
**after** its possible plus15/clamp. The source61+44 output and player+44
output must then identify the same final byte. Other pointer aliases are not
part of this series.

## Trace, observations and comparisons

`Notify_Active_Trace` stores16 records without changing the existing shared
8-record random trace or its users. Each actual bound here is within65535,
so the traced bounded RNG emits one record per call. The native trace records
ordered site/bound/result/cursor before/after; final cursor/bias/CRT state is
compared independently through the existing Odin random module. Original
0090CFC0 and CRT00946A04 are executed, including refill. Initial CRT seed is
explicit; clock-derived initial seeding is outside scope.

For every case, observed and unobserved original executions compare the
prepared222 bytes, all880 table bytes, both six-entry relation lists, source
attributes, player/aux fields and flags, cache pointer and final RNG state.
The observed run additionally exposes exact helper order, removed-mask order,
the actual resolver result and RNG trace, compared against Odin. Source,
name, club, manager, source-table/player-table neighbors and auxiliary buffers
have guards; writable fields are the three source attributes, selected
player+44/+45, source61+44, four schedule words and source relation entries.
ESP/nonvolatile registers, x87CW/TOP and SEH are preserved.

## Remaining work

- Full00867240 recalculation outside the type5 guard.
- AD9C6C-dependent00419840 path, including its no-dispatch outcome.
- Broader source/manager/record overlaps with active81.
- Continuous category12 reaction→gate/queue/expiry and live evidence.

The ordinary message and expiry APIs still reject category12 unless a caller
uses the explicit bounded reaction interfaces; this change does not silently
add incomplete reaction behavior to those flows.
