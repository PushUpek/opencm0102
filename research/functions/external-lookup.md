# External record lookup: 00897DC0

The reached diagnostic-free closure now has an original oracle and Odin port
in `src/sim/records/external_lookup.odin`. It includes 008982B0, the actual
`00600A50(club,1,1,0,0)` path, 005409B0, 0053B900, parent lookup 0053B3D0,
and the reached availability paths of 005FD480 / 005FD6B0.
This is a bounded valid-record-domain port, not the diagnostic UI or generic
argument modes of these helpers.

## Contract

ECX is the manager object. Three stack arguments are a non-null club pointer,
signed-byte selector 0/1 and an integer mode. The caller 006C6A30 invokes both
selectors and passes mode derived from equality tests (0/1). Broader nonzero
modes share the same branch and are included in the corpus.

008982B0 always calls 00600A50, even with mode zero. The reached eligibility
walk retains a competition pointer, initially filled from club+CF. A matching
non-null competition with ID/year >= AE2364-16 succeeds immediately for the
first club. Otherwise 005409B0 classifies generated records by the signed
threshold `club.id >= AE235C-AE2350`. Generated records follow club+53 through
0053B3D0 to the table AE23B4, at index
`parent_reference.id - 2*AE2350 + AE235C`, stride 581. This clears the initial
fast-success flag. A retained non-null competition pointer is not replaced by
an ancestor's different pointer.

For a matching recent competition in an ancestor, 0053B900 selects between
two availability bytes at calendar index `competition.year-AE2364+16`,
stride 42735, offsets +9A05/+9A06 from the B63C98 table. The second path
also rejects an existing owner's signed score below 400. Both paths use
nonzero bytes, including 128/255. These calls execute in the native oracle;
their outcomes are not supplied as synthetic predicates.

The index is initially the root club ID. If eligible and mode nonzero,
a generated root returns -1; other roots use
`AE235C + AE2364 - competition.year - 1`, plus 16 when
`club.id >= AE235C - 2*AE2350`. The original range is `[0, AE235C+32)`.

00897DC0 then selects the signed dword at manager+601 table,
`index*145 + 0x56 + selector*4`. Any negative record index returns null.
A nonnegative index selects identity `AE23BC + index*110`. The port returns
a one-based token (`index+1`) for this exact pointer identity, zero for null;
this namespace must also be used for candidate+69 during future integration.
Stored database IDs do not replace pointer identity.

## Domain and validation

Inputs explicitly contain the record graph, generated-table identity mapping,
competition identities, calendar availability bytes and manager index table.
No caller supplies an already calculated lookup index. Null competitions are
represented by -1; clubs and backing tables required on a reached path must
exist. Parent walks must terminate within the supplied club graph.

The port bounds AE235C to 0..1,000,000, AE2350 to 0..AE235C/2 and years /
parent IDs to ±1,000,000; club IDs are -1..1,000,000. Unsupported selector,
missing table entry, invalid selected index or nonterminating graph returns
`ok=false`. It does not simulate original error dialogs, diagnostics writes
or unsafe pointer access. The original -1 club/index sentinel remains a valid
null-result path, and other negative selected record indices also return null.
Runtime table initialization and acquisition remain outside this adapter.

## Verification

[Report](../experiments/external-lookup-result.json): 12,288 configurations,
36,864 comparisons of eligibility, computed index and returned identity,
zero differences, identical binary repeat. Native fixtures vary AE235C
32/64/128, AE2350 4/8, both selectors, zero/nonzero modes, old/recent years,
null/retained competition identities, two availability paths and owner scores
around the signed 400 boundary. Explicit parent walks include zero to three
generated records before a terminal record.

Three passive entry counters demonstrate actual calls of 0053B3D0, 005FD480
and 005FD6B0. Their original prologues execute in trampolines with flags
preserved. Twenty-one absolute global references are fingerprinted and rebased;
no applicable helper is replaced. The shared PE loader also patches an unrelated
unused penalty fragment. Native checks confirm input object/club/competition /
parent/owner/score/calendar/index/generated tables remain intact, along with
RNG, x87 control/stack and the diagnostic-state sentinel. Original game files
remain unchanged.

Run `python3 tools/penalty_oracle/run_external_lookup.py` in the local Wine
environment. [Static export](external-lookup-static.json).

This closes the reached helper family within the stated domain. Full 006C6A30
state acquisition, caller oracle/port, integration and live equality remain open.
