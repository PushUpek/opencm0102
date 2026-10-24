# Reaction81 with full player-update callbacks: H1–H50 — 2026-10-23

The new production-library API `records.notify_reaction_81_full` calls
`player_update_full` at each actual flag-removal point. It preserves the raw
player, mapping, record-gate, event and queue state across those calls before
continuing reaction morale, relations, attributes and RNG. The older type5-only
API keeps its explicit contract. This adds a composed library port; it does
not assemble the whole stage5 match engine.

Reproduce:
`PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_notify_reaction_full.py`.
The checker optionally accepts a decimal case index after the corpus path;
normal invocation validates all12800 fixtures.
[Machine report](../experiments/notify-reaction-full-result.json).

## Fifty domains

Each numbered domain has256 fixtures. H1–H48 are six configured updater
families crossed with eight initial reaction-mask subsets. A configured later
guard is reached only if earlier predicates pass; no helper result is forced.
H49/H50 additionally reach a real active nested queue. These are50 bounded
integration substeps, not50 top-level stage5 milestones.

| Step | Updater family | Initial masks |
| --- | --- | --- |
| H1 | Eligible normal updater | none |
| H2 | Eligible normal updater | 20000 |
| H3 | Eligible normal updater | 20 |
| H4 | Eligible normal updater | 20020 |
| H5 | Eligible normal updater | 40 |
| H6 | Eligible normal updater | 20040 |
| H7 | Eligible normal updater | 60 |
| H8 | Eligible normal updater | 20060 |
| H9 | Resolved type5 early exit | none |
| H10 | Resolved type5 early exit | 20000 |
| H11 | Resolved type5 early exit | 20 |
| H12 | Resolved type5 early exit | 20020 |
| H13 | Resolved type5 early exit | 40 |
| H14 | Resolved type5 early exit | 20040 |
| H15 | Resolved type5 early exit | 60 |
| H16 | Resolved type5 early exit | 20060 |
| H17 | Player4E.bit8 absent | none |
| H18 | Player4E.bit8 absent | 20000 |
| H19 | Player4E.bit8 absent | 20 |
| H20 | Player4E.bit8 absent | 20020 |
| H21 | Player4E.bit8 absent | 40 |
| H22 | Player4E.bit8 absent | 20040 |
| H23 | Player4E.bit8 absent | 60 |
| H24 | Player4E.bit8 absent | 20060 |
| H25 | Player49 nonzero | none |
| H26 | Player49 nonzero | 20000 |
| H27 | Player49 nonzero | 20 |
| H28 | Player49 nonzero | 20020 |
| H29 | Player49 nonzero | 40 |
| H30 | Player49 nonzero | 20040 |
| H31 | Player49 nonzero | 60 |
| H32 | Player49 nonzero | 20060 |
| H33 | Player4F high nibble70 | none |
| H34 | Player4F high nibble70 | 20000 |
| H35 | Player4F high nibble70 | 20 |
| H36 | Player4F high nibble70 | 20020 |
| H37 | Player4F high nibble70 | 40 |
| H38 | Player4F high nibble70 | 20040 |
| H39 | Player4F high nibble70 | 60 |
| H40 | Player4F high nibble70 | 20060 |
| H41 | Matching type2 record gate | none |
| H42 | Matching type2 record gate | 20000 |
| H43 | Matching type2 record gate | 20 |
| H44 | Matching type2 record gate | 20020 |
| H45 | Matching type2 record gate | 40 |
| H46 | Matching type2 record gate | 20040 |
| H47 | Matching type2 record gate | 60 |
| H48 | Matching type2 record gate | 20060 |
| H49 | Active nested queue and RNG refills | 20060 |
| H50 | Active nested queue and player==source61 | 20060 |

## Intermediate method state is part of the proof

Each successful reaction draw invokes original8674E0→867240, with real
866F60 veto,8C5450 record gate,004D9460 event construction and549D60 schedule
cleanup as dictated by the input. Native observers forward into the original
implementations. The oracle captures all80 player bytes and79 mapping bytes
plus explicit padding immediately after every method return, before the next
reaction draw. Gate flags/cursor, cache identity and actual nested event are
recorded at the same boundary. Unused entries in the three-method arrays
must remain zero.

The port updates its current flags, morale and mapping from that full result;
it does not simply apply mask removal to the original input. Later removal
conditions see the current flags. The final morale boost/clamp runs after
all methods and therefore uses morale potentially changed by the updater.
For player==source61, changes to player44 are also visible through the auxiliary
view before the final attribute effects. Initial mapping identity stays stable;
its schedule fields change according to actual first-match cleanup.

Nested event occurrences:1190 at the first actual method,748 at the second,
75 at the third;2013 total. This is why comparing only the final flag mask
would miss meaningful differences in the continuous caller.

## Actual nested queue versus outer message boundary

H1–H48 use count32 and a distinct manager record with ID0. That manager is
stale for7861E0's count−16 boundary, so nestedBC0 events execute the original
dispatcher and return without ring insertion. H49/H50 use count16/manager0,
where equality enters actual785D40. There is one existing100-slot partition
and the actual classification/copy helpers write its real private buffer.
Manager flag0 and formatting word0 suppress postprocessing naturally.

There are467 actual nested queue writes. Every223-byte destination record,
position, unread count and wrapping sequence counter is compared. Other99
slots,15 partition rows, queue pointer/capacity/sentinel and manager-table
header are guarded. At most one nested event occurs per reaction in this
corpus; after an event the updater clears4E.bit8, so later methods exit at
that guard. Captured event slots preserve which method produced the event.

The final outer reaction notification still stops at the explicit786090
capture boundary used by the earlier preparation oracle. Its complete222-byte
payload and exact handoff arguments are checked, but this is **not** delivery
of that outer notification into another queue. A constructed/stale event is
also not counted as an inserted message.

## RNG and validation

12800 cases have zero differences, with93032 ordered RNG calls and17958
actual flag-removal method calls. Each draw compares callsite, signed bound,
result and before/after index; final bias/CRT state is also compared. The
original RNG and CRT execute, including refill on11 callsites. All four
attribute choices occur; maximum trace length is12 within the existing16
record trace capacity. Nested updater paths in this corpus introduce no
additional RNG calls.

The complete corpus is acquired twice and must be byte-identical. Each fixture
also runs without observers and compares full player/ring, mapping/tables,
relations, outer message, cache and final RNG state with observed execution.
Immutable source/club/manager/name data, neighboring player rows, unrelated
mapping bytes, context/list/node/record buffers and neighboring flag rows are
guarded. Source attributes and auxiliary44 have their own allowed-write
checks. ESP/nonvolatile registers, x87 control/TOP and SEH are preserved.
All reused helper inventories are freshly audited.

3349 controlled output mutations are detected: every serialized output byte
plus selected fields for each domain. The positive comparison covers the
whole corpus; each mutation reuses exactly the same comparison code with the
changed fixture selected. A single mutation file is modified/restored in
place, avoiding thousands of full40MiB rewrites. Only one reference corpus
(~40.5MiB) remains after success; repeat and mutation files are removed.

Fresh checker regressions: G12800/0, F10240/0, E10240/0, earlier active81
10240/0, reaction batch10240/0, veto20480/0, gate10240/0 and continuous
expiry/parent-alternate2624/0. Records package, Python syntax, source/corpus
hashes and diff checks pass. The EXE is privately mapped; its file hash stays
unchanged and no live game memory is accessed.

## Remaining boundaries

The parent event-context globalAD9C6C is null. Its non-null00419840 path is
explicitly excluded, not replaced by a success result. Initial flags in H
are the eight subsets of20000/20/40; wider residual flag combinations and
recursive cleanup retain G's separate proof, not a new continuous H proof.
Source/manager records are distinct; canonical source/player IDs0..7 and stable
lookup mappings are supplied. The auxiliary alias is tested specifically in
H50, not every overlap or guard family.

Remaining: non-null parent event context/00419840, dispatch of the final outer
reaction message, composition with expiry/history routing, allocation/new
partitions, broader overlaps and live/full-match evidence. H1–H50 closes the
stated reaction→method→updater→nested-event composition, not all of category12,
point10 or stage5.
