# Strona zawodnika `00714D30` (T11/T12)

Data: 2026-10-25. Źródło: dekompilacja `00714D30`.

## Reguła

`player_side(arena, player_at)` zwraca `player+0x27`; zły offset → `ok=false`.
To dokładnie cała funkcja (97 bajtów dekompilacji).

Test: `tools/check_player_side` — **3/3** (1, 0, zły offset).

## Użycie

`006C2BE0` (default dispatcherа) używa tego jako `cVar4` do wyboru komórki
taktyki. To zależność, nie decyzja.
