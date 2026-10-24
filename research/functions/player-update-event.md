# Player update after record miss and event004D9460: D1–D10 — 2026-10-23

This series crosses the previous gate-hit boundary. It implements normal
non-null event construction004D9460 and the continuous8672F8..8674D4 tail,
using the existing actual gate model. It does not implement current event
handlers or claim that constructing an event delivered a notification.

Reproduce:
`PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_player_update_event.py`.
[Machine report](../experiments/player-update-event-result.json).

| Step | Domain / observation |
| --- | --- |
| D1 | Real77BBE0 constructor, zeroed50 parameter slots, copied8-byte date and date flag |
| D2 | Actual club ID and source ID in parameter0/2, four club rows/eight source rows |
| D3 | Three name-record DWORDs at+33 in parameter3/4/5; independent and shared name records |
| D4 | Full previous-flags DWORD in parameter6, before player state changes |
| D5 | Parameter7 from signed player+3F>1; all256 byte values |
| D6 | Actual7861E0 without club+CF handler; event+DE cleared, no downstream delivery |
| D7 | Actual7861E0 with stale handler at1..4 below count−16; no downstream delivery |
| D8 | Original867240 passes all guards and flag40-absent gate, then event and tail |
| D9 | Original867240 gate searches real one-node list, rejects matching ID/wrong type, clears40, then event/tail |
| D10 | Original867240 event/tail removes seven flags through real recursive calls and549D60 cleanup |

Each group has1024 cases. D1–D7 deliberately overlap ordinary construction
coverage; these are ten bounded substeps, not ten top-level stage5 milestones.

## Exact event payload and dispatch boundary

004D9460 uses the actual77BBE0 constructor,54A110 default date constructor,
417C10 date assignment, seven actual785790 writes and actual7861E0 dispatch.
Event type is0xBC0, subtype byte0; parameters0,2,3,4,5,6,7 contain club ID,
source ID, the three name DWORDs, previous flags, and signed comparison result.
Parameter1 and all unused parameters remain zero. Date bytes occupyCD..D4,
date flagD5, zero fieldsD6..DD. Dispatch clearsDE. The report serializes223
actual initialized bytes plus one explicit zero padding byte; that padding
is not read from the original stack.

7861E0 reads club+CF, clears event+DE, and exits when the handler is absent
or its signed ID is below globalAE2364−16. Equality belongs to the active
handler path785D40 and is rejected by the Odin API. The bounded API accepts
nonnegative handler IDs and count>=16 for present handlers; integer-wrap
and error-logging paths are not included. Event construction has no RNG.

## Continuous native update versus production port scope

D8–D10 enter the real867240, not a replacement suffix. Lookup004CF5A0 caches
the actual player, non-type5/club/source61/4E/49/veto/4F guards pass, and the
actual8C5450 either skips search or misses on the real list. Original004D9460
then constructs and dispatches the event. The updater clears only4E.bit8,
writes wrapped source59+source5B+5 to player44, resets unsigned player3E>0,
and raises signed player3D below15 to15.

D10 uses clubCF==source, so original866F60 returnsfalse even for nonzero
flags. The handler is stale, so there is no downstream event processing.
The updater removes10,1,4,8,100,80,10000 in that exact order. Each removed
flag causes another real867240 call; its real lookup/cache runs, then it
returns at the now-cleared4E.bit8 guard. Actual549D60 clears only the first
matching schedule pair. Both schedule pairs and all neighboring rows are
checked. The corpus has7168 recursive updates and7168 ordered cleanup calls.

The production Odin API `player_update_record_miss` composes the real gate
model, event model and tail **from8672F8**, with explicit eligibility
preconditions. It does not port the entire867240 guard prefix or replace the
older reaction APIs with an unrestricted updater. Production port input
contains initial player/mapping bytes and event/source/list inputs; native
helper results are not fed into the implementation as expected inputs.

## Verification and limits

10240 cases,10240 constructed events,71680 parameter writes,3072 continuous
native updates,7168 recursive updates; zero Odin differences. Native observers
forward into original functions and check parameter-write order and recursive
cleanup order. The original runs again without observers; final full player,
mapping, list and flag buffers must agree. Full native cache pointer is checked,
not merely whether it is non-null. All immutable source/club/name/aux/root/
context/node/record buffers and neighboring player/mapping rows are guarded.
ESP, nonvolatile registers, x87 control word/TOP and SEH must be preserved.

The static inventory checks all533 instructions in eight functions and the
absolute operands against PE bytes and a fresh disassembly. It includes error
branches for inventory only; error logging and active785D40 are fatal in the
native harness. Two complete runs must be identical. Every one of436 serialized
output bytes is individually mutated and must be rejected by the checker.

This is a private EXE mapping; no game entrypoint or live process is executed.
The original EXE file hash is checked before/after. Only one reference corpus
is retained after success; repeat and mutated files are removed.

Remaining: active785D40 and its transitive dependencies including00419840,
full updater guard-prefix integration in the production reaction path, wider
record overlaps, continuous reaction→queue/expiry integration, and live proof.
Neither the complete category12 graph nor stage5 is closed by this series.
