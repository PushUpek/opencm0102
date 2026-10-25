# Dispatcher 007109F0 — stan 8 (T11)

Data: 2026-10-25. Źródło: mapa [dispatcher-007109f0-map.md](dispatcher-007109f0-map.md),
case 8 `00710AB6`.

## Zakres

Stan 8 ma **jedną instrukcję**: `match+8EB2 = 0`, po czym wpada do
defaultu `00710ABD`. Sam default (3 359 instrukcji) nie jest portowany.

`dispatch_case8` zwraca więc:

- `entered`, `state_consumed` — stan jest wyzerowany;
- `falls_to_default = true`;
- `boundary = 0x710ABD` — jawna granica defaultu.

Test: `tools/check_dispatch_case8` — **3/3** (stan 7, stan 8, stan 0).
Router `dispatch_state` ma teraz `.Case8` i **8/8**.

## Granice

- To **nie jest port defaultu**; żadna decyzja defaultu nie jest udawana.
- `006FA250`, commit i kolejka poza portem.
