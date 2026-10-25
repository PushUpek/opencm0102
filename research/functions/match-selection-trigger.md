# Wyzwolenie selekcji `007103E0` z `006FA250` (T11)

Data: 2026-10-25. Źródło: ogon dekompilacji `006FA250`.

## Reguła

`selection_trigger(p, s, roll)`:

- `product = p * s` (`param_2+0x105 * param_2+0x107`);
- `roll = rng(0x50)` — wstrzykiwany;
- `true` gdy `product - roll != 0` **i** `roll <= product`.

Ten warunek wywołuje `FUN_007103E0(param_2)`.

Test: `tools/check_selection_trigger` — **5/5**.

## Granice

- Brak oracle; `rng` jest wejściem.
- To tylko warunek wejścia; ciało `007103E0` jest portowane osobno.
