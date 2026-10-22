# 0062E700: whole silent injury invalidation

`records.recovery_expiry_silent` ports a bounded whole-function path of
0062E700 for a present source record. It preserves the original exit order:

1. Signed source ID >= global AE2364: return without reading the row.
2. Otherwise read the selected 31-byte row's signed dword+0E. -1 returns.
3. For an active index, type byte 0x51 skips file-backed history. If flag=0
   or source+39=null, notification is also skipped.
4. Write 0xFF to the selected 48-byte injury's first byte, then -1 to the
   source row's dword+0E; return through the real RET 8.

All other row/injury bytes are preserved. Repeating expiry after the index is
-1 is an early exit. Manager+8 is not read in this function; the port uses a
separate allocated injury count to reject unsafe indexes. Negative IDs are
rejected when row access is reached. The value API represents a present record;
null-record diagnostics are outside its contract.

The port rejects a reached type other than 0x51 and a reached nonzero flag
with a nonnull club pointer. Ignored fields on the earlier exits do not impose
these restrictions. Rejected inputs do not silently pretend to have written
history or notified a club.

## Why the remaining branches are separate

0058E340 is a file-backed linked-list append/update, not merely an in-memory
history counter. Its input includes row+14/+18 history offsets and an injury
record, with file open/seek/read/write/close and diagnostic failure paths.
00600A50 examines club/manager relationships and can traverse a parent club;
if it succeeds, 00630EE0 produces the notification. These dependencies need
real acquisition and independent effects before the full expiry domain opens.
No file operations or club-notification stubs are used in the present oracle.

## Original-code evidence

The oracle executes all of original 0062E700 from entry to its real return in
a private mapped PE. Only the absolute AE2364 operand is relocated. No callee
or return is replaced. The static CFG audit, after excluding null record,
non-0x51 reached type and reached notification, finds no CALL instruction.
All 97 function instructions match an independent objdump decode via the
[cold dependency export](recovery-cold-static.json). Conditional coverage and
the exact pruned edges are recorded in the result.

12288 cases cover six scenarios: out-of-range ID, inactive row, flag zero
with club, club null with varying flags, both disabled, and varying active
indexes with manager+8=0. Early exits range over all 256 type bytes. The
matrix varies row/injury payloads and full-width flag values, including high
bits with low byte zero. The checker compares all 31 row bytes and all 48
injury bytes, including the preserved payloads.

The harness checks ESP, callee-saved registers, x87 CW/TOP, FS:[0], unchanged
source record, and guards around both tables. The runner requires identical
repeat acquisition and detects 24 output corruptions, covering changed and
preserved fields in each scenario. It removes duplicate/mutated corpora and
retains one corpus of approximately 2.18 MiB.
[Counts, source hashes and result](../experiments/recovery-expiry-result.json).

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_recovery_expiry.py
```

This is a whole-helper proof within the silent/type-0x51 domain. It does not
compose the previous counter fragment continuously with expiry, date helpers
and numeric tail. File history, club notification, full cold refresh and live
match equivalence remain open.

The [continuous no-notification expiry/history composition](recovery-expiry-history.md)
is now separately validated, including archive-before-invalidation ordering.
The isolated evidence above retains its original scope.
