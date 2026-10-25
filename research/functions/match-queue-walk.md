# Iteracja i wzrost kolejki 006B98C0 (T9)

Data: 2026-10-25. Źródło: dekompilacja `006B98C0`, pętla przy `+0x8F7E`.

## Reguła

Dla każdego odwiedzonego slotu `i < count`:

- `status = +0x198` (word, wartości `0x104`/`0x76`);
- jeśli status jest jednym z nich i `visited < 22` oraz `count < 22`,
  dopisz ten sam wskaźnik na koniec kolejki (`count += 1`);
- w przeciwnym razie `capacity_hit = true` (przy pełnej kolejce);
- `visited += 1`.

Port: `src/sim/match/queue_walk.odin` (`queue_walk`). Statusy są **wejściem**
— port nie wykonuje `007103E0`.

Test: `tools/check_queue_walk` — **7/7** (brak wzrostu, `0x104`, `0x76`,
`0x105`, 21→22, pełne 22, dwa dopisania).

## Granice

- Brak oracle; testy syntetyczne.
- Oryginał może dopisać maks. 22 razy (`local_20c < 0x16`), ale także
  modyfikuje geometrię i wywołuje `006C3AA0`/`006C30E0`/keeper lookup —
  te skutki pozostają poza portem.
