# Dispatcher 007109F0 — default `00710ABD`, pierwszy branch (T11)

Data: 2026-10-25. Źródło: mapa [dispatcher-007109f0-map.md](dispatcher-007109f0-map.md),
default `00710ABD`.

## Zakres

Default jest osiągany dla stanów 0, 1, 9..255 (oraz fallthrough ze stanu 8;
stan 8 sam zeruje `+8EB2`). **Default nie zeruje `+8EB2`.**

Pierwszy branch:

- `param_1 == 4`:
  - `frame+0x74 = 4`;
  - `frame+0x36 = 11` gdy side 0, inaczej `0`;
  - skok `0071101C`, z pominięciem `006C2BE0`/`00715F50`.
- inaczej: `006C2BE0(...)`, potem `00715F50` — jawna granica.

Test: `tools/check_dispatch_default` — **5/5** (stan 2 nie wchodzi, stan 0/9
z `param1=4`, `param1=3`, stan 8 nie wchodzi).

## Granice

- To tylko pierwszy branch defaultu; 3 359 instrukcji ciała nie są portowane.
- `006C2BE0`, `00715F50`, `006FA250`, commit i kolejka poza portem.
