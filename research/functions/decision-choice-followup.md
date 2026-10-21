# Composed dispatcher — 007110BB to before 00711370

Production: `src/sim/geometry/decision_choice_followup.odin`.
`decision_choice_step` composes the existing score/context/pressure step with
`decision_choice_followup` and the independent full `choice_caller`.
The raw choice roster supplies shared player identity, roles, tactics, cells,
RNG and side data. Source word+29 changes before the choice reads that player.

The follow-up covers normal and mode-4 paths, actual corridor-to-goal logic,
both choice call sites 00711296/00711309 with selector -1, score/scaled-score,
selected identity, action, target coordinates and movement outputs. Scaling
preserves signed byte interpretation, low-dword wrapping and signed division
by five. Normal source word is subject+70; mode 4 writes 350+70. It reads the
opponent tactic/flag400 result and stops immediately before the branch at
00711370. This is a bounded dispatcher span, not the entire dispatcher.

## Verification

[Report](../experiments/decision-choice-result.json): 432 configurations
(144 fixtures × PC24/53/64), zero differences, identical repeated corpus,
13 mutation tests detected. There are 369 normal and 63 mode-4 cases,
117 corridor cases, 45 attacking paths, 51 nonzero-pressure cases,
4,044 RNG events and 90 appended list records. The actual call sites execute
324 and 45 times respectively; negative pressure draws are included.

Native execution runs the original continuous span with real score, pressure,
corridor, choice, RNG and HeapAlloc/list append code. Hooks only observe;
baseline versus observed compares complete arena, normalized frame and list
payloads, registers, RNG, x87 CW/TOP and sentinel. Only source+29 and match+8EB2
arena writes are allowed. Private heap identities are normalized, while every
ordered appended 446-byte record payload is compared. Odin independently
computes the same frame, pressure, writes, list payloads and RNG events.

The static audit fingerprints the entire span against the original PE;
[report](../experiments/decision-choice-audit.json).

## Remaining work

Live comparison of the full choice requires an entry-held dependency capture
and extended original trace. The game/match prerequisite was met on
2026-10-20: Arsenal v Barnsley is paused at minute3, 0:0. A real 32-call trace
of the preceding 007110BB..007111F9 step matches Odin, including opaque unused
link-slot bytes. See [live evidence and exact limit](decision-live-20261020.md).
It does not establish live equality of 006C6A30 or this extended span.
Broader match state, all record graphs and the branch at 00711370 remain outside
this integration result.
