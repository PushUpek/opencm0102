# `006CD770` — wynik akcji / położenie piłki (G3)

Data: 2026-10-26. Źródło: dekompilacja + disassembly (685 B).

## Przebieg

```text
if match[0xF582] != 0: 006F0970(posiadacz)
match[0x8EA7] = x ; match[0x8EA8] = y
if match[0x8EAE] != -1: match[0x8EAE] = 0xFF
if target == -1: target = (rng(2) == 0)
if flag5 == 0 and (x<2 or x>6) and rng(4) != 0:
    new_x = ((x>1)-1 & 0xF6) + 9            # 9 albo -1
    new_y = y - rng(spread+1) + rng(spread+1)
else:
    do:
        new_x = x - rng(spread+1) + rng(spread+1)
        new_y = y - rng(spread+1) + rng(spread+1)
        if flag5 == 0: break
    while (new_y < 0 or new_y > 11)
if spread == 0: angle_state = 0
else:           angle_state = rng(spread+1) + 1
match[0x8EAA] = angle_state
dx = new_x - match[0x8EA7] ; dy = new_y - match[0x8EA8]
match[0x8ED8] = (dx==0 && dy==0) ? stara wartość : angle_table[dy + dx*0x18]
match[0x8EA9] = rng(4)
match[0x8EA7] = new_x ; match[0x8EA8] = new_y ; match[0x8EAB] = target
if target != -1:
    match[0x8D46+target] += 1
    v = match[0x8D46 + (target==0)]
    if v > 0: match[0x8D46 + (target==0)] = v - 10
if flag6 != 0: dwa przebiegi po 2×20 zawodników:
    if slot >= 0 and player[0x105] == 0 and rng(3) == 0:
        player[0x2B] += rng(2)
if keeper != NULL and x == 4 and (y == -1 or y == 12) and rng(4) != 0:
    y == -1: keeper side 0 -> 0070C040, else 0070A910
    y == 12: keeper side 0 -> 0070A910, else 0070C040
if match[0x8EB2] != 0: return
006CD490(match, target)
```

## Port

[action_result.odin](../src/sim/match/action_result.odin),
[check_action_result](../tools/check_action_result/main.odin) — **8/8**,
`make action-result`.

## Granice

- `0070A910` / `0070C040` (5–6 KB, progi bramkarza) — raportowane jako
  `keeper_branch` 1/2, nie wykonane;
- `006CD490` (346 B) — jawna granica `0x006CD490` w wyniku;
- `006F0970` używa sportowanego `carrier_release`; RNG wstrzykiwany;
- indeks tabeli kątów poza zakresem → `ok=false`.
