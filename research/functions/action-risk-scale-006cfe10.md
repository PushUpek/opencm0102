# `006CFE10` — skalowanie ryzyka akcji

Data: 2026-10-26. Źródło: dekompilacja.

```text
f = f32[player+0x4D] * 0.5 + 5000.0
jeśli f <= 1000.0: f = 1000.0
risk = (10000.0 / f) * risk
attr = i8[club+0x2D]
jeśli attr < 11: risk = ((attr - 10) * 0.1 + 1.0) * risk
inaczej:          risk = attr * risk * 0.1
```

Port: [action_risk_scale.odin](../src/sim/match/action_risk_scale.odin) —
`action_risk_scale`; [check_action_risk_scale](../tools/check_action_risk_scale/main.odin)
**5/5**, `make action-risk-scale`.

Granica: gałąź kontuzji przed tym blokiem (`DAT_00b63D28`, `player+0x69`)
pozostaje nieportowana. Arytmetyka: binary64 zamiast x87 (wynik i tak f32).
