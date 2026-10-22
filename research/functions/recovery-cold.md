# Cold recovery refresh: next dependency boundaries

The initialized cold branch of 0062C680 has two distinct continuations after
normalizing the signed injury index at row+0E. Equality with manager+8 remains
valid in the original; allocation bounds must be supplied separately.

| Branch | Original call sites | Further work |
|---|---|---|
| Active injury index | 0062C809 date difference; 0062C818 date copy | Counter partition validated separately; compose injury dates and general numeric tail next. |
| Injury expires | 0062C895 / 0062C8AC → 0062E700 | Silent type-0x51 invalidation validated; file history and club notifications remain open. |
| No active injury, club+24 present | 0062C8D5 → 0076D780; 0062C8F0 → 0076E040 | Nonnull classification/selector and address arithmetic completed; date contents/composition remain open. |
| Club+39 present and club+24 did not suppress it | 0062C976 → 00669BD0 | Acquire both returned dates and the cache key/date/result globals. |
| Cached club query succeeded | 0062C9CB / 0062C9E5 → 0054CDB0 | Signed date helper, distinct from 0054CC30; initialize AE2418 and retain its scratch. |
| Club recovery randomness | 0062CA4F / 0062CB18 → 0090CFC0 | Ordered draws, auxiliary 79-byte-row byte+0A increments, four tail counters. |

The previous clubless port forces the no-active-index, club+24=null and
club+39=null edges. It must not be widened solely by dropping those checks:
the shared numeric tail consumes different counters on the excluded paths.

## Newly inventoried functions

Complete Ghidra assembly exports for 0054CDB0, 0062E700, 0076D780,
0076E040 and 00669BD0 contain **538 instructions**. An independent objdump
decode of the original SHA256-locked EXE matches every instruction address
and byte. The [audit](../experiments/recovery-cold-audit.json) retains each
function's direct CALL sites; this is not a closed transitive graph.
[Export](recovery-cold-static.json),
[audit script](../../tools/choice_audit/recovery_cold.py).

Notable newly exposed boundaries:

- 0076D780 calls 005409B0 before selecting byte 0, 1 or 2.
- 00669BD0 calls date construction/copy and 00549EF0. Its entire date policy
  must be acquired rather than substituting captured query answers.
- 0062E700 can call 0058E340 when the injury type is not 0x51. With club+39
  and its flag set, 00600A50 may lead to 00630EE0. Finally it marks the injury
  type byte and row+0E as -1. These are real writes beyond the old row-only
  oracle's accepted write set. The null-record diagnostic branch is separate.

## Completed leaf: 0076E040 club date address

The complete helper returns the address

```
(table_base + record_id * 110 + sign_extend_i8(selector.low_byte) * 20 + 58)
    modulo 2^32
```

It reads the record's first dword and manager+4, preserves ESI and returns
with RET 8. It does not dereference the computed date address or validate an
allocation. The independent `records.club_date_address` ports this operation
as integer address arithmetic; it does not create host pointers.

The oracle executes the **whole unmodified original helper** in a private
mapped PE. The game entrypoint is never executed. Its synthetic return values
are never dereferenced. The matrix has 65536 cases, all 256 selector-byte
encodings, independently varying upper stack-argument bits, extreme record IDs
and table bases, negative selectors and 32-bit address wrapping. This matrix
is not exhaustive over all three 32-bit inputs.

The native harness checks ESP, nonvolatile registers, x87 CW/TOP, FS:[0] and
unchanged manager/record input memory. A repeat acquisition must be byte-for-
byte identical. The Odin checker compares every returned address; seven
controlled corpus corruptions must be rejected. No float operation or RNG is
in this leaf, so x87 precision variants are unnecessary for its semantics.

Run from the repository root:

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_club_date_address.py
```

[Result and source hashes](../experiments/club-date-address-result.json).
The runner removes the repeat and mutated corpora, retaining one 1.25 MiB
corpus. This proves address arithmetic only; full club-date contents,
classification/query policy, cold refresh, full action composition and live
validation remain open. The [nonnull 005409B0 → 0076D780 policy and selector-to-address composition](club-date-selector.md)
are now checked against the original. The [active-injury counter partition](recovery-partition.md) is also checked
as an isolated fragment. Acquire expiry side effects and compose dates/tail
before expanding the full-entry port contracts.

The [whole silent 0062E700 path](recovery-expiry.md) is now validated from
entry to its original return. Its type-0x51/no-notification domain does not
close the file-backed history or club notification branches.

The [successful file-history helper](injury-history.md) is now independently
ported and compared against original list logic with real temporary-file I/O
through harness CRT adapters. Continuous ordering with expiry remains open.

The [continuous no-notification expiry/history composition](recovery-expiry-history.md)
is now separately validated, including archive-before-invalidation ordering.
The isolated evidence above retains its original scope.

The [immediate 00600A50 policy decisions](club-notify.md) are now validated
with real reached helpers. Parent-club traversal and notification construction
00630EE0 remain open; approval alone is not a notification side effect.

The [bounded parent-club traversal](club-notify-parent.md) is now separately
validated for manager-free ancestors. Manager-bearing ancestors and the
flag-cleared 005FD480/005FD6B0 paths remain open.

The [manager-bearing ancestor paths](club-notify-manager.md) are now separately
validated for fixed expiry arguments, including original flag-cleared helpers
and selected-manager identity. Notification construction remains open.

The [nonreaction message preparation](notify-message.md) is now independently
validated to a dispatcher capture boundary. It does not enqueue a message;
the original gate, queue and reaction-category paths remain open.

The [direct-root recipient gate](notify-gate.md) is now separately validated.
It uses a different policy tuple and discards a read-only manager flag result;
alternate resolution and continuous gate/message/queue composition remain open.

The [82-pair alternate lookup and safe resolver composition](club-alternate.md)
are now separately validated, including flag mutation and directional target
checks. Required parent fallback and continuous notification remain open.

The [whole bounded manager resolver](club-manager-resolver.md) now includes
the parent fallback and persistent alternate-lookup flag effects. It also
corrects the earlier pair catalog from 81 to 82. Queue work remains open.
