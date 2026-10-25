# Druga gałąź 007103E0 — decyzja (T11, zależność)

Data: 2026-10-25. Źródło: dekompilacja `007103E0`.

## Przeniesiony fragment

Warunek wejścia:

```
near = (match+8EAE == (player.side == 0))
other = player.side != match+8EAE
     && (second == 0 || second.side != player.side)
     && (!filter_006CB960 || match+8EB2 == -1)
if (!near && !other) return
if rng(0x14) != 0 || player+10D != 0 return
```

Potem, dla każdego linku `player+1AE[i]`:

- `candidate_eligible` (006BCE20) z celem `player.x/player.y`;
- `field104 * field107 <= rng(900) + 50` → `00714D40(link)`;
- `player+198 = 0x67`;
- `player+35 -= 0x0F`;
- jeśli `player+2B == 0`, ustaw busy;
- `player+4D += rng(5) + 5`.

Port: `src/sim/match/dispatch_second.odin` (`dispatch_second_branch`).
Przyjmuje już wylosowane `draw_14`, `draw_900[i]`, `draw_5`, wynik filtra
i widoki zawodników; nie woła `00714D40` ani role query.

Test: `tools/check_dispatch_second` — **8/8** (near/other, filtr, `draw14`,
`10D`, bramka iloczynu, delta `35`/`4D`, busy).

## Granice

- Brak oracle; testy syntetyczne.
- Filtr `006CB960` ma znaczenie tylko przy `match+8EAE = -1`; dla 0/1
  gałąź `near` jest zawsze prawdziwa.
- To druga z wielu gałęzi `007103E0`; dispatcher `007109F0` i kolejka
  aktywnych nadal otwarte.
