# Po akceptacji `006FA250` — posiadanie/kolejka (T13)

Data: 2026-10-25. Źródło: dekompilacja `006FA250` po `FUN_006FAD40 == true`.

## Reguła

`accept_ball`:

- wymaga `accepted`, `match+8EB2 == 0` i `param_3 != 0`;
- ustawia `+0xF57A = param_2` (drugi/nosiciel), `side = player+0x27`;
- liczniki `+0x8D46+side += 1`; jeśli przeciwny > 0, `-= 10`;
- jeśli `param_2` istnieje i `busy == 0`:
  - `product = 105 * 107`;
  - `rng(0x50) <= product` → `007103E0(param_2)` (flaga `dispatch_called`).

Port nie wykonuje `007103E0`; tylko decyduje o wywołaniu. `draw_50` jest wejściem.

Test: `tools/check_accept_ball` — **6/6** (odrzucone, zły stan, param3=0,
liczniki, dispatch, busy).

## Granice

- Brak oracle; `FUN_006FAD40`, `006CFD70`, `006BB9A0`, komentarz i
  `007103E0` poza portem.
- To bramka posiadania/kolejki, nie pełna T13.
