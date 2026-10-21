# Continuous dispatcher live — 2026-10-20

Measured range: `007110BB..007116A7`, original CM 01/02 EXE SHA-256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Actual Arsenal–Barnsley friendly, Wine bottle `cm-analysis`, PID 340.

| Capture | Calls | RNG events | List appends | Shots | Source +39 changes | Differences |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| decision-full-live-20261020 | 6 | 119 | 2 | 0 | 0 | 0 |
| decision-full-live-20261020-b | 32 | 746 | 7 | 2 | 2 | 0 |
| Total | 38 | 865 | 9 | 2 | 2 | 0 |

Both independent Odin runs agree. Comparison includes the normalized full frame,
BL/cached EBP, all 40 raw player records, full 64 KiB match net changes, pressure
payloads, x87 CW/TOP and ordered RNG site/depth/candidate/bound/result/states.
Keeper caches were compared but did not change in these live samples; cache
rebuild coverage remains supported by the separate constructed corpus.
Eight mutation classes were detected on every live call. This measures net
changes, not a journal of every store, and does not prove full match equivalence.

The debugger uses 77 software breakpoint sites, captures fresh input while the
entry debug event holds target threads, and restores/detaches after the requested
call count. The fast collector reuses only an address plan between entries and
rereads the complete byte read-set within each entry. Independent byte readback
confirmed all 77 sites restored. The six-call controlled debugger self-test has
57 RNG events and three shots, zero baseline/observer or Odin differences.

Reports and provenance:

- [First live replay](../experiments/decision-full-live-20261020-result.json), [capture](../experiments/decision-full-live-20261020-capture-result.json), [cleanup](../experiments/decision-full-live-20261020-cleanup.json).
- [Second live replay](../experiments/decision-full-live-20261020-b-result.json), [capture](../experiments/decision-full-live-20261020-b-capture-result.json), [cleanup](../experiments/decision-full-live-20261020-b-cleanup.json).
- [Controlled replay](../experiments/decision-full-tracer-self-result.json).

The first capture predates batching optimization of the Python runner; its replay
manifest explicitly records that changed acquisition source. Native tracer code
is unchanged. The second capture has no changed acquisition sources.
Raw snapshots/traces and repeated Odin outputs remain under `build/` with the
capture labels; the JSON reports retain their hashes and source hashes.

## Corrections exposed by live data

1. The inline angle lookup supplied to `006F9F90` always reads the angle table,
   including coincident cells. It must not inherit the same-cell fallback of
   `006CB6C0`. The old result omitted zero-bound RNG events despite an unchanged
   final RNG state.
2. The left-route guard must require `source_attack || (source_end && sx >= 6)`.
   The false source-end branch jumps to opposite-flank checks. An isolated replay
   of original code on live case 14 confirms score 3096 / scaled frame value 4953:
   [native diagnostic](../experiments/decision-full-live-20261020-b-14-native-replay.json).
3. Actual F1 is 0.9845366477966309 (3F7C0A98), below the former decoder domain.
   The exact decoder now accepts magnitude 0.5..5000; refreshed numeric fixtures
   include this value, adjacent floats and the lower boundary.

After these corrections, retained full-choice replay covers 3492 calls / 58347
RNG / 86943 numeric observations with zero differences. All three continuous
integration oracles (432 cases each), earlier six-call live choice replay, and
12288 manager numeric cases pass. The historical acquisition report is distinct
from the current [choice regression](../experiments/choice-inline-angle-regression.json).

## Game state and next boundary

Commentary Medium initially suppressed match effects. After the friendly ended
2:1, Game Settings → Sound → Off was applied and verified by reopening settings.
GUI evidence: `build/game-sound-off-20261020.png`. No further match was started.

The next block is [007116A7..00711761](decision-score-margin.md): 55 instructions,
186 bytes independently matched to the EXE, with branch targets audited. Its port
and continuous oracle are TODO 14; this live validation does not implement it.
