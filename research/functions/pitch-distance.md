# Pitch geometry lookup — 006F09B0

Build SHA-256: `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Analysis and execution: 2026-10-16.

The function uses thiscall: ECX points to the player, and two stack arguments
contain signed-byte target x/y values. It reads signed bytes `+102/+103`.
Each difference is computed in 32 bits, made absolute with CDQ/XOR/SUB,
then narrowed through AL and sign-extended again (`006F09C4`, `006F09DD`).
Index = `signed_i8(abs(dy))*9 + signed_i8(abs(dx))`. `006F09E2` loads the
float32 table entry into x87; `RET 8` consumes both argument slots.

The 108 entries at `00A15E44` end at `00A15FF4`, where the next bytes start
the text `CM3_MATCH_ENGINE`. Exact float32 bits, the following-byte fingerprint,
and all 20 instructions are exported in
[pitch-distance-table.json](../structures/pitch-distance-table.json).
Several values approximate geometric distances; no square-root regeneration
or symmetry-based correction is used in the port.

The supported pitch domain is x=0..8 and y=0..11, matching the coordinate
bounds checked in the previously exported action dispatcher. This produces
dx=0..8, dy=0..11, index=0..107. Signed-byte inputs outside this domain are
rejected by Odin. Original code has no bounds check: deltas >=128 wrap to
negative signed bytes, and other out-of-domain coordinates may read the
same table or unrelated surrounding memory. Such unchecked memory accesses
are outside the supported simulation API and are not executed by the oracle.

Port: `src/sim/geometry/distance.odin`, `pitch_distance`.
Repeat: `python3 tools/penalty_oracle/run_pitch_distance.py`.

[Result](../experiments/pitch-distance-result.json): every ordered source/target
pair (108×108=11,664) at x87 PC24/53/64; **34,992 bitwise comparisons, zero
differences**. Original control word is checked after each precision group.
The runner independently extracts the table from PE sections and compares
all 108 words against the Ghidra export. 982 invalid signed-byte coordinate
cases are rejected by the port. A single-bit mutation of original output
is detected. No PRNG or game process is involved in this experiment.

This closes the small geometry dependency, not its action selectors or the
match clock. Ordinary-game use and period transitions require separate traces.
