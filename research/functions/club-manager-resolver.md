# Whole allocated manager resolver: 0053CA90 → 00540A50 / 0053B3D0

`records.club_manager_resolve` independently composes the whole manager
resolver over at most four allocated club nodes. It returns the manager token
and final byte+244 flags for every node. Clubs, nation/link records, initialized
pair globals and the parent mapping globals are raw value inputs.

At each club the original returns its own manager immediately if present.
Otherwise it calls the mutating alternate lookup with required=1 and no
direction output. A successful alternate club returns only if that club has a
manager. An alternate with no manager does not terminate the search and is
not itself recursively visited. The resolver then either returns null for a
source below the signed partition cutoff, or maps the original source's
nation/link record through 0053B3D0 and repeats at that parent.

The port retains flag mutations from every reached alternate lookup across
the parent chain. It validates allocated alternate and parent offsets before
reading them and rejects cycles, null diagnostics and oversized graphs.
These are API safety bounds, not a claim that the original detects cycles.

## Catalog correction found by the new chain acquisition

The complete alternate catalog has **82 pairs**, not 81. The last mapping arm
falls directly into its final test instead of using the JMP shared by the
preceding arms. The previous extraction rule omitted it. A terminal ID=-1 in
the new full resolver exposed the uninitialized final global through an
unexpected flag clear.

The missing pair at globals 009D0520/009D0524 is now included. Both old and
new oracles were rebuilt/reacquired with all 82 slots initialized. The earlier
1296-case corpus is superseded by 1312 cases. A new static guard compares both
entire membership sets from assembly with the pair catalog, including the
last fall-through arm. Earlier 81-slot results did not prove catalog
completeness; their broad completeness claim is withdrawn.

## Continuous original execution

The native oracle enters original 0053CA90, executes the real alternate and
parent helpers as needed, and returns normally. No reached helper body or
result is stubbed; only diagnostics have fatal guards. The original private
club array has four 581-byte records with real manager/link pointers. Every
source write is checked against a full snapshot, allowing only each node's
byte+244 to differ. Manager source records remain unchanged.

1312 cases activate 82 pairs across sixteen profiles: managers at successive
parent depths, direct root manager, alternate priority, alternate without a
manager, invalid-target flag clears at each depth, no manager, zero source
flags, ineligible alternate nations with valid parent mapping, alternate to
an earlier/self node without manager, duplicate pair priority, and terminal
negative-ID handling. The same nation/link ID feeds both the alternate
eligibility check and original parent mapping. Synthetic lo=hi=0 maps those
IDs directly to allocated parent slots; eligible nation IDs are explicit.

The final manager is null in 164 cases, token 1 in 903 and token 2 in 245.
Each of the four node flags changes in 82 cases. All output tokens and four
flags match the independent port, with no fixture reset between helper calls.
There is no separate intermediate runtime call-count trace.

The closure's three complete bodies contain 1225 instructions (68 resolver,
1076 alternate, 81 parent mapping), independently decoded through the reused
source audits. The private harness applies 578 verified absolute relocations
across its retained function inventories. Whole-resolver checks cover ESP,
nonvolatile registers, x87 CW/TOP, FS:[0], allowed club writes and unchanged
manager records. Repeat acquisition is identical; 96 mutations are detected.
The checker additionally rejects a cycle without running it natively.
[Result, audit and source hashes](../experiments/club-manager-resolver-result.json).

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_club_manager_resolver.py
```

The runner retains one approximately 160 KiB corpus and removes repeat/
mutated copies. Null-source/initialization diagnostics, unsafe addresses,
arbitrary graph sizes and live capture remain outside the accepted domain.
Next compose the original recipient gate and message preparation for route 0,
then the actual queue and event-reaction paths. No notification is enqueued
by this manager-resolution milestone.
