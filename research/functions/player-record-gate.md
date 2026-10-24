# Record gate008C5450 and complete list lookup: C1–C10 — 2026-10-23

`records.player_record_gate` ports complete008C5450,004CCA30 and0068D1B0
for eight source/player slots, four club rows and up to eight acyclic nodes.
It includes list mutation and lookup behavior, not a supplied lookup result.

Reproduce:
`PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_player_record_gate.py`.
[Machine report](../experiments/player-record-gate-result.json).

## Ten substeps

| Step | Native domain |
| --- | --- |
| C1 | Bit40 absent: do not search or change cursor |
| C2 | Null list pointer: miss clears only bit40 |
| C3 | Empty list: reset cursor and execute iterator once |
| C4 | Null payload: stop even if a successor has a matching record |
| C5 | Matching ID/wrong type and wrong ID/type2: exhaust the list |
| C6 | Matching ID/type2 at first, middle or last position |
| C7 | Duplicate IDs: first matching ID/type2 wins |
| C8 | Optional output pointer and real club-table stride581 |
| C9 | Stale cursor reset, non-linear chains and preservation of other flag bits |
| C10 | Actual method/update/veto/gate/lookup/iterator/cleanup caller after4F guard |

Each substep contains1024 fixtures. The corpus has4352 hits and22914 actual
iterator calls, with zero differences against Odin. The native test runs both
with and without observers and repeats the complete corpus. Repeat is identical;
1078 controlled output mutations are rejected. Static inventory covers all72
instructions (38 gate,25 lookup,9 iterator) and2 absolute relocations; the only
callee targets are the actual lookup and iterator. Hashes are in the report.

## Exact list and gate semantics

Gate context+86E holds the flag-table pointer; source.id selects an8-byte row.
If bit40 of the first byte is clear,008C5450 returns0 immediately. Otherwise
it calls004CCA30 with globalAE1050 as the lookup container and source.id.

Container+34 holds an optional list pointer. On every entered non-null list,
004CCA30 copies list+2 (head) to list+A (cursor).0068D1B0 reads cursor; if
non-null, it returns node+0 payload and updates cursor from node+6. These are
packed, potentially unaligned pointers, faithfully represented in the native
fixtures. Nodes use varied address orders; walking a flat record array is not
equivalent to following the next pointers.

A null iterator result terminates the lookup. This includes a non-null node
whose payload is null: cursor has already advanced, but later nodes are not
searched. A non-null payload matches only when its ID equals the requested
source ID and byte+50 equals2. The first matching payload is returned, leaving
the cursor at the successor of that node. Exhausting a non-null list includes
the extra iterator call that returns null after its last non-null payload.

On lookup miss, the gate clears only bit40 in the selected flag byte and
returns0. Other seven bits, other source rows and the optional output slot
remain unchanged. On a hit it returns1; if an output pointer was supplied,
it writes `club_base + record.club_index*581`. All four allocated club rows
are observed through their actual addresses, including club index0. A null
output pointer suppresses this write, not the search or successful result.

The Odin interface uses identity tokens0=null,1–8 for nodes/records,1–4 for
club results, preserving the supplied output sentinel when no write occurs.
It rejects cycles/out-of-range reachable tokens and non-null-output hits with
club indices outside0–3 as outside this bounded domain. Those invalid graphs
are not claimed equivalent to the unchecked original.

## Actual caller beyond the previous4F boundary

C10 invokes original008674E0 with mask20 on a player whose flags equal20.
The real00867240 lookup caches the player pointer; after removal the flags
are0, so real00866F60 returns0. These are non-type5 fixtures with player4E
bit8 set, player49=0 and player4F highbits0. The original therefore proceeds
past the4F==70 guard into original008C5450.

The actual linked-list lookup finds a type2 record and returns1.00867240 then
exits at this gate; the original00549D60 performs first-match schedule cleanup.
The native gate-call observer checks the real context/source arguments and
that the caller supplies a null output pointer. It forwards the call into
the original gate and records the actual result. Lookup and iterator observers
likewise invoke their original implementations and record their real results.
No helper result is replaced by a success constant.

This is a native continuous caller with independent gate and final-state
comparison, not a complete production Odin method/update port. Ported APIs
for the earlier reaction paths retain their existing explicit domains. Full
updates following a gate miss would reach004D9460 and remain open; unexpected
entry into that function or RNG is fatal in this harness.

## Verification

The checker compares gate result, cursor, flag byte, optional output token,
actual matched payload pointer, lookup/iterator/caller call counts, final
player flags/cache and both schedule pairs. Native comparisons additionally
guard entire node/record/container/context/source/player/club/aux/mapping
buffers, allowing only the defined cursor/flag/caller writes. Observed and
unobserved final states and direct gate returns agree. ESP/nonvolatile
registers, x87CW/TOP and SEH are preserved. No game entrypoint or code in the
running game is executed; the EXE is privately mapped and its file unchanged.

Fresh checker regressions use existing original corpora: full veto20480/0,
active81 10240/0 and continuous expiry/parent-alternate2624/0. Records package,
Python syntax, hashes and diff checks pass. Repeat/mutated corpora are removed
after success; one2.5MiB reference corpus is retained.

Remaining:004D9460 and updater after all guards,00419840 and event mutation,
reaction/queue/expiry integration and live evidence. Passing this series does
not close stage5 or the entire category12 implementation.
