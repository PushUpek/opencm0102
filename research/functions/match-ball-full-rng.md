# Pełny modelowany `006CD770` z RNG (T12)

Data: 2026-10-25. Źródło: `006CD770`, `006CD490`, `007160D0`.

## Kolejność

`ball_full_rng`:

1. opcjonalny `carrier_release`;
2. `ball_jitter_rng` (rng(4)/rng(param3+1));
3. `ball_place_rng` (rng(param3+1) dla `+8EAA`, rng(4) dla `+8EA9`);
4. zapis areny (`apply_ball_place_result`, z `extra_byte`);
5. `apply_ball_out`;
6. `ball_player_loop_rng` + `apply_player_loop`.

Test: `tools/check_ball_full_rng` — **20/20 seedów**; sprawdza `ok`,
postęp stanu RNG, zgodność `+8EA7/+8EA8` z wynikiem place. To test spójności
i kolejności, nie oracle; `handled` może być prawdziwe, gdy `rng(4)` da
niezerowy stan.

## Granice

- Brak oracle.
- `0070C040`/`0070A910` (gałąź karna/box) nie są modelowane.
- `apply_ball_out` przy `state != 0` zwraca handled bez czyszczenia — to
  zachowanie oryginału, nie błąd testu.
