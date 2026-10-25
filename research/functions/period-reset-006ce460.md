# `006CE460` — reset okresu

Data: 2026-10-25. Źródło: dekompilacja + disassembly (1 373 B).

## Wejście i klasa

`006CE460(match, param)` wołane z `006BD930`: `param` = 0, 990 albo 1.
Klasa liczona z `+0x8ED4`: 495 → 0, 990 → 1, inna → 2.

## RNG i floaty (param 0/1)

```text
f32[+0xF628] = (f32)(i8)(rng(7) + 3)
f32[+0xF62C] = (f32)(i8)(rng(7) + 3)
sum = rng(5) + (u8)+0xF5BD + (u8)+0xF5F3
if sum < 10: value = 10
else:        value = (i8)(rng(5) + (i8)+0xF5BD + (i8)+0xF5F3)   # drugie losowanie tylko tutaj
f32[+0xF630] = (f32)value
```

## Agregacja (param 0/1/990)

Dla każdej strony (blok `+0xF5C0` i `+0xF5F6`, krok `0x36`) i 20 zawodników:

- zerowanie `stats-2..+2`, `stats+0x22..+0x30`, `stats+0xB/+0xC`;
- ocena: `rating = trunc((i16[player+0x35] + 500) / 1000)`, clamp 1..10,
  zapis do `player+0x1B`;
- sumy bajtowe: `stats[2]+=+0x0F`, `[0]+=+0x0D`, `[1]+=+0x0E`, `[-2]+=+0x0A`,
  `[-1]+=+0x0B`, `[0xB]+=+0x23`, `[0xC]+=+0x24`;
- sumy 16-bitowe (bajt bez znaku): `+0x22←+0x01`, `+0x24←+0x02`, `+0x26←+0x04`,
  `+0x28←+0x05`, `+0x2A←+0x07`, `+0x2C←+0x08`, `+0x2E←+0x09`, `+0x30←+0x12`.

Na końcu `006CE9C0(match, class)` → [team_stats.odin](../src/sim/match/team_stats.odin).

## Port

[period_reset.odin](../src/sim/match/period_reset.odin) —
`period_reset(arena, param, rng)`, [check_period_reset](../tools/check_period_reset/main.odin)
**8/8**, `make period-reset`.

## Granice

- RNG wstrzykiwany, z semantyką `0090CFC0` (bound 0 bez losowania);
- brak oracle: checker sprawdza wartości wyliczone z dekompilacji;
- `006CE460` nie jest jeszcze wołane przez `match_step` — `Period_Effects`
  nadal tylko raportuje efekt. Wpięcie razem z `006F5810` (40 resetów)
  w kolejnym kroku.
