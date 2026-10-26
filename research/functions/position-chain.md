# `position_chain` — kompozycja `00713FC0` (`+0x1AA == 0`)

Data: 2026-10-26. Test integracyjny całej ścieżki.

```text
selection_entry_2            # prefiks: bramy + offside albo 007143A7
selection_target_cell        # 006C2BE0 + role_adjust + korekty ról
selection_effort             # local_221 + brama 0x9766
selection_y_adjust           # C7/E2 + ADJ + lane_delta
selection_payload            # +0x1AA: własna granica / fatal / powrót do ogona
selection_tail               # stany 0x68/0x6A/0x69/0x76/0x6B
```

`stage` w wyniku wskazuje, gdzie kompozycja się zatrzymała:
1 = wejście (granica `006BCE80`, offside bez granicy),
2 = komórka docelowa, 3 = effort, 4 = korekty `y`, 5 = ogon decyzyjny.
Granice propagowane: `006F09F0`, `006BCE80`.

Port: [position_chain.odin](../src/sim/match/position_chain.odin);
[check_position_chain](../tools/check_position_chain/main.odin) — **3/3**,
`make position-chain`.

Przypadki: brama sąsiada (stage 1, `006BCE80`), pełny łańcuch do ogona
(stage 5, stan `0x68`, `006F09F0`), ścieżka offside (stage 1, bez granicy),
payload z granicą (stage 5, stan `0x105`) i payload przechodzący do ogona
(`+0x10A == 0`).

Uwaga: ogon czyta **rzeczywistą** pozycję zawodnika (`goal_side_offset`),
nie skorygowaną komórkę docelową — to zachowanie oryginału.
