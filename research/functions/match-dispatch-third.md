# Trzecia gałąź 007103E0 — decyzja (T11, zależność)

Data: 2026-10-25. Źródło: dekompilacja `007103E0`.

## Przeniesiony fragment

Warunki:

- `player != carrier` i `role & 1 == 0`;
- `*(match+0x1AB+side) == 5`;
- `distance < rng(0xC)`;
- `player+10D < rng(10)`.

Dystans jest rozwiązywany przez callera: tabela `00A15E44` dla side 0,
`cm_distance(player,4,0)` dla drugiej strony. Port dostaje gotowy `f32`.

Po wejściu: pętla `candidate_eligible` + `field104*field107 <= rng(900)+50`
→ `00714D40(link)`; `player+198=0x67`; busy jeśli 0;
`player+4D += rng(5)+5`.

Port: `src/sim/match/dispatch_third.odin` (`dispatch_third_branch`).
Test: `tools/check_dispatch_third` — **8/8** (carrier, rola, flaga 5,
strict `<` dystansu i `10D`, bramka iloczynu, busy).

## Granice

- Brak oracle; testy syntetyczne.
- Caller musi sam wybrać tabelę/kierunek dystansu; port tego nie zgaduje.
- To trzecia z wielu gałęzi; `007109F0`, kolejka i pozostałe gałęzie otwarte.
