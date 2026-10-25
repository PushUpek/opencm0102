# Kandydat do akcji — predykat 006BCE20 (T9, zależność)

Data: 2026-10-25. Źródło: dekompilacja `006BCE20` i `006F4600`.

## Kontrakt

`candidate_eligible(ctx, index, player, target_x, target_y)`:

- `index < 0` → fałsz;
- kandydat w tej samej komórce co cel (`x==target_x && y==target_y`) → fałsz;
- `busy >= 2` → fałsz;
- kandydat to carrier albo second → fałsz;
- flaga z `006F4600`: bit 1 `tactical_flag` wybiera `+0x10A`, inaczej `+0x108`;
  flaga 0 → fałsz;
- `match+8EB2 != 0` → fałsz;
- inaczej prawda.

Oryginał porównuje wskaźniki; port używa indeksów rosteru. `Player_View`
przenosi tylko odczytane pola `+102/+103/+2B/+108/+10A`. To zależność
`007103E0`, nie cała selekcja.

Test: `tools/check_candidate_eligible` — **8/8**.

## Granice

- Brak oracle; testy sprawdzają predykat na syntetycznych polach.
- `006F4600` woła `005B57C0`; port dostaje wynik flagi jako wejście, nie
  odtwarza tej zależności.
- Następne: pierwsza gałąź `007103E0` (role query + dwa losowania + pętla
  `006BCE20` → `00714D40`).
