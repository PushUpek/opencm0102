# `resolve_cell_attempt` — kompozycja prób `00716630`

Data: 2026-10-26.

```text
attempt = step_attempts(actor, candidate)      # 4 / 3 / 2 / 0
case 4: attempt4_effects(candidate)            # 0x20E3, 0x31, 2.25
case 3: attempt3_effects(candidate, record+0x1A) # 0x2108/0x20E4/0x20E1/0x20E5
case 2: attempt2_effects(match, candidate)     # 0x20E2/0x210B, 0x60/0x5F, 1.15
0: brak
granica: 006BB950 (skalowanie strony)
```

Port: [resolve_cell_attempt.odin](../src/sim/match/resolve_cell_attempt.odin),
[check_resolve_attempt](../tools/check_resolve_attempt/main.odin) — **4/4**,
`make resolve-attempt`.

Granica: `006BB950` raportowane; `record_byte_1a` i RNG są wejściami.
