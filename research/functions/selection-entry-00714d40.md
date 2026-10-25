# `00714D40` — prefiks wejścia (port blokowy)

Data: 2026-10-26. Źródło: dekompilacja.

Sportowany prefiks:

```text
if match[0x8EAE] == -1:
    if last_action == player:
        draw = rng(0x14)
        if draw + i8(player[0x107]) != 0:
            state = 0x100; 006F09F0(player, 8EA7, 8EA8, 0x100)
    offside = 006CFDA0(match, player)
    if offside && last_action == 0 && i8(match[0x1C5]) == 0:
        state = 0x100; 006F09F0(...)
bits   = 005B57C0(match + side*0x18E3 + 0x91E2, slot)
bit4   = bits & 4
state  = 0xFFFF
role   = 006C38C0(match, player)
if i8(match[0x8EA9]) == -1 && i8(match[0x8EAE]) != -1:
    (x, y) = 006C2A40(match, player)
    state = 0x68
    006F46B0(player, x, y)          # siatka zajętości
    return
# pozostała ścieżka: 006F09F0 — granica
```

Port: [selection_entry.odin](../src/sim/match/selection_entry.odin) —
`selection_entry`; [check_selection_entry](../tools/check_selection_entry/main.odin)
**5/5**, `make selection-entry`.

Granica: `0x006F09F0` (14,5 KB, wybór kierunku) — zwracana z argumentami
x/y i stanem `0x100`; nie jest stubem udającym logikę.
Używa sportowanych `006CFDA0`, `006C2A40`, `006F46B0`, `006C38C0`.
