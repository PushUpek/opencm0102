# Continuous expiry and file history: 0062E700 → 0058E340

`records.recovery_expiry_history` composes expiry with the independent history
serializer, with club notifications disabled. The source record is present;
reached IDs/indexes must be safe. For a reached active injury other than 0x51,
it derives head/tail from row+14/+18 (decimal 20/24), archives the original
48-byte injury, publishes the resulting offsets into that row, then invalidates
injury[0] and row+0E. The row owns its history offsets: duplicate head/tail
fields in the supplied file-image value are ignored when history is reached.
For type 0x51, the file/history offsets are not inspected or changed.
Out-of-range-ID and inactive-index exits preserve both records and the file.

The serializer is bounded to successful aligned 52-byte nodes in a 208-byte
file image. Notification is excluded by flag=0 or source+39=null. The port
rejects reached negative IDs, unsafe indexes, invalid file layouts/capacity,
and requested notification. No host filesystem operation occurs in the Odin
port: its file image and offsets are returned explicitly to the caller.

## Whole original call chain

The oracle executes original 0062E700, its real relative CALL to 0058E340,
and the original parent RET 8 continuously. Neither helper body, their
connecting call nor the parent return is replaced. The history helper's six
CRT entrypoints use harness CRT adapters operating on a real temporary file.
This remains an original-logic/file-effects comparison, not validation of the
game CRT internals or failed-I/O diagnostics.

The write adapter passively verifies that each archived payload still equals
the entire original injury and that the source row still holds its original
active index at that instant. It then writes those same bytes to the actual
file. At parent return the independent checker compares all 31 row bytes,
48 injury bytes, file length, archive count and file-image bytes. Thus changing
the injury before archiving cannot pass merely because the final table looks
correct. No captured helper answer or file result is supplied to the port.

The retained exports and independent disassembly audits cover all 97 parent
and 485 history instructions. The bounded parent CFG reaches only 0058E340;
club calls are excluded by explicit conditions. One parent absolute operand
and 61 history operands are relocated in the private image. Source EXE and
running game memory are unchanged; the game entrypoint is never executed.

## Coverage and reproduction

4096 cases combine four file-list modes, all 256 injury-type bytes and four
entry variants: active flag=0 with a club pointer, active nonzero full-width
flag with null club, out-of-range ID, and inactive row. Every mode has 1024
cases. The matrix yields 2040 archives, 2048 invalidations, eight type-0x51
silent invalidations, 1024 ID exits and 1024 inactive exits. It includes type
0xFF as original payload data; the final type may already equal 0xFF while
index invalidation/history still occur.

Both acquisitions match byte-for-byte and have identical I/O counts. Native
checks cover ESP, nonvolatile registers, x87 CW/TOP, FS:[0], unchanged source
record, neighboring rows/injuries and table guards. Ninety-six mutations cover
row index, history offsets, injury type, file bytes/length and archive count
across all four file modes and four entry classes. The checker also exercises
accepted control input and rejection of requested notifications, negative IDs
and file-capacity overflow.

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_recovery_expiry_history.py
```

[Result, audit and source hashes](../experiments/recovery-expiry-history-result.json).
After success the runner removes the actual temporary file and duplicate/
mutated corpora; one approximately 2.4 MiB corpus remains.

This closes successful no-notification expiry/history ordering and file effects.
Club notification 00600A50 → 00630EE0, I/O failure behavior, and continuous
composition with date arithmetic, active counters and the general numeric tail
remain open, as do full cold refresh and live validation.
