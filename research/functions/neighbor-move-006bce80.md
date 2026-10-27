# 006BCE80 flags 2/3 in the continuous loop

Port: `src/sim/geometry/neighbor_move.odin`; adapter:
`src/sim/match/loop_dispatch_neighbor_entry.odin`.
[Full Ghidra function export](neighbor-move-ghidra-20261027.json).
This extends the existing flags-0/4/12 work with a separate typed input.

The dispatcher at `007122C0` passes `(match, player, &frame[1F], &frame[35],
2 + (frame[68] != 0))`. Incoming bytes are copied from frame 74/36.
The reached frozen root uses flags **2**, evaluates **three** cells, consumes
no additional occupancy RNG and returns AL=0 / FF,FF. The continuous comparison
ends at `007122CB`, after storing AL at frame 43 and before the caller branches.

The input carries the raw 446-byte player, auxiliary byte 26, actual angle table,
role state, ordered cells and RNG. The port skips the current cell and calls the
same facing arithmetic as 006FA140. Flags 2 suppress the old attribute 105/107
early return and use raw cell occupancy, optional RNG(aux26) then RNG(3), and
the signed raw hand/state bytes 2C/2D. Candidate scores retain PC-rounded x87
semantics until a winning score is stored as binary32. Incoming-cell preference
uses the original incoming output bytes, not the most recently selected cell.

Private native instrumentation wraps only the dispatcher call at 007122C0.
The score observer at 006BD536 records x/y, ST0 as ten f80 bytes, and the current
best f32, preserving registers/flags and restoring ST0 before the original
FCOM/FNSTSW. A run with this observer disabled must match the observed run in
all graph bytes, ordered RNG and initialized dispatcher locals.

Replay diagnostics use pseudo offset FF0 for the event count and 1000+16*j for
16 bytes `(x, y, score_f80[10], best_f32)`. These are diagnostic records, not
writes to the original frame or simulation arena. Odin independently encodes
its exact binary result as normalized f80 for comparison.

Validated: one actual held root, its private original-code continuation, and
synthetic PC24/64 variants; three cell scores, previous best, ordered RNG,
full canonical 1 MiB arena and read-only context equality. The guard experiment
detects all 61 modified expectations. This is not validation of flags 3,
active occupancy RNG, all numeric branches, a completed dispatcher or a tick.
See [cycle report](../LOOP-CYCLE-2026-10-27.md).
