# Injury history list: successful 0058E340 file effects

`records.injury_history_add` independently ports the successful file-image
transformation used by 0058E340 for 48-byte injury data. A node consists of
48 payload bytes followed by a little-endian signed 32-bit next offset.
Head/tail values are byte offsets, not row indexes. The current port accepts
aligned 52-byte nodes in a bounded 208-byte image.

| Initial state | Original successful behavior |
|---|---|
| Head=-1 and tail=-1 | Append payload and next=-1 at EOF; set both offsets to old EOF. |
| Tail=-1, head valid | Overwrite the head's payload; set tail=head; preserve its next link. |
| Tail valid, next<0 | Append a node at EOF; replace old tail's next with new offset; update tail. |
| Tail valid, next>=0 | Overwrite the referenced node's payload and update tail to it; preserve its next link. |

The existing-tail path follows only one next link. It does not traverse a
whole list or always append. The source payload remains unchanged. Head is
preserved except when both offsets initially equal -1. The port rejects
unallocated/misaligned reached offsets, invalid file lengths and capacity
overflow rather than performing unsafe host memory access.

## Original execution and filesystem boundary

The native oracle executes the original 0058E340 body from entry through its
actual RET 12. A separate temporary file in build/ is reset for every case.
The original controls every open, seek, tell, read, write and close call.
Six CRT entrypoints are adapted to the harness CRT operating on that real file;
returned offsets/counts come from actual I/O, not supplied fixture answers.
This validates original list logic and file effects against the port. It does
not validate the game's own CRT internals. Diagnostic entrypoints fail the
harness if reached; I/O failure behavior remains outside the accepted domain.

The 485-instruction complete Ghidra inventory matches an independent objdump
decode of the SHA256-locked EXE. The audit verifies all 61 absolute-operand
relocations, including mode/diagnostic strings. Relative calls remain at their
original displacements. [Static export](injury-history-static.json).

1024 cases cover all four paths, 256 payload patterns per path. Every payload
byte position takes all 256 byte encodings. Both list offsets, file length and
all file-image bytes are compared with the independent Odin result. Harness
padding outside the actual file is retained only to keep the corpus fixed-size.
Native checks cover ESP, nonvolatile registers, x87 CW/TOP, FS:[0] and unchanged
payload. Two acquisitions must match byte-for-byte, including I/O counts.
Twenty corruptions cover head/tail/length/payload/link in each scenario.
[Result and source hashes](../experiments/injury-history-result.json).

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_injury_history.py
```

After success the runner removes the real temporary history file, repeat
corpus and mutated corpus. One corpus of approximately 496 KiB remains.

This closes successful bounded serialization of the history helper. The
current oracle has not composed it continuously with 0062E700: that parent
must archive the original injury before invalidating its type and row index.
The next step is that ordering/composition, then club notification policy
00600A50 → 00630EE0 and the remaining cold-refresh integration. I/O failure
paths, arbitrary list layouts, original CRT behavior and live remain open.

The [continuous no-notification expiry/history composition](recovery-expiry-history.md)
is now separately validated, including archive-before-invalidation ordering.
The isolated evidence above retains its original scope.
