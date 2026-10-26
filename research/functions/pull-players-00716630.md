# `00716630` — ściąganie zawodników do komórki aktora

Data: 2026-10-26. Źródło: dekompilacja.

```text
dla obu stron i 20 zawodników:
    slot w 0..10, busy < 2, zawodnik != actor
    oraz 007164B0(zawodnik, 1, 0) != 0
    -> 006F46B0(zawodnik, actor.x, actor.y)
```

Port: [pull_players.odin](../src/sim/match/pull_players.odin),
[check_pull_players](../tools/check_pull_players/main.odin) — **3/3**,
`make pull-players`.

Uwaga: `007164B0` dostaje **zawodnika jako `this`**, kod 1 i `param_2 = 0`
(cel = 1), więc sukces zależy od `rng(110 - i8(value))`.
Granice: `006CFC60` i kolejka akcji po tej pętli nie są tu wykonywane.
