# Match clock: initial runtime validation

Target SHA-256: `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Measured 2026-10-16 in the existing isolated Arsenal–Liverpool game.

Signed words `M+8ED0`, `M+8ED2`, `M+8ED4` are the advancing clock,
intermediate counter and current period boundary. `M+8EB7` is read as a signed
byte when extending the period threshold. Period boundaries 495/990/1155/1320
correspond to 45/90/105/120 minutes at 11 internal units per minute.

Two independently examined consumers explicitly divide the signed clock by 11:
`008AC100` records a substitution minute, with period-dependent caps;
`00729FF0` serializes a minute into its output structure. These consumers
are exported in [clock-static.json](clock-static.json).

The same export verifies 31 direct disp32 memory writes at instruction boundaries.
They belong to setup, the main state loop, period handling, reset/transition
handling and the team-change path. LLVM text-disassembly and literal offset
scans were candidate discovery only; Ghidra supplied the instruction checks.
This is not proof that no alias-based writes exist.

Read-only collector: `tools/runtime_probe/sample_clock.py` / `sample_clock.c`.
It requires a verified existing module/CWD/PID and match-pointer fingerprint,
opens the target for query/read only, and samples one contiguous clock block
plus three separately read PRNG fields. Raw bytes and elapsed milliseconds are
retained. No game suspension, software breakpoint or target write is used.

[Observation result](../experiments/clock-observation-result.json):

- 16 paused samples: tick 59, intermediate 0, boundary 495, identical PRNG;
  fresh GUI shows minute 5 and Resume Match.
- 12 paused samples after advancing play: 82/0/495, identical PRNG;
  fresh GUI shows minute 7 and Resume Match.
- Synchronized cycle: sampling started before Resume; 160 samples contain
  82 -> 88 -> 93. Pause was requested after a bounded wait; the planned
  22-unit advance was not reached. Final 12 samples have identical clock/PRNG.
  GUI shows minute 8 and Resume Match, consistent with 93/11 truncated.

An earlier unsynchronized run started late relative to GUI actions and is
excluded from conclusions about pause boundaries. Polling misses changes
between samples, does not prove the order of instructions/RNG calls, and
does not establish a wall-clock duration per simulated minute. Exact period
transitions are now covered separately for the observed half-time and regulation
end in [period-boundaries.md](period-boundaries.md). Individual-store ordering,
all callback scheduling and a complete clock port remain open.
