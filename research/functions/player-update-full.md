# Full normal-domain player updater and remove method: G1–G50 — 2026-10-23

`records.player_update_full` replaces the former post-veto eligibility
assumption with the actual867240 prefix and composes it with the validated
gate, event, ring, postprocessor and player tail. It also implements8674E0's
unconditional remove-mask/update/cleanup sequence. These are50 bounded
implementation/validation substeps of one updater milestone, not50 top-level
stage5 milestones. Full reaction81 integration is explicitly still open.

Reproduce:
`PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_player_update_full.py`.
[Machine report](../experiments/player-update-full-result.json).

## Fifty domains,256 fixtures each

| Step | Domain |
| --- | --- |
| G1 | Source ID equals count: lookup returns null and cache is cleared |
| G2 | Source ID above count: lookup returns null |
| G3 | Mapping−1 returns null |
| G4 | Mapping−2 returns null |
| G5 | MappingINT_MIN returns null |
| G6 | Resolved type05 exits |
| G7 | Resolved type45 exits after low6-bit mask |
| G8 | Resolved type85 exits after low6-bit mask |
| G9 | Resolved typeC5 exits after low6-bit mask |
| G10 | Mapping resolves a different player row; cache records that identity |
| G11 | Missing source61 exits after lookup |
| G12 | Resolved club ID differs from subject's club field |
| G13 | Subject4E.bit8 absent |
| G14 | Subject49 positive |
| G15 | Subject49 negative/nonzero |
| G16 | Real veto rejects flag1 |
| G17 | Real veto rejects flag10 |
| G18 | Real veto rejects flag100 |
| G19 | Low-score veto rejects mask20 |
| G20 | ClubCF==source bypasses veto, later4F guard exits |
| G21 | ClubD3==source bypasses veto, later4F guard exits |
| G22 | Subject4F=70 exits |
| G23 | Subject4F=7F also exits after high-nibble mask |
| G24 | Gate bit40 absent proceeds to event/tail |
| G25 | Gate with null list clears40 and proceeds |
| G26 | Gate with empty list clears40 and proceeds |
| G27 | Gate rejects matching-ID/wrong-kind and wrong-ID/type2 records |
| G28 | Gate hit skips event and tail |
| G29 | Gate hit after CF veto bypass |
| G30 | Gate resets stale cursor after D3 veto bypass |
| G31 | Player44 receives wrapped source59+source5B+5 |
| G32 | Signed negative player3D is raised to15 |
| G33 | Signed player3D≥15 is preserved |
| G34 | Any unsigned nonzero player3E is cleared |
| G35 | All seven recursive flag removals |
| G36 | All128 subsets of the seven recursive masks |
| G37 | Method removes20 before update |
| G38 | Method removes20000 before update |
| G39 | Method removes40 before update |
| G40 | Method removes80000000 before update |
| G41 | Absent requested mask still calls update and cleanup |
| G42 | Method cleanup matches first schedule pair |
| G43 | Method cleanup matches second schedule pair |
| G44 | Duplicate matching pairs: first only |
| G45 | Method still cleans up after type5 early exit |
| G46 | Method still cleans up after4E early exit |
| G47 | Method still cleans up after veto early exit |
| G48 | Method still cleans up after gate hit |
| G49 | Method reaches active ring and enabled BC0 postprocessing |
| G50 | Seven recursive cleanups precede the outer method cleanup |

## Complete prefix and method behavior within the domain

Lookup runs first and unconditionally overwrites globalAE1080 with its real
result, including null. The source ID is read from the subject; the mapping
row's actual first DWORD selects a canonical player-table row. The resolved
row may differ from the subject. The port uses its type35 low6bits and club
index4 to select the supplied club table; it does not assume the subject and
lookup result have identical identity. The native oracle serializes player
inputs before execution and independently observes the actual cache pointer.
No observed helper return is supplied as an implementation input.

The next guards are source61, club ID, subject4E.bit8, subject49, complete
866F60 veto, and subject4F high nibble70. Passing them calls the actual record
gate. A hit exits; a miss builds004D9460 using the supplied previous-flags
argument. Current receivers reach the existing ring and optional BC0
postprocessing; absent/stale receivers use the earlier bounded event path.

The tail clears4E.bit8 before recursive removals. Nested867240 calls still
perform actual lookup/cache and then exit before veto at that cleared bit.
The production reduction of these nested calls is justified by this unchanged
ID/type/club/mapping state, not by skipping an unknown helper. The seven masks
are processed10,1,4,8,100,80,10000, with549D60 after each recursive return.

Method8674E0 always captures the old flags, clears the requested mask, calls
the updater with the old flags, then performs its own549D60 cleanup. It does
this even if the mask was absent or the updater exits at an earlier guard.
G50 observes all eight cleanup arguments in exact order, including final20.

## Evidence and limits

12800 original/port cases have zero differences. The first acquisition has
5120 event constructions,17280 lookup calls and8064 cleanups. All cache
identities0..8 and all128 recursive-mask subsets occur. Source event, subject,
mapping, complete destination record, queue counters/positions, scratch state,
helper call counts/results and cleanup argument order are compared.

Every fixture executes without observers and with observers forwarding to
original functions. Full ring/player/mapping/list/flag buffers, partition
metadata, queue counter, exact cache pointer and scratch head must agree.
All other299 ring slots and15 partitions, complete human-manager table,
immutable source/club/name/aux/context/node/record data and neighboring player
and mapping rows are guarded.1999 scratch-tail bytes remain unchanged.
ESP/nonvolatile registers, x87CW/TOP and SEH are preserved.

The complete corpus is acquired twice and must be byte-identical. Every
observed output byte is mutated, plus targeted helper/counter observations
for each of50 domains:1117 mutations must be rejected. Static inventories for
the full updater/method/cleanup, resolver, veto, gate/list, event, dispatcher,
classification, copy, flag reader and postprocessor are freshly audited.
The old type5-only execution-domain label is excluded from the reused static
inventory; it is not the runtime restriction of this new corpus.

Fresh checker regressions: F10240/0, E10240/0, D10240/0, veto20480/0,
gate10240/0, active81 10240/0,2001 postprocessing4096/0 and continuous
expiry/parent-alternate2624/0. Records check passes. One reference corpus
(~19.3MiB) remains; repeated/mutated files are removed after success.

The bounded normal-input model has eight source/player rows, four club rows,
separate source61 auxiliary data, valid canonical identities and existing
100-slot partitions in a300-slot ring allocation. This corpus exercises
null/empty/one-node gate lists; the earlier C corpus retains the more general
acyclic linked-list proof. Error logging, arbitrary negative source IDs,
invalid pointers, partial source/player overlaps, allocation/new partitions,
nonempty rendering templates and00419840 are not covered. Original EXE bytes
are privately mapped; the file hash is checked and no live game is changed.

Next: wire the complete method/updater into production reaction81 while
preserving intermediate morale/flags/mapping and ordered RNG, then validate
continuous reaction→event→queue/expiry and live. Passing G1–G50 does not close
that integration, point10 or stage5.
