# Ostatni routing 007103E0 (T11, zależność)

Data: 2026-10-25. Źródło: dekompilacja `007103E0`.

## Decyzja

Dla `player != carrier`:

```
cond1 = match+8EAE != (player.side == 0)
cond2 = player.side == match+8EAE
     || (second != 0 && second.side == player.side)
     || (filter_006CB960 != 0 && match+8EA9 != -1)
if (cond1 && cond2) -> 00713FC0(player)
else                -> 00714D40(player)
```

Dla `player == carrier` oryginał przechodzi do pętli linków i `007109F0`;
port zwraca `.Carrier_Path` i zostawia tę część callerowi.

Test: `tools/check_dispatch_tail` — **9/9** (carrier, obie strony, `match_side=-1`,
drugi zawodnik, filtr z `state=0`/`-1`).

## Granice

- Brak oracle; to czysta decyzja routingowa.
- `00713FC0`, `00714D40`, pętla linków i `007109F0` nie są wykonywane.
