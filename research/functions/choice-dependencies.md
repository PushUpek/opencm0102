# 006C6A30 dependency status and next oracle order

[Static exports](choice-dependencies-static.json) include decompilation of 22
functions and full assembly of the small predicates, flag lookup and selected
larger dependencies. [Caller contract](corridor-choice.md) remains unchanged.
This is an explicit frontier, not a closed transitive graph.

## Completed position leaves

`src/sim/geometry/position_predicates.odin` ports these literal conditions:

| Original | Port | Condition |
| --- | --- | --- |
| 0070DFA0 | position_half | side 1 and signed y>=6, or side 0 and y<6 |
| 0070DF40 | position_end | side 1 and signed y<3, or side 0 and y>8 |
| 0070DEF0 | position_own_end | side 0 and signed y<3, or side 1 and y>8 |
| 0070DF20 | position_wide | signed x<2 or x>6 |
| 006F5B20 | position_box_target | signed x in 2..6; selector 1 uses y=10..11, every other selector uses y=0..1 |

No football role or event identity is inferred from these conditions. The
first four take player in ECX and define AL only. `006F5B20` also takes a
stack selector and returns 0/1 with RET 4. None calls other functions, changes
memory, uses RNG or x87. Dirty surrounding player bytes remain preserved.

Run `python3 tools/penalty_oracle/run_position_predicates.py`.
[Report](../experiments/position-predicates-result.json): 327,936 rows,
459,008 output comparisons, zero differences, identical repeat and five
output mutations detected. For each of the three side/y predicates, all
256*256 byte pairs are tested; wide tests every x byte. Box tests all 256*256
x/y byte pairs with selectors 0/1/2/255. Assembly establishes exact selector
1 versus every other value; the latter three are branch representatives,
not a claim of enumerating all 256 selectors. Coordinates retain signed
byte semantics even outside the pitch. Native checks preserve player bytes
and x87 CW/TOP. Original game files are not changed.

## Completed two-word tactical flags

The decompiler shows `007163C0` as void, but its actual callee `005B5270`
returns **EDX:EAX**, both preserved through RET. EAX reads the low dword,
EDX the high dword at:

```
match + AA6D + signed_side*18E3 + signed_slot*8
```

The caller uses flags from both halves. Capturing EAX alone would lose
real inputs to candidate scoring. `src/sim/geometry/tactical_flags.odin`
returns u64 from normalized table rows. Side 0/1 and every signed slot
-128..127 are supported in the oracle domain; negative slots address bytes
before the nominal slot-zero table and are represented explicitly, never
replaced by zero flags. Table rows index slot+128. This 8-byte table differs
from both tactical word and tactical byte tables used by earlier helpers.

Run `python3 tools/penalty_oracle/run_tactical_flags.py`.
[Report](../experiments/tactical-flags-result.json): 16,384 cases / 32,768
dword comparisons, zero differences, identical repeat, four detected mutations
covering low/high output, side and signed slot. Both original functions run;
32 table patterns exercise independent low/high words. Entire match and
player bytes are checked unchanged. No meanings are assigned to flag bits.

## Reuse versus integration

The pointer-relation leaves `00547840` / `00547810` already have a validated
port in `penalty.working_relation_matches` (Manager_28 / Manager_1C groups).
Their [existing report](../experiments/relation-helpers-result.json) covers
98,304 configurations / 393,216 comparisons. All recorded source hashes were
checked against the current files in this session. Preserve pointer identity
and null semantics; do not replace these with staff IDs or duplicate the port.

The previously verified PRNG, distance lookup and tactical-word lookup are
also reusable primitives. They still need complete candidate-choice inputs
and caller integration. In particular the earlier decision trace's eight
fixed RNG records do not establish capacity for a 20-player scoring loop.

| Direct target/group | State |
| --- | --- |
| 0090CFC0 | verified RNG core; capture/replay capacity for this caller still open |
| 006F09B0, 00717410 | verified distance/tactical-word primitives; caller integration open |
| 0070DFA0, 0070DF40, 0070DEF0, 0070DF20, 006F5B20 | leaf oracle/ports completed here |
| 007163C0 -> 005B5270 | full EDX:EAX oracle/port completed here |
| 00547840, 00547810 | reuse existing validated relation port |
| 006CB780, 006F4650, 006FA1E0 | full bounded pitch/tactical oracle/ports; see goal-predicate.md |
| 006F9F90, 006CB9B0 | complete bounded pitch/float gate oracle/port, explicit runtime angle word; see angle-gate.md |
| 006CBAD0, 006BD5B0 | complete bounded-domain oracle/ports; see forward-guards.md |
| 006E1CD0 | complete first-match token lookup oracle/port; object+23 caller adapter pending |
| 006BCE80 | complete flags-0 closure oracle/port, real RNG and per-cell f80 scores; see neighbor-choice.md |
| 00713E90 | complete action/short-output closure in bounded finite domain; see action-direction.md |
| 00897DC0 | reached valid-record closure oracle/port, parent walk and availability; diagnostics excluded; see external-lookup.md |
| 00945640 | known truncation primitive; each caller x87 input sequence must be ported |
| 00945FF0 | reachable count 0..2 power/×100/ftol oracle and integer-output port complete; see choice-power.md |

## Newly exposed transitive frontier

- `006F9F90` uses a signed-delta angle table at B67C30, current short angle
  player+19A, mode-dependent threshold, and optional byte-output/RNG branch.
  Mode 0 selects threshold 75, but the actual root caller uses additional
  modes; do not port only mode 0 and call this closure complete.
- `006CB6C0` uses the same table; equal points instead read match+8ED8.
  Preserve this special case and signed delta bytes.
- `006F9F90` additionally calls `006CBC00`, whose raster resembles the completed
  `006CC070` but calls **006CD330**, uses different mode arguments and has
  different endpoint treatment. It cannot be replaced with corridor_count.
- `006CB780` also needs `006FA1E0` and `006F4650`; the latter reaches
  `006F9F90`. Close that shared angle chain first.
- `00897DC0` reaches `008982B0` and an external table rooted at AE23BC. Its
  error branches reach diagnostics and set B67A34. Valid-record-domain
  exclusions must be explicit and must not become fabricated return zeros.

The shared gate closure is now compared in [angle-gate.md](angle-gate.md),
including the original mode-2 cell helper, exact threshold sequence and RNG.
The next combined predicate is now compared in [goal-predicate.md](goal-predicate.md).
The forward guards and record lookup are now compared in [forward-guards.md](forward-guards.md)
and [record-lookup.md](record-lookup.md).
The flags-0 neighboring score is now compared in [neighbor-choice.md](neighbor-choice.md).
Action direction is now compared in [action-direction.md](action-direction.md).
The reachable power/×100/ftol block is now compared in [choice-power.md](choice-power.md).
The external record family is now compared in [external-lookup.md](external-lookup.md).
Static ESP/CFG, call sites, outputs and constants are now audited in
[choice-caller-audit.md](choice-caller-audit.md).
The first complete native invocation corpus now checks baseline/observer equality,
RNG replay and ftol observations: [acquisition](../structures/choice-caller-acquisition.md).
All direct RNG/ftol sites now have acquisition coverage. Generated-record
fixtures and 12,672 actual query replays are included in CCH3.
The first independent score block now matches 6,270 full-caller checkpoints:
[choice-initial.md](choice-initial.md).
Next work: goal/tactical and manager/context score adjustments, then remaining
arithmetic/proposal generation and full-state domain closure.
The full choice oracle/port and earlier live measurement remain open.


## Remaining direct families: fresh instruction observations

[Additional static exports](choice-remaining-static.json). These observations
narrow future oracle domains; they do not close a transitive dependency.

- The single `006C6A30 -> 006BCE80` call at `006C72C4` passes literal flags 0.
  That reachable flags-0 closure is now compared in [neighbor-choice.md](neighbor-choice.md); broader
  flags modes can be excluded only with this caller-specific contract.
- `00897DC0` calls `008982B0`. The latter reaches `00600A50`, `005409B0`,
  `0053B900`, external roots AE235C/AE2364 and diagnostic branches. Supplying
  a fabricated index or null record would skip original decision logic. The
  reached valid-record closure now executes these helpers in the original oracle;
  [external-lookup.md](external-lookup.md) states its domain and remaining limits.
- Before `00945FF0`, `006C76A1` loads integer `3-count`, then `006C76A8`
  loads double **3.0** from 968930. The wrapper does FXCH and serializes
  arguments as `(3-count, 3.0)` before calling `00946012`; it is not safe to
  reverse the operands based on the top-of-stack value or the decompiler.
  The next multiply is double **100.0** from 9688A8, followed by original
  ftol. The reachable count 0..2 block now has an original oracle: final
  results 2700/800/100 across PC24/53/64, while PC64 retains a small f80
  transcendental residue for 3³. See [choice-power.md](choice-power.md).
