# `00713FC0` — komórka docelowa

Data: 2026-10-26. Źródło: dekompilacja.

```text
(x, y) = 006C2BE0(match, player)          # tactic_cell_resolve
x = 006C38C0 / role_adjust(player, x)     # korekta roli
bits = 005B5270(match + side*0x18E3 + 0x91E2, slot)
jeśli bits & 0x400000000 == 0: zwróć (x, y)
role = 006C38C0(match, player); mx = match[0x8EA7]; my = match[0x8EA8]
jeśli (role & 0x80) && (role & 0x78):
    side 0: (mx<2 || (mx<7 && (my<10 || my>11))) && mx<6 -> (0, 11)
    side 1: mx <= 1                                     -> (8, 0)
w przeciwnym razie jeśli (role & 0x800) && (role & 0x78):
    mx < 2 -> (8, 11)
```

Port: [selection_target.odin](../src/sim/match/selection_target.odin) —
`selection_target_cell`; [check_selection_target](../tools/check_selection_target/main.odin)
**6/6**, `make selection-target`.

Poza portem: dalsza brama `+0x9766 & 0x1000` / `0x800000` i blok korekt `y`
(linie 300–345 dekompilacji) — karmią ogon decyzyjny osobno.
`tactic_bits` czyta 8 bajtów pod `at + 0x188B + slot*8`, stąd bit 34 pod
`side*0x18E3 + 0xAA71`.
