# `006BD930` — okresy (T10)

Pełny kontrakt i mapa gałęzi: [match-period-port.md](match-period-port.md).
Kod: [period.odin](../src/sim/match/period.odin). Testy: `make period`
(**25/25**) i `check_match_period_step` (**4/4**).

Skrót: 495 half-time, 990 full-time/dogrywka (flagi `+0x38 & 2`,
handicap `+0x4B`/`+0x4C`), 1155 koniec 1. połowy dogrywki albo full-time
przy `+0x1A8`, 1320 koniec dogrywki ze znacznikiem `+0x8EB3` (4/1) albo
`006BE120`. Skutki wracają w `Period_Effects`; `006CE460`, `006BE120`,
40× `006F5810` i `006F0970` pozostają jawnymi granicami.
