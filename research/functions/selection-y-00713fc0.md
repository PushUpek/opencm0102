# `00713FC0` — korekty `y` i krok pasa

Data: 2026-10-26. Źródło: dekompilacja.

```text
C7 (path == 1): draw = rng(effort)
    jeśli i8[player+0x107] > draw -> ADJ
E2:
    side 0: match_y > player_y && player_y >= 8
    side 1: match_y < player_y && player_y < 4
    jeśli kwalifikuje i i8[+0x109] != 0:
        ahead = 006CB700(match, player_y, side, 1)
        jeśli ahead < rng(3)+1 -> ADJ
ADJ:
    y = side != 0 ? 0 : 0x0B
    x = (x + 4) / 2            # dzielenie ze znakiem, obcięcie
krok pasa:
    jeśli i8[+0x107] != 0:
        d = 006C4180(match, player_y, side)   # lane_delta
        jeśli d >= 0: side 0 -> d = -d; y += d
```

Port: [selection_y.odin](../src/sim/match/selection_y.odin) —
`selection_y_adjust`; [check_selection_y](../tools/check_selection_y/main.odin)
**6/6**, `make selection-y`.

Uwaga: `006CB700` to sportowane `count_ahead(match, side, cell)`; czwarty
argument oryginału (`1`) nie występuje w porcie i nie zmienia wyniku dla
tej ścieżki.

To domyka ścieżkę `+0x1AA == 0` między komórką docelową a ogonem decyzyjnym.
