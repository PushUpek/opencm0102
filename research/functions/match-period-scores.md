# Kopie wyników przy przejściach 006BD930 (T10)

Data: 2026-10-25. Źródło: dekompilacja `006BD930`.

## Mapowanie

| period | meta offset |
|---|---|
| 990 | `+0x43/+0x44` |
| 495 | `+0x45/+0x46` |
| 1155/1320 | `+0x47/+0x48` |

Wartości: `match+0xF5BD` (home) i `+0xF5F3` (away), po jednym bajcie.
Port: `copy_period_scores` w `src/sim/match/period.odin`.

Test: `tools/check_period_scores` — **6/6** (cztery okresy, nieznany period,
zły wskaźnik meta).

## Integracja

`match_step` wywołuje `copy_period_scores` dla half-time/full-time/extra-time
przed aktualizacją `period`. Test `check_match_period_step` sprawdza teraz
także `meta+0x43/+0x44` po full-time, `meta+0x45/+0x46` po half-time i `meta+0x47/+0x48` po extra-time — **4/4**.

## Granice

- Brak oracle; to tylko kopie bajtów.
- Resety 40 zawodników, `006CE460` i decyzje o dogrywce/karach nadal poza.
