# `006CFE10` — modyfikator ryzyka wg typu akcji

Data: 2026-10-26. Źródło: dekompilacja.

`risk = f32[player+0xD9] * factor * risk`, gdzie `factor` zależy od kodu
akcji (`param_2`):

| kod | factor | dodatkowo |
|---|---|---|
| `0x01` | `0.035714287` | |
| `0x0C` | `0.09090909` | |
| `0x13`, `0x21`, `0x2D`, `0x2E` | `0.1` | |
| `0x15` | `0.06666667` | |
| `0x29` | `0.125` | |
| `0x2A` | `0.02` | |
| `0x2B` | `0.0625` | |
| `0x2C` | `0.5555556` | klasa urazu `<<= 1` |
| `0x2F` | `0.47619048` | klasa urazu `<<= 1` |
| `0x22` | — | granica (ukryty `__ftol`) |
| domyślny | `0.2` | |

Port: [action_risk_modifier.odin](../src/sim/match/action_risk_modifier.odin),
[check_action_risk_modifier](../tools/check_action_risk_modifier/main.odin)
**7/7**, `make action-risk-modifier`.

Granica: kod `0x22` (operand `__ftol` nieodtworzony) zwraca `ok=false`.
