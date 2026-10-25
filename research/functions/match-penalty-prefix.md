# Prefiks RNG karnego 0070C040/0070A910 (T12)

Data: 2026-10-25. Źródło: dekompilacja `0070C040` i `0070A910`.

## Reguła

`penalty_prefix`:

1. `a = rng(2000)`;
2. `b = rng(1000)`;
3. `delta = (b - a) * (match+8EAA + 1)`.

Site'y: `0x70C05A` (2000), `0x70C068` (1000). To **wspólny prefiks** obu
funkcji; dalej jest keeper lookup, `00700420` i długa tabela progów.

Test: `tools/check_penalty_prefix` — **20/20 seedów**, porównanie z
`r.bounded` w tej samej kolejności.

## Granice

- Brak oracle; test kolejności, nie zgodności z oryginałem.
- `+8EAA` jest wejściem; reszta `0070C040`/`0070A910` (keeper, `00700420`,
  progi) pozostaje poza portem.
