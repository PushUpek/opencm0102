# Manager-bearing ancestors: 00600A50 → 005FD480 / 005FD6B0

`records.club_notify_manager_chain` extends the allocated graph policy to
manager-bearing ancestors. Its tuple is the actual expiry call
`(club,0,1,null,0)`, with up to four graph nodes and explicit manager pointer
identity represented by one-based tokens. It returns a decision, not a
created notification. Diagnostics, unsafe allocations and cycles are rejected.

## Preserved caller state and exact helper rules

00600A50 keeps its selected manager pointer in ESI across parent transitions.
If it is null, the current club's manager is selected. If nonnull, it is not
replaced merely because another club has a different manager. Policy for a
club is considered only when that club's manager pointer matches the selected
pointer. A different manager can therefore be ignored even if its flags would
otherwise permit notification.

For an eligible selected manager, 005FE040 reads dword+9ACE and the caller
checks dword+9A01. Both must be zero before this approval path. The initial
byte flag permits immediate approval at the root; the original explicitly
clears that flag before following any parent. At an ancestor the club-ID
classification 0053B900 chooses:

- Below signed32(AE235C-2*AE2350): 005FD480 tests **byte** manager-row+9A05
  for nonzero, including encodings 0x80..0xFF.
- At or above that cutoff: 005FD6B0 first follows manager+24, if present,
  through relation+53 to its signed dword+88. A value below 400 refuses.
  With no relation, or value >=400, it tests **byte** row+9A06 for nonzero.

The parent passes null for 005FD6B0's optional output pointer. The standalone
helper's optional-output initialization and suppressed-result marker writes
remain outside this acquisition. The null-manager fallback through the active
user globals and diagnostic cases are also excluded.

The value API binds a manager token to its corresponding allocated raw row:
index = signed32(manager_id-global_count+16). Different token-to-row mappings
are explicitly unsupported. Link-record IDs still derive the next club row
rather than accepting a captured parent answer.

## Original execution and coverage

The oracle executes the whole original 00600A50, parent lookup and all reached
005FE040/0053B900/005409B0/005FD480/005FD6B0 bodies. No reached policy helper
is replaced. Only diagnostic entries fail the harness. The private fixture
contains real three-club links, two source manager records, two 0xA6EF-byte
manager rows, and a real relation/info pointer chain. The root has no manager,
so reaching the ancestor exercises original byte-flag clearing.

8192 cases form the product of all 256 tested byte encodings, two helper
classes, four relation configurations (absent, 399, 400, -1), and four policy
shapes (normal, +9ACE blocked, +9A01 blocked, different later manager).
The last shape forces zero helper flags; 1024 of its cases reach a later club
whose different manager would approve if the selected pointer were reset.
The original and port both ignore that manager.

1530 approvals and 6662 refusals match. Each nonzero-byte relation boundary
class has 255 cases, including signed -1 vs 400. Repeated acquisition is
identical. The harness checks ESP, nonvolatile registers, x87 CW/TOP, FS:[0],
and unchanged club array, manager source records and entire manager table.
Thirty-two controlled result corruptions cover all shape/class/relation
combinations. The checker additionally rejects a cycle and invalid allocation.
The preceding parent-only checker is rebuilt and passes all 4096 cases.

The independent byte/decode audit now covers 591 instructions and 78 absolute
relocations across the parent and six helpers. This is a complete static
inventory for these functions, not dynamic execution of every diagnostic
branch. [New helper export](club-notify-manager-static.json),
[result, audit and source hashes](../experiments/club-notify-manager-result.json).

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_club_notify_manager.py
```

One approximately 896 KiB corpus remains; repeat/mutated files are removed.
Native globals remain count=32, AE2350=8 and AE235C=32. The API is bounded to
allocated graphs and fixed call arguments; arbitrary manager layouts, other
argument tuples, null fallbacks and diagnostics have not been acquired.

Next acquire 00630EE0's actual notification effects, then compose the policy
and notification with expiry/history. Full cold refresh and live remain open.
